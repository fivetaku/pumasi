#!/usr/bin/env bash
# /pumasi:image — 영문 프롬프트 작성까지 Codex에 위임
# Usage: imagen-full.sh <intent> <mode> <aspect> <quality> <target_image_path> [ref_image]
# Feature flag: PUMASI_IMAGE_DELEGATE_PROMPT=1 일 때 SKILL.md Step 4-bis에서 호출

set -euo pipefail

INTENT="${1:-}"; MODE="${2:-}"; ASPECT="${3:-}"; QUALITY="${4:-}"; TARGET="${5:-}"; REF="${6:-}"

if [[ -z "$INTENT" || -z "$TARGET" ]]; then
  echo "Usage: $0 <intent> <mode> <aspect> <quality> <target> [ref_image]" >&2
  exit 2
fi
if [[ -n "$REF" && ! -f "$REF" ]]; then
  echo "ERROR: ref image not found: $REF" >&2
  exit 2
fi

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}"
SYSPROMPT="${PLUGIN_ROOT}/skills/image/references/image-studio-prompt.md"
[[ -f "$SYSPROMPT" ]] || { echo "ERROR: image-studio-prompt.md not found at $SYSPROMPT" >&2; exit 3; }

# 작업 디렉토리 — manifest, prompt, log (refine 복구성 + 디버깅)
WORK_DIR="$(dirname "$TARGET")/.imagen-full"
mkdir -p "$WORK_DIR"
TS=$(date +%Y%m%d-%H%M%S)
MANIFEST="${WORK_DIR}/manifest-${TS}.json"
PROMPT_OUT="${WORK_DIR}/prompt-${TS}.md"
CODEX_LOG="${WORK_DIR}/codex-${TS}.log"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTRACT="${SCRIPT_DIR}/extract_image.py"

sha1_of() { # shasum은 윈도우 Git Bash의 일반 셸과 일부 리눅스에 없다 — 있으면 쓰고 없으면 sha1sum
  if command -v shasum >/dev/null 2>&1; then shasum "$1"; else sha1sum "$1"; fi | awk '{print $1}'
}

measure_dims() { # echo "W H"
  local f="$1" w="" h=""
  if command -v sips >/dev/null 2>&1; then
    w=$(sips -g pixelWidth  "$f" 2>/dev/null | awk '/pixelWidth/{print $2}')
    h=$(sips -g pixelHeight "$f" 2>/dev/null | awk '/pixelHeight/{print $2}')
  fi
  [[ -n "$w" && -n "$h" ]] && echo "$w $h"
  return 0   # set -e 가드: 측정 실패해도 비0 반환 금지 (DIMS=$(...) 중단 방지)
}
aspect_warn() { # args: W H "ew:eh"
  local w="$1" h="$2" exp="$3" ew eh got expr diff tol
  [[ -z "$exp" || -z "$w" || -z "$h" ]] && return 0
  ew="${exp%%:*}"; eh="${exp##*:}"
  [[ "$ew" =~ ^[0-9]+$ && "$eh" =~ ^[0-9]+$ && "$eh" -ne 0 && "$h" -ne 0 ]] || return 0
  got=$(( w * 1000 / h )); expr=$(( ew * 1000 / eh ))
  diff=$(( got > expr ? got - expr : expr - got )); tol=$(( expr * 15 / 100 ))
  (( diff > tol )) && echo "WARN: aspect mismatch — 요청 ${exp}, 실제 ${w}x${h}. gpt-image-2는 비율을 보장하지 않음(후처리 금지로 보정 불가)." >&2
  return 0   # set -e 가드: 비율 일치 시에도 0 반환 (&& 호출부 중단 방지)
}

# Path 보안 (workspace 하위 제한 — prompt injection 방어)
case "$TARGET" in
  /Users/*|/tmp/*|/var/folders/*|/private/tmp/*|/private/var/folders/*) ;;
  *) echo "ERROR: target path must be under user workspace: $TARGET" >&2; exit 6;;
esac

# Preflight
command -v codex >/dev/null 2>&1 || { echo "ERROR: codex CLI not installed" >&2; exit 3; }

# codex 호출 전용 프록시 우회 (근거·해제 방법은 imagen.sh 의 같은 블록 주석 참조).
codex_run() {
  if [[ "${PUMASI_IMAGE_KEEP_PROXY:-0}" == "1" ]]; then
    codex "$@"
  else
    env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
        -u ALL_PROXY -u all_proxy codex "$@"
  fi
}
if [[ -n "${HTTP_PROXY:-}${HTTPS_PROXY:-}${http_proxy:-}${https_proxy:-}" \
      && "${PUMASI_IMAGE_KEEP_PROXY:-0}" != "1" ]]; then
  echo "[imagen-full.sh] 로컬 프록시 감지 — codex 호출에서만 우회합니다 (해제: PUMASI_IMAGE_KEEP_PROXY=1)." >&2
fi

# codex가 남긴 실패 사유 첫 줄 (없으면 빈 문자열).
codex_error() {
  local reason
  reason=$({ grep -hoE 'image generation failed: [^"\]+' "$@" 2>/dev/null || true; } | head -n1)
  [[ -z "$reason" ]] && reason=$({ grep -hoE 'error=[^"\]{1,200}' "$@" 2>/dev/null || true; } | head -n1)
  printf '%s' "$reason"
  return 0
}

CODEX_VERSION=$(codex_run --version 2>/dev/null | head -n1)
FLAG_STATE=$(codex_run features list 2>&1 | awk '/^image_generation/ {print $NF}' | head -n1)
if [[ "$FLAG_STATE" != "true" ]]; then
  codex_run features enable image_generation >/dev/null 2>&1 || true
fi

# 구조화된 작업 정의 (prompt injection 표면 축소)
CODEX_PROMPT=$(cat <<EOF
You are an image generation orchestrator. Execute the structured task below.

System prompt (read in full and internalize before writing the image prompt):
  ${SYSPROMPT}

Structured task:
  - intent: ${INTENT}
  - mode: ${MODE}
  - aspect: ${ASPECT}
  - quality: ${QUALITY}
  - target: ${TARGET}
  - work_dir: ${WORK_DIR}

Steps:
1. Read ${SYSPROMPT} and internalize: Specificity Gate, Cliche Avoidance, Backend Capability, Persona Library, Mode Characteristics, Output Template.
2. Write a 200-500 word English image prompt following the Output Template for mode ${MODE}.$([[ -n "$REF" ]] && printf '\n   A reference image is attached as a STYLE ANCHOR: match its visual style, color palette, lighting and rendering treatment. Do NOT re-describe the style in long prose — state that the attached reference defines the style, then describe only the subject and composition.')
3. Save the English prompt to ${PROMPT_OUT}.
4. Call your image generation tool with that prompt to generate EXACTLY ONE image, immediately on this turn (the wrapper saves the file).
5. Do NOT copy, move, or rename the generated original; do NOT post-process (no sips/ImageMagick/Pillow/resize/recoding). The calling wrapper collects and saves the file.
6. Write a manifest JSON to ${MANIFEST} with these fields exactly (leave sha1/file_info as the literal string "PENDING" — the wrapper fills them after it copies):
   { "codex_version": "${CODEX_VERSION}", "feature_flag_state": "${FLAG_STATE}",
     "intent": <string>, "mode": "${MODE}", "aspect": "${ASPECT}", "quality": "${QUALITY}",
     "target_path": "${TARGET}", "prompt_path": "${PROMPT_OUT}",
     "sha1": "PENDING", "file_info": "PENDING", "exit_code": 0 }
7. Final stdout: exactly one line — "PROMPT_WRITTEN=${PROMPT_OUT}"

Forbidden:
- Leaving text fields blank for post-composition (in-image text rendering only)
- Copying/moving/post-processing the generated image (the wrapper owns the save)
- Writing files outside ${WORK_DIR}
- Echoing the long English prompt to stdout (write only to file)
EOF
)

# Codex 실행 — 파일 저장(수집)은 wrapper가 결정적으로 수행.
# < /dev/null: exec가 stdin EOF를 무한 대기(헤드리스 행)하는 것 방지.
# ⚠️ 반드시 codex_run(프록시 우회) 경유 — 직접 codex 호출은 로컬 프록시 상속으로 이미지 엔드포인트가 죽는다(2026-07-23 실측).
# ⚠️ 레퍼런스는 --image=<path> 형태만 — `-i FILE...`은 가변 인자라 뒤따르는 프롬프트를 경로로 삼킨다(실측 2026-08-22).
JSON_OUT="${WORK_DIR}/events-${TS}.jsonl"
GEN_DIR="${CODEX_HOME:-$HOME/.codex}/generated_images"
MARKER=$(mktemp -t imagen-full-marker.XXXXXX)
REF_ARGS=()
[[ -n "$REF" ]] && REF_ARGS+=( "--image=$REF" )
# 대화 기록을 디스크에 남기지 않는다 — 기록 하나에 그림이 통째로 들어가 장당 6~7MB씩 쌓이는데 다시 읽을 일이 없다.
# 그림을 generated_images에 저장하는 codex 0.147 이상에서만 쓴다. 더 옛 codex는 아래 2차 회수가 이 기록에서 그림을 꺼낸다.
# 남기려면 PUMASI_IMAGE_KEEP_SESSION=1.
SESSION_ARGS=()
if [[ "${PUMASI_IMAGE_KEEP_SESSION:-0}" != "1" ]] && codex_run --version 2>/dev/null \
    | awk 'match($0, /[0-9]+\.[0-9]+/) { split(substr($0, RSTART, RLENGTH), v, "."); ok = v[1] > 0 || v[2] >= 147; exit } END { exit !ok }'; then
  SESSION_ARGS+=( --ephemeral )
fi

if ! codex_run exec --json \
    ${SESSION_ARGS[@]+"${SESSION_ARGS[@]}"} \
    --skip-git-repo-check \
    --dangerously-bypass-approvals-and-sandbox \
    ${REF_ARGS[@]+"${REF_ARGS[@]}"} \
    "$CODEX_PROMPT" < /dev/null > "$JSON_OUT" 2> "$CODEX_LOG"; then
  echo "ERROR: codex exec failed. Log: $CODEX_LOG" >&2
  echo "FALLBACK_HINT: caller should retry with imagen.sh + Claude-written prompt" >&2
  exit 4
fi

# 생성 이미지 회수 → TARGET.
# 0차: generated_images/<thread_id>/exec-* (codex 0.147+ 실측 경로 — stdout에 base64 없음).
#      stdout의 thread.started.thread_id == 디렉토리명(실측)이라 동시 실행과 경합하지 않는다.
# 0.5차: thread_id 미획득 시 마커(시각) 폴백. 1차 stdout base64, 2차 rollout (구버전 호환).
pick_newest() {
  find "$1" -type f \( -name 'exec-*.png' -o -name 'exec-*.jpg' -o -name 'exec-*.webp' \) \
       -newer "$MARKER" 2>/dev/null | while read -r f; do
    printf '%s\t%s\n' "$(stat -c '%Y' "$f" 2>/dev/null || stat -f '%m' "$f" 2>/dev/null || echo 0)" "$f"
  done | sort -rn | head -n1 | cut -f2-
}
NEWEST=""
THREAD_ID=$(grep -hoE '"thread_id"[[:space:]]*:[[:space:]]*"[0-9a-f-]{36}"' "$JSON_OUT" 2>/dev/null \
            | head -n1 | grep -oE '[0-9a-f-]{36}' || true)
if [[ -n "$THREAD_ID" && -d "$GEN_DIR/$THREAD_ID" ]]; then
  NEWEST=$(pick_newest "$GEN_DIR/$THREAD_ID")
elif [[ -z "$THREAD_ID" && -d "$GEN_DIR" ]]; then
  NEWEST=$(pick_newest "$GEN_DIR")
fi
rm -f "$MARKER" 2>/dev/null || true
if [[ -n "$NEWEST" && -s "$NEWEST" ]]; then
  cp "$NEWEST" "$TARGET"
  SOURCE_DESC="codex generated_images ($NEWEST)"
elif python3 "$EXTRACT" "$JSON_OUT" "$TARGET" >/dev/null 2>&1; then
  SOURCE_DESC="codex exec --json (stdout)"
else
  SID=$(grep -hoE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' "$CODEX_LOG" "$JSON_OUT" 2>/dev/null | head -n1 || true)
  ROLL=""
  [[ -n "$SID" ]] && ROLL=$(find "$HOME/.codex/sessions" -name "rollout-*${SID}.jsonl" 2>/dev/null | head -n1 || true)
  if [[ -n "$ROLL" ]] && python3 "$EXTRACT" "$ROLL" "$TARGET" >/dev/null 2>&1; then
    SOURCE_DESC="session rollout ($ROLL)"
  else
    echo "ERROR: codex exec produced NO image (generated_images/stdout/rollout 어디에서도 산출물 없음)" >&2
    echo "FALLBACK_HINT: caller should retry with imagen.sh + Claude-written prompt" >&2
    tail -30 "$CODEX_LOG" >&2
    exit 5
  fi
fi
[[ -s "$TARGET" ]] || { echo "ERROR: target not created or empty: $TARGET" >&2; exit 5; }
[[ -f "$PROMPT_OUT" ]] || echo "WARN: prompt artifact not written — refine 복구 어려움" >&2

# 정보 + manifest 채움 (PENDING → 실제값)
SHA1=$(sha1_of "$TARGET")
FILE_INFO=$(file -b "$TARGET" 2>/dev/null || echo "unknown")
SIZE=$(wc -c < "$TARGET" | tr -d ' ')
if [[ -f "$MANIFEST" ]] && command -v jq >/dev/null 2>&1; then
  tmp_mf=$(mktemp -t imagen-mf.XXXXXX)
  if jq --arg s "$SHA1" --arg fi "$FILE_INFO" --arg src "$SOURCE_DESC" \
        '.sha1=$s | .file_info=$fi | .source=$src' "$MANIFEST" > "$tmp_mf" 2>/dev/null; then
    mv "$tmp_mf" "$MANIFEST"
  else
    rm -f "$tmp_mf"
  fi
else
  [[ -f "$MANIFEST" ]] || echo "WARN: manifest not written — refine 복구 어려움" >&2
fi

# 비율 실측 + 요청 aspect와 큰 괴리 시 경고
DIMS=$(measure_dims "$TARGET")
[[ -n "$DIMS" ]] && aspect_warn ${DIMS} "$ASPECT"
DIM_STR="${DIMS// /x}"; [[ -z "$DIM_STR" ]] && DIM_STR="(unmeasured)"

# 짧은 보고 (Claude 측 토큰 절감 — 영문 prompt 본문은 보내지 않음)
echo "MANIFEST=${MANIFEST} SHA1=${SHA1} SIZE=${SIZE} DIMS=${DIM_STR} SOURCE=${SOURCE_DESC} TARGET=${TARGET}"
