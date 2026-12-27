# Changelog

## 1.26.4 (2026-12-27)

- 그림을 만들 때 Codex 대화 기록을 디스크에 남기지 않는다. 기록 하나에 그림이 통째로 들어가 장당 6~7MB씩 `~/.codex/sessions`에 쌓였다. `imagen.sh`·`imagen-full.sh`가 `codex exec`에 `--ephemeral`을 붙인다. 그림 파일은 전과 같이 `~/.codex/generated_images`에 남는다.
- 그림을 스스로 저장하지 않는 codex 0.146 이하에서는 전과 같이 기록을 남긴다(기록에서 그림을 꺼내야 한다). 기록이 필요하면 `PUMASI_IMAGE_KEEP_SESSION=1`.

## 1.26.3 (2026-12-27)

- **`shasum`이 없는 셸(윈도우 Git Bash의 일반 셸, 일부 리눅스)에서 이미지를 만들어 저장하고도 실패로 끝나던 문제 수정.** `shasum`이 없으면 `sha1sum`을 쓴다. 윈도우에서 한글이 든 Codex 기록을 읽다가 멈출 수 있던 것도 고쳤다.
- **작업 폴더의 파이썬 파일을 실행하던 문제 수정.** 첫 실행 설정(`setup.sh`)과 이미지 스크립트(`imagen.sh`)가 파이썬을 `-I -X utf8`로 띄워 작업 폴더의 `json.py`·`re.py` 같은 파일을 부르지 않는다.
- **윈도우에서 ChatGPT 웹 이미지 도구(`webgen.py`)가 시작하자마자 멈추던 문제 수정.** 윈도우에 없는 잠금 모듈(`fcntl`)을 불렀다. 윈도우에서는 `msvcrt`로 잠그고, 입출력은 늘 UTF-8로 읽고 쓴다.
- **윈도우에서 npm으로 깐 `codex` 같은 워커를 "없음"(`missing_cli`)으로 보던 문제 수정.** npm은 윈도우에 `codex.exe`가 아니라 `codex.cmd`를 깔아 이름만으로는 띄울 수 없었다. 처음 쓸 때 부품(`yaml`)을 까는 `npm`도 같은 까닭으로 실패했다. 이제 `.cmd`가 가리키는 프로그램을 직접 띄우고, 시간이 넘거나 멈추라고 하면 그 자식까지 끈다.

## 1.26.2 (2026-12-07)

- 이미지 회수가 Linux·Windows Git Bash(GNU stat)에서 `exit 5`로 끝나던 문제를 고쳤다. `imagen.sh`·`imagen-full.sh`·`imagen-cleanup.sh`가 GNU `stat -c '%Y'`를 먼저 쓰고 BSD `stat -f '%m'`로 넘어간다. CI(ubuntu)에서 `test-imagen-capture.sh`도 돌린다. 제보와 수정안: @shintaekjoo-beep (#7)

## 1.26.1 (2026-12-05)

- gajae-code(`gjc`) 워커를 뺐다. 워커 선택지·외주 워커 표·config 예시·README·`references/workers/gjc.md`·회귀 테스트에서 모두 지웠다. 남은 워커는 Codex·Claude·Grok CLI·Cursor·Antigravity·Grok Bot 팀이다.

## 1.26.0 (2026-12-04)

- `results` 텍스트 출력에서 워커 출력이 5만 자를 넘으면 앞부분 미리보기와 `output_id`만 보여 주고, 전체는 새 `output <JOB_DIR> <output_id>` 명령이나 파일 경로로 회수한다(`--json`은 그대로 전체). 출처 개념: ida-pro-mcp의 큰 출력 output_id.

## 1.25.0 (2026-11-23)
- **Codex에서도 같은 스킬로 동작.** `/pumasi`의 인자 없음 질문을 명령에서 `skills/pumasi/SKILL.md`로 옮기고 명령은 첫 실행 설정 + 스킬 호출만 남겼다(Claude Code 동작 동일). 두 스킬에 "실행 환경" 블록과 `references/codex.md`를 추가해 Codex 질문 도구 순서, 호스트 `codex`(기본 워커 Claude Code)와 Codex 워커 중첩 호출 주의, 이미지 Codex 백엔드의 네이티브 도구 직접 호출을 적었다.

## 1.24.1 (2026-11-23)
- **ChatGPT 웹 레인을 GIF 전용으로 축소.** Codex가 Images 2.6을 쓰게 되면서 정지 이미지 백엔드 선택지는 Codex·Grok 둘만 남겼다. 웹 레인은 애니메이션 GIF 요청에만 자동으로 쓴다 — codex-cli 0.171은 `image_generation_animation` 플래그를 켜도 서버가 `GIF output is not enabled for this request`로 거절한다(2026-11-23 실측).

## 1.24.0 (2026-11-22)
- Task gates in the worker prompt
- Goal, context, files, done criteria, boundaries, report order
- Worker CLI docs split

## 1.23.1 (2026-11-08)
- **웹 레인 조기 실패 수정.** 12프레임처럼 오래 걸리는 GIF는 생성 중 턴에 "ChatGPT 답변:" 라벨만 보이고 스트리밍 표시도 없는 구간이 있어, 25초 무변화 후 "이미지 없음"(exit 5)으로 잘못 끝났다(실측 2건 — 두 대화 모두 실제로는 12프레임 GIF가 완성돼 있었다). 라벨만 있는 텍스트는 거부·무응답 판정에 쓰지 않는다. 실제 거절 문장은 그대로 잡는다. 재시험: 12프레임 GIF 45초 성공.

## 1.23.0 (2026-11-08)
- **ChatGPT 웹 레인 추가(`/pumasi:image` 세 번째 백엔드).** 백엔드 질문에 ③ ChatGPT 웹이 생겼다. 로그인된 ChatGPT 웹 세션을 전용 브라우저(CDP 9224)로 자동화해 생성한다. 브라우저 코어는 insane-review의 `pack_and_ask.py`에서 필요한 부분(함수 52개, 636줄)만 AST로 추출해 `scripts/chatgpt_web_core.py`로 벤더링했다 — insane-review 설치 없이 동작한다. 비공개로 쓰던 insane-image-web을 품앗이 안으로 옮긴 것이다(`imagen.sh --backend web` → `scripts/webgen.py`). 구 `~/.insane-image-web/` 프로필에 로그인돼 있으면 그대로 이어 쓴다.
- **애니메이션 GIF.** Codex 이미지 도구는 인자가 prompt·참조 이미지·투명 배경뿐이라 GIF를 만들 수 없다(codex-cli 0.167 실측: "애니메이션 GIF를 출력할 수 없습니다"로 거부). ChatGPT 웹은 GIF가 나온다(실측: 8프레임·150ms 요청 그대로). GIF·움짤 요청은 묻지 않고 웹 레인으로 보낸다. 결과 보고에 `format:`·프레임 수가 찍힌다.
- **2026-11 ChatGPT UI 대응.** 턴이 `div[data-chatgpt-search-message-ids]`로 바뀌고 생성 이미지가 `blob:` URL로 나오며 copy 버튼 테스트 ID가 사라져, 구 insane-image-web은 완료 판정·회수가 모두 실패했다(exit 5). 완료 판정을 "이미지별 편집·공유 버튼 + 연속 관측 안정"으로, 회수를 페이지 안 blob fetch로 바꿨다. 구 DOM도 계속 지원한다.
- **모델 판별 문구 정리.** C2PA softwareAgent가 2026-11부터 `ChatGPT gpt-image`로만 찍혀 버전을 가를 수 없다. 기대 모델 비교(-unverified 접미사)는 없앴고, `model:` 줄은 출처 표시로만 남겼다. Codex 레인 표기에서 `gpt-image-2`를 뺐다.

## 1.22.0 (2026-11-03)
- **Grok Bot 팀 재생성 버그 수정.** 앱(0.78.x)이 봇 레코드를 `name="이름 · 타이틀", title=""`로 합쳐 저장해 이름 정확 일치가 영원히 실패했고, `team apply`마다 봇 5종이 새로 생겼다(11-03 실측: 지휘 봇 4개·중복 약 15개). 이름 비교를 base·lane 분해로 바꾸고, 같은 이름이 여럿이면 가장 오래된 봇을 정본으로 쓴다(`resolve`·`team`·`doctor` 공통). 여분은 `team plan`에 `extra`로 표시, `team apply --prune --admin`으로 삭제.
- **레인(lane).** `team.json`의 `lanes`(기본 3)만큼 팀을 여러 벌 둔다(레인 2부터 `품앗이#2`, `품앗이-리서치#2`…). `run`은 장부의 열린 job과 봇 턴 상태로 빈 레인을 고르고, 선택 순간은 `~/.grokbot/locks/<botId>` mkdir 잠금으로 보호한다 — 여러 세션이 동시에 품앗이를 써도 대화가 섞이지 않는다. JOB 봉투에 `lane: #k`가 들어가고 역할 봇 이름도 레인 이름으로 치환된다. `cancel`은 같은 레인의 봇만 멈춘다.
- `doctor`에 "품앗이 레인" 행 추가(레인 목록·중복 수). 오프라인 테스트에 이름·레인 케이스 추가.

## 1.21.1 (2026-11-03)
- **적극 분산 원칙.** 규모 분기표에서 태스크 3~4개를 "사용 가능"에서 "기본 — 호스트가 먼저 제안"으로, 5개 이상을 "필수"로 올렸다. 조사·문서·브라우저는 Grok Bot 팀, 코드는 Codex가 기본이고 섞이면 라운드 1 Grok Bot → 라운드 2 Codex. 같은 라운드는 전부 동시 spawn, 워커 수 상한 없음(상한은 각 CLI 쿼터·429). 30일 실측 품앗이 호출 20회 — 규모가 맞는데 직접 코딩한 경우가 더 많았다.

## 1.21.0 (2026-10-14)
- **SSH 없는 산출물 회수(대화 회수).** `~/.grokbot/config.json`에 ssh가 없거나 SSH가 안 되면 지휘 봇에게 파일을 base64 블록으로 메시지에 실어 보내게 하고 받는다(`fetch <job> --chat`, run 종료 시 자동). 경로 탈출(`..`·절대경로)은 거부하고, 받은 뒤 MANIFEST 해시를 맥에서 다시 계산해 대조한다. 실측: 파일 5개 56초, 해시 4/4 일치.
- **`grokbot doctor`.** 앱 버전, 세션 파일 형식, 게이트웨이 RPC 응답 모양(완료 판정에 쓰는 필드), 팀 선언 일치, 회수 채널을 읽기 전용으로 점검한다. 앱 업데이트로 비문서 API가 바뀌었는지 먼저 확인하는 용도.
- **`--partial-ok`.** 지휘 봇이 partial로 닫아도 회수·해시 검증이 통과하면 종료 코드 0. 품앗이가 error로 건너뛰지 않고 게이트로 내용을 직접 판정한다.
- **MANIFEST 검증 허점 수정.** `{files:[...]}` 형식이면 검증을 건너뛰고 통과하던 문제를 고쳤다. 두 형식 모두 읽고, 해시로 검증된 파일이 0개면 실패다. 오프라인 회귀 테스트 추가.
- **팀 프로토콜.** §4 검증 봇은 goal·deliverables·constraints의 완료 기준으로만 판정(일반 스타일 지침은 "참고 의견"), §6 MANIFEST는 상대경로 JSON 배열, §7 회수 요청 절차, §8 `origin: grokbot`(Grok Bot 앱에서 품앗이 팀에 job을 보내고 `reply_to` 봇이 보고를 받는다).

## 1.20.1 (2026-10-14)
- **gptaku-core 라우팅 조정.** 실제 대화에서 잘못 지목된 사례에 맞춰 `routing.json`의 키워드·제외어를 고쳤다. gptaku-core 0.1.1과 함께 적용된다.

## 1.20.0 (2026-10-14)
- **워커 선택지 정리.** "혼합(Codex + Grok Bot)" 선택지를 없애고 "Antigravity(agy)"를 독립 선택지로 올렸다. 선택지는 호스트 기본(Codex) / Grok Bot 팀 / Antigravity(agy) / 다른 CLI(Grok CLI·Cursor·gjc). task마다 다른 워커를 쓰는 기능 자체는 남아 있고, 사용자가 명시할 때만 쓴다. 단계형 실행 예시도 "라운드 1 Grok Bot 조사 → 라운드 2 Codex 구현"으로 바꿨다.

## 1.19.0 (2026-10-13)
- **단계형 실행.** `start-round --round N --note "<호스트 결정>"`: 앞 라운드 결과를 읽은 호스트의 결론을 다음 라운드 프롬프트에 `## 호스트 결정` 블록으로 넣고 `job.json`의 `roundNotes`에 남긴다. 조사→구현처럼 앞 결과가 뒤 지시를 바꾸는 작업, 특히 혼합(Grok Bot 조사 + Codex 구현)의 기본 흐름으로 SKILL.md에 정리했다. partial 결과는 그대로 넘기지 않고 호스트가 결론을 정하거나 재위임한다.
- **후보 경쟁(`candidates: 2~3`).** 정답을 기계로 판정할 수 없는 task(조사 방향·이름·문구·설계안)를 같은 라운드에서 N개 후보로 펼친다(`<name>~c1..`, `candidate_commands`로 후보마다 다른 워커). 후보 번호·산출물 접미사·다른 후보 파일 금지가 지시에 자동으로 붙고, 호스트가 기준표로 하나를 고른다. 최대 3개, 코드 task(게이트로 판정되는 것)에는 쓰지 않는다.
- **Grok Bot 팀 프로토콜 강화.** §0 역할 경계: 지휘 봇은 plan·status·MANIFEST만 쓰고 산출물 본문을 쓰지 않으며, 판정은 품앗이-검증만, SUMMARY.md는 품앗이-정리(작은 job은 검증 봇)가 쓴다. job 지시문이 어긋나도 경계가 우선한다. 접수 즉시 기록, 단계별 마감·1회 재지시, status.json에 job 전체 상태·blocked_approval·cancelled, ok/partial/failed 판정 기준. 같은 경계를 브릿지 봉투에도 실어 스킬을 못 읽어도 지키게 했다. 봇 설명 3개(지휘·검증·정리) 갱신.
- 검증: node 테스트 36(신규 3: 후보 펼침·상한 거부·라운드 note), 워커 명령 18, grokbot 13. 실측 — 후보 2개(이름 짓기)가 서로 다른 접근으로 병렬 완료·게이트 통과, 단계형(Grok Bot 조사 partial → 호스트 결정 note → Codex 구현) 게이트 통과·기대값 5/5, "지휘 봇이 직접 검증하라" 지시에도 검증 봇이 판정·SUMMARY 작성.

## 1.18.1 (2026-10-13)
- **업데이트 후 첫 실행이 `Missing runtime dependency: yaml`로 멈추던 문제 수정.** `skills/pumasi/node_modules`는 git에 없어서 플러그인 캐시를 교체하면 사라진다(1.17.1 캐시에만 수동 설치본이 있었고 1.17.2·1.18.0 캐시에는 없었다). 이제 `pumasi-job.js`가 `yaml`을 못 찾으면 스킬 폴더에서 `npm install --omit=dev`를 한 번 실행하고 다시 불러온다. 설치도 실패하면 기존 안내 메시지를 그대로 낸다.
- 검증: `node_modules` 없는 새 사본에서 자동 설치 후 설정 파싱 통과. node 테스트 33·워커 명령 18·grokbot 13 통과.

## 1.18.0 (2026-10-13)
- **Grok Bot 팀 워커 추가.** Grok Bot 앱의 클라우드 봇 팀(지휘·리서치·브라우저·코딩·검증·정리)에 job을 맡기는 브릿지 `skills/pumasi/scripts/grokbot/grokbot.mjs`를 번들했다. 데스크톱 앱 세션을 재사용하는 비공식·비문서 내부 API라 앱 업데이트로 깨질 수 있다(맥 전용, Grok Bot 앱 로그인 필요). 웹 조사·출처 확인·문서·브라우저 작업용이며 로컬 레포는 고치지 않는다.
- **워커 선택(Phase 0.5) 재구성.** 호스트 기본 / Grok Bot 팀 / 혼합(코드는 Codex, 조사·문서는 Grok Bot — 같은 과제 중복 금지) / 다른 CLI(Grok CLI·Cursor·agy·gjc). 요청이나 프로젝트 config에 워커가 이미 있으면 묻지 않는다.
- 팀은 `team/team.json` 선언을 `grokbot team apply --admin`으로 계정에 반영한다(이름 기준 생성·갱신, 삭제 없음). 공용 스킬 "품앗이 job 프로토콜"이 계획 파일·병렬/순차 위임·검증 필수·MANIFEST/SUMMARY·`JOB_DONE` 줄을 정한다. job 중 오너에게 선택지를 띄우지 않고 되돌릴 수 있는 결정은 기본값으로 진행한다.
- 브릿지: 엄격한 완료 판정(마지막 줄 형식·status 열거·steps·정확한 out 경로), job 장부 `~/.grokbot/jobs`와 `watch`(재접속)·`cancel`(팀 봇 중단 확인+지휘 봇 통지)·`--queue`(지휘 봇당 job 1개), 기본 금지 규칙 고정(`--constraints`는 덧붙음), 관리 명령 `--admin` 게이트, `~/.grokbot/config.json`의 SSH로 산출물 회수·MANIFEST 해시 검증(`fetch`, run이 자동 수행, partial·failed도 회수). 종료 코드 0 성공 · 3 대기 · 4 진행 중 · 5 partial · 6 failed · 7 취소 · 8 회수 실패.
- 검증: `test-offline.mjs` 13건(완료 오판 재현 사례·관리 명령 게이트), 실계정 E2E(지휘 봇 위임 리서치→검증→정리 ok 3/3, watch 재접속, 동시 job 거절, cancel 확인, 자동 회수 succeeded), 품앗이 혼합 실행(Codex slugify done + Grok Bot 조사 partial 회수·게이트 통과). insane-review(Pro) 리뷰의 P0 지적을 반영했다.

## 1.17.2 (2026-10-13)
- **gptaku-core 라우팅 적용.** `gptaku-core`를 의존성으로 선언하고 `routing.json`을 추가해, 이 플러그인 스킬에 맞는 요청이 오면 직접 처리하거나 기본 도구를 쓰기 전에 이 스킬을 먼저 쓰게 했다. 기존 사용자는 업데이트 후 `/reload-plugins`를 실행하거나 플러그인을 다시 설치해야 gptaku-core가 함께 설치된다. 끄기: `GPTAKU_ROUTER=off`.

## 1.17.1 (2026-09-24)

`/pumasi:image` 버그 수정 릴리즈. 이미지 프롬프트 작성 규약(Image Studio v3.1)은 바꾸지 않는다 — 설계 우선 작성 계약 v4를 블라인드 A/B(32장)로 비교했으나 우위가 없어 기각했다.

- **Grok 백엔드 복구.** `imagen.sh`가 PATH의 `grok`을 그대로 불러, npm 서드파티 `@vibe-kit/grok-cli`가 앞에 있는 환경에서 `unknown option '--no-auto-update'`로 매번 실패했다. 이제 `GROK_BIN` > `~/.grok/bin/grok` > PATH 순으로 찾고, `--version`이 xAI grok이 아니면 이유를 알리고 exit 3으로 멈춘다. `--no-auto-update`는 받는 빌드에만 붙인다. Grok에 `--ref`를 2장 이상 주면 첫 장만 쓰인다고 경고한다.
- **질문 선택지를 AskUserQuestion 한도에 맞춤.** "질문당 5개 이상"은 도구 스키마(2~4개)를 넘어 호출이 실패했다 → 후보 3개 + "자동 판단". 질문 수 상한도 한 콜 4개로 통일.
- **"텍스트 공간(비워두기)" 질문 → "텍스트 배치(직접 렌더)".** 기존 선택지가 스킬 자체의 "후합성용 빈 자리 금지" 원칙과 모순이었다.
- **review 모드가 문구가 들어간 생성물을 각각 검수.** 마지막 1장만 보던 것을, 따옴표 문구를 글자 단위로 대조해 이미지별 통과/실패로 보고하도록 변경.
- 결과 보고에 C2PA `softwareAgent` 기반 `model:` 줄 추가(매니페스트가 없거나 판독 실패면 `(unverified)` — 추측하지 않음).
- 검증: `test-imagen-capture.sh` 42/42(신규: grok 플래그 호환·참조 2장 경고·이름 충돌 차단/공식 경로 우선). 실제 grok 1.0.41 생성 성공.

## 1.17.0 (2026-09-08)

- **호스트 제어 Claude 워커·compact 결과.** 현재 세션이 지휘자로 남으며 `--host omo|codex|other`는 Claude Code를 기본 워커로 선택한다. 기존 Claude Code 호스트의 Codex 기본값과 task/default의 명시적 command 우선순위는 유지한다. 선택한 호스트·워커는 후속 라운드와 재시도에도 보존한다.
- Claude 워커에 프롬프트를 stdin으로 전달하고 JSON `structured_output`을 기존 `report.json` 계약으로 정규화한다. 오류·누락·잘못된 보고서·비정상 종료·시간 초과·취소를 성공으로 처리하지 않으며, 출력 회수와 보고서 정규화가 끝난 뒤 종료 상태를 게시한다.
- `results --compact`는 원문 컨텍스트를 반복하지 않고 구조화 보고서·실패 정보·원본 아티팩트 경로를 반환한다. 명시적으로 공유를 허용한 읽기 전용 게이트는 같은 실행 안에서 성공 결과를 재사용하며 task별 귀속을 유지한다.
- 검증: 호스트 선택·Claude 워커·compact 결과·공유 게이트 Node 테스트 33건과 기존 워커 명령 회귀 검사 통과. README 5개 언어와 `docs/host-workers.md`의 사용 안내는 기능 병합에 포함되어 있다.

## 1.16.1 (2026-09-04)

- README(en/ko)에 `/pumasi:image` 이미지 생성 스킬 섹션 추가 — plugin.json이 광고하는 기능 절반이 README에 없었음(Codex gpt-image-2 / Grok image_gen 백엔드, 비율·텍스트 렌더 특성)
- Requirements의 워커 목록 보강: Codex(기본) 외 Grok·Cursor CLI(cursor-agent)·Antigravity(agy)·gajae-code(gjc) 대체/혼합 워커 4종 — SKILL.md엔 있었으나 README는 Grok만 언급
- (kkirikkiri E2E 감사 확정 발견 반영)


## 1.16.0 — 2026-08-27

- **Cursor CLI(`cursor-agent`)를 외주 워커로 추가.** Cursor Ultra 구독을 품앗이 워커로 활용한다 — command 문자열 방식이라 코드 변경 없이 설정만으로 동작.
  ```yaml
  command: "cursor-agent -p --force --output-format text"
  ```
  - **모델 선택이 최대 강점**: `--model`로 `composer-2.5`, `gpt-5.3-codex-*`, **`claude-opus-5-thinking-high`/`claude-fable-5-thinking-high`** 지정 가능 — Claude Max 쿼터 소진 시 Cursor 구독으로 Opus/Fable 작업을 잇는 우회 경로.
  - `--force` 필수 — 없으면 "Do you trust the contents of this directory?"에서 비대화형 즉사(파일 생성 0건). CLI 안내대로 `--trust`/`--yolo`/`-f` 중 아무거나면 된다. codex 전용 `--output-schema` 미주입 → output.txt 기반 통합(graceful).
  - **실측 E2E(2026-08-27, 2026.08.25 빌드)**: 워커 2개 동시 실행(`--model composer-2.5` + 기본) 둘 다 exit 0, 게이트 4/4 통과, 47~59초, `output.txt` 정상 회수, `report.json` 미생성(설계대로).
  - 회귀 테스트에 `cursor-agent` 케이스 추가 — 이름에 `codex`가 없어도 전용 플래그가 새지 않는지, `--force`/`--model`이 보존되는지, 프롬프트가 마지막 positional로 가는지 고정. **18/18 통과**.
  - 설치 안내 교정: `curl https://cursor.com/install -fsS | bash`. 동일 바이너리가 `agent`로도 심링크되지만 grok CLI(`~/.grok/bin/agent`)와 이름이 충돌하므로 config에는 `cursor-agent`를 쓴다.
  - ⚠️ 훅 충돌: Orca 등이 남긴 `~/.cursor/hooks.json` preToolUse 잔재가 있으면 "환경 훅 오류" 로 전 작업 실패 — 트러블슈팅 명시.
  - 워커 선택 AskUserQuestion(Phase 0.5) 선택지와 "외주 워커 교체" 절에 반영. `pumasi.config.yaml`에 `cursor`/`cursor-opus` 예시 command 주석 추가.

## 1.15.0 — 2026-08-26

- **워커/백엔드 선택 AskUserQuestion 추가.** v1.13.0(grok 워커)·v1.14.0(`--backend grok`)으로 실행 경로는 이미 있었지만 SKILL 플로우에 질문 단계가 없어 항상 codex 기본값으로 직행하던 문제를 수정.
  - `/pumasi`(코드): Phase 0.5 신설 — 기획 승인과 **같은 AskUserQuestion 콜**에 워커 문항(Codex 권장 / Grok / 혼합 / agy·gjc) 포함. 사용자가 요청에서 워커를 지명했으면 스킵. 선택 직후 `command -v` 설치 확인(grok은 `~/.grok/bin/grok` 폴백), 미설치면 codex 폴백.
  - `/pumasi:image`: Step 3 질문 배치 0순위에 백엔드 문항(Codex gpt-image-2 권장 / Grok image_gen — SuperGrok 0원, 비율 9:16·16:9·1:1 한정) 추가. Grok 선택 시 비율 선택지 3종 제한 + 퀄리티 질문 스킵. Step 6에 `--backend` 인자 문서화.
- **grok 백엔드 확장자 오표기 수정.** grok 산출물(JPEG)을 `.png` 이름 그대로 복사하던 것을, 소스 확장자와 다르면 타깃 확장자를 자동 조정하고 최종 경로를 `path:`로 보고하도록 수정. 회귀 테스트 갱신(32/32 통과).

## 1.13.0 — 2026-08-23

- **Grok CLI(`grok`)를 외주 워커로 추가.** `defaults.command` 또는 task별 `command`에 지정하면 바로 쓸 수 있다 — 품앗이는 command 문자열 방식이라 코드 변경 없이 설정만으로 동작한다.
  ```yaml
  command: "grok --no-auto-update --no-alt-screen --sandbox workspace --always-approve -p"
  ```
  - **샌드박스가 기본 off**라(codex와 반대) `--sandbox workspace`로 조인다. 자동 업데이터가 실행 중 끼어들지 않도록 `--no-auto-update` 필수.
  - codex 전용 `--output-schema/-o`는 주입되지 않으므로 `report.json` 없이 `output.txt` 기반 통합(graceful). grok 자체는 `--json-schema`를 지원하지만 결과가 stdout JSON의 `.text`에 문자열로 중첩돼 파일로 떨어지지 않는다(언랩 미구현).
  - 실측(2026-08-23, grok 1.0.4): **워커 3개 동시 실행 전부 exit 0, 게이트 9/9 통과, 레이트 리밋 에러 0건, output.txt 정상**(agy의 stdout 누락 버그 없음). 소요 24~53초.
  - ⚠️ PATH 주의: `~/.grok/bin/grok`에 설치되고 셸 프로필로만 PATH에 오른다. 비대화형 셸에서 못 찾으면 절대경로로 지정한다. 또한 npm 서드파티 `@vibe-kit/grok-cli`가 같은 `grok` 이름을 쓰므로 어느 쪽이 잡히는지 확인이 필요하다.
- **문서 경계 명시**: 같은 과제를 여러 워커에게 시키는 **토너먼트는 품앗이의 기능이 아니다.** 품앗이의 본질은 *분할*이고 토너먼트는 *중복*이라 "단일 파일 작업 = 병렬 이점 없음" 규칙과 충돌한다. 경쟁·채점·승자 채택은 끼리끼리(kkirikkiri) Workflow 경로 소관. 설계 근거: `docs/design/worker-tournament/01_PRD.md`

- **회귀 테스트 추가** — `tests/test-worker-command.sh` (13 assertions). codex 전용 `--output-schema`/`-o`가 grok·agy·gjc에 누출되지 않는지를 고정한다(누출되면 워커가 알 수 없는 플래그로 즉사). 변이 테스트로 검출력 확인(`isCodex` 게이트 제거 → 4건 실패 검출).
## 1.11.6 — 2026-07-23

- **이미지 진입구 중복 제거.** 슬래시 메뉴에 `/pumasi:image`(커맨드)와 `/pumasi:pumasi-image`(스킬)가 같이 떴다. 커맨드는 "SKILL.md 읽고 그대로 해라"는 3줄 디스패처였을 뿐 실행 로직은 전부 스킬에 있었다.
  - `commands/image.md` 삭제.
  - 스킬 디렉토리 `skills/pumasi-image/` → `skills/image/`, frontmatter `name: pumasi-image` → `name: image`. 그 결과 **호출 문자열 `/pumasi:image`는 그대로 유지**되고 진입구만 하나로 줄었다.
  - 사용자 입장 변화 없음 — `/pumasi:image`도, 자연어 트리거도 전과 동일하게 동작한다.

## 1.11.5 — 2026-07-23

- **[P0] 이미지 생성이 로컬 프록시 뒤에서 100% 실패하던 문제 수정.** 환경에 `HTTP_PROXY`/`HTTPS_PROXY`가 상속돼 있으면 codex(reqwest)가 그걸 따라가고, 이미지 엔드포인트 요청이 **~153초 뒤 `network error`로 죽는다**. Claude Code를 로컬 프록시와 함께 띄우면 자식 프로세스인 codex가 자동으로 물려받기 때문에 사용자는 원인을 알 수 없었다. `imagen.sh`/`imagen-full.sh`가 **codex 호출에서만** 프록시를 벗긴다(셸 환경은 그대로). 해제는 `PUMASI_IMAGE_KEEP_PROXY=1`.
  - 실측(2026-07-23): 프록시 경유 89/89 실패(전부 153.3초에 끊김), 동일 프롬프트를 우회하면 44.6초 만에 1672×941 PNG 성공.
- **[P0] 실패 사유 표면화.** codex는 `image generation failed: network error: …`를 로그에 남기는데 래퍼가 그걸 버리고 `NO image (base64 못 찾음)`만 출력했다. 네트워크 실패와 정책 거부가 구분되지 않아 위 장애가 40회+ 오진됐다. 이제 codex 원문을 `REASON:`으로 출력하고, network error면 프록시 힌트를 덧붙인다.
- **트리거 경계 정리.** "코덱스로 이미지 만들어줘" 같은 발화가 `pumasi`(병렬 코딩)와 `pumasi-image` 양쪽에 걸리던 문제 — `pumasi` 스킬에 이미지 요청 negative 가드를 추가하고, `pumasi-image`에 `/pumasi:image`와 Codex 지칭 이미지 표현을 명시해 소유권을 한쪽으로 고정했다.
- **문서 현행화.** codex 0.145 기준 이미지 도구 이름은 `image_gen`이며 `/imagen` 슬래시는 `codex exec`에서 무효 문자열이다. 커맨드/스킬 설명의 `/imagen` 표기를 실제 동작에 맞게 교체.
- 회귀 테스트 2건 추가(실패 사유 표면화, 프록시 우회 + opt-out) — 17/17 통과.

## 1.11.4 — 2026-06-29

- **omc 잔재 제거**: pumasi-image의 프롬프트 저장 경로 `{working_directory}/.omc/imagen/` → `.imagen/`로 변경(omc 툴 의존이 아니라 디렉토리 이름만 omc 유래였음). `.gitignore`도 정리.
- **버전 하드코딩 폴백 수정**: `imagen-full.sh`·`imagen-batch.sh`가 `CLAUDE_PLUGIN_ROOT` 미설정 시 죽은 경로(`.../pumasi/1.11.0`)로 폴백하던 것을 스크립트 위치 기반(버전 무관)으로 교체.

## 1.11.3 — 2026-06-29

- **Gemini CLI 잔여 언급 제거**: provider는 이미 codex / antigravity(`agy`)로 단일화돼 있고, SKILL.md에 남아 있던 "Gemini CLI 후계" 설명 한 줄을 제거했다. 기능 변화 없음(문서 정리).

## 1.11.1 — 2026-06-22

GPT-5.5 Pro 리뷰(insane-review)가 v1.11.0에서 찾아낸 결함 수정:
- **[P0] set -e 조기 종료:** `measure_dims()`가 sips 실패 시, `aspect_warn()`가 비율 일치 시 비0을 반환해 `DIMS=$(...)` / `&& aspect_warn` 호출부가 **이미지 저장 성공 직후 스크립트를 중단**시켰다(sips 없는 비-macOS, 또는 비율이 우연히 맞는 경우). 두 함수에 `return 0` 가드 추가.
- **`extract_image.py` 검증 강화:** base64 `validate=True` + 완전한 8바이트 PNG 시그니처 + IEND 청크 + 최소 크기 확인 → 깨진/가짜(예: 12바이트) PNG를 성공 처리하던 문제 차단. 여러 이벤트 시 **마지막 유효 이미지(최종 프레임)** 선택(기존: 최대 길이).
- 회귀 테스트에 rc-safety + 가짜 PNG 거부 케이스 추가(12/12).

## 1.11.0 — 2026-06-22

- **`/pumasi:image` 생성 경로 근본 수정.** `codex exec`는 이미지를 생성해 **base64로만 반환**하고, 인터랙티브 TUI와 달리 `~/.codex/generated_images/`에 파일로 저장하지 않는다. 기존 래퍼는 그 폴더에 새 파일이 생기길 기다리다, 모델이 "원본을 타깃에 복사하라"는 지시를 지키려 **기존 스테일 파일을 복사** → *다른 프롬프트인데 같은 이미지* + sha1 가드 거짓 성공이라는 버그를 냈다.
- **수정:** `imagen.sh` / `imagen-full.sh`가 `codex exec --json`(+ `< /dev/null`로 stdin 행 방지)으로 받아 `extract_image.py`로 stdout(또는 세션 rollout)의 `image_generation_call` base64를 디코딩해 타깃에 **직접 저장**. 생성 0장이면 거짓 성공 없이 `exit 5`. 실제 codex로 1536×1024 PNG 생성 검증 완료.
- **anti-icon 가드:** 비-로고 단일 심볼 컨셉을 앱아이콘/글래스 배지로 만들지 않도록 `image-studio-prompt.md`에 Format/Medium Guard 추가.
- **비율 경고:** `sips`로 실측해 요청 비율과 15%↑ 어긋나면 경고(gpt-image는 비율 미보장, 후처리 금지라 보정 안 함).
- **`imagen-cleanup.sh`** 추가 — `generated_images/` 누적 정리(기본 dry-run, `--apply` 시 trash).
- 회귀 테스트 `test-imagen-capture.sh`(10/10) + `extract_image.py` 추가. 스테일 `PLUGIN_ROOT` 기본값 `1.8.0` → `1.11.0`.

## 1.10.3 — 2026-06-21

- The GitHub-star prompt is shown in the user's current language; on a fresh session with no language signal yet, it falls back to the language detected from your recent Claude sessions (else English).
- GitHub star is now **opt-in** — on first run the command asks once via AskUserQuestion (`네, ⭐ 눌러주기` / `아니요`) instead of auto-starring. The star logic moved into `setup.sh` and records the choice (`~/.gptaku-setup/<plugin>.star.json`) so it never re-asks. `setup.sh` no longer stars anything automatically.

## [1.10.2] - 2026-06-19

### Added — 외주 워커로 gajae-code(`gjc`) 정식 문서화

command 문자열 방식이라 코드 변경 없이 `defaults.command` / task별 `command`만 바꾸면 gjc로 외주 가능. SKILL.md "외주 워커 교체" 섹션에 agy와 나란히 gjc를 1급 옵션으로 추가.

- `command: "gjc --print"` — 프롬프트가 `--print` 뒤 positional(MESSAGE)로 자동 전달 (워커의 "마지막 positional" 패턴과 호환)
- codex 전용 `--output-schema/-o`는 gjc에 미주입 → `report.json` 없이 `output.txt` 기반 통합 (graceful, agy와 동일)
- 실측(2026-06-19): `gjc --print` 비-TTY 파이프에서 stdout 정상 캡처 (agy stdout 누락 버그 없음)
- task별 혼합 외주(codex/gjc/agy) 안내 추가

## [1.9.1] - 2026-06-05

### Added
- `references/anti-patterns.md` "Red Flags — 자가체크표" — PM(Claude)이 개발자 역할(코드 대필)을 침범하기 직전의 충동 5개를 Excuse→Reality 표로 차단. "letter만 지키고 spirit 어기지 마라" 문구 포함.

### Why
obra/superpowers `writing-skills`의 합리화 차단 패턴 도입. pumasi의 핵심 실패모드(PM이 직접 코드를 써서 Codex가 파일 저장 도구로 전락)를 실행 시점에 직격.

## [1.8.1] - 2026-05-19 — 토큰 최적화 패치

### Added
- `scripts/imagen-full.sh` — 영문 프롬프트 작성까지 Codex 위임 (feature flag `PUMASI_IMAGE_DELEGATE_PROMPT=1`)
- `scripts/imagen-batch.sh` — 여러 장 일괄 생성 (partial success + per-item retry manifest)
- SKILL.md "운영 규칙" 섹션 — 토큰 효율 5개 규칙 명문화

### Changed
- SKILL.md Step 7 모드화 — `fast` (기본, Read 안 함) / `review` (1장 Read) / `audit` (전체 Read). 기본값 fast로 PNG 자동 누적 차단.
- SKILL.md Step 8 보강 — MODE_REFINE 시 `last_prompt_path` Read + delta patch. **image-studio-prompt.md (28KB) 재로드 금지** 명시.
- SKILL.md Step 4-bis 신규 — `PUMASI_IMAGE_DELEGATE_PROMPT=1` 시 영문 프롬프트 작성을 Codex에 위임. 실패 시 imagen.sh + Step 4로 자동 fallback.

### Fixed
- 토큰 누적 분석: 88메시지 시나리오 단독 ~1.32M cache_read 절감 (제안 B만), A+B 동시 적용 시 ~50~80% raw 절감 (prefix 비선형 누적 효과 포함).

### Notes
- HANDOFF 정량 표현 정정: "1M 컨텍스트와 곱하기" → "cached prefix가 후속 N메시지마다 `cache_read_input_tokens`에 반복 계상". cache_read 단가는 base input의 ~10%이므로 raw -80% ≠ 달러 -80%.
- 실측 검증: imagen-full.sh 1장 생성 171초, manifest.json/prompt.md/codex.log 모두 정상 저장, stdout 1줄 보고 형식 확인 완료.
- A+B 동시 기본값 적용 **금지** — 운영 규칙 #5. Critic 치명 5건 중 3건이 MODE_REFINE 컨텍스트 손실 시나리오.

## [1.7.3] - 2026-05-04

### Removed
- `references/image-studio-prompt.md`: "Prompt Analysis Blocking Rule" 5줄 삭제 (라인 30-34) — self-critique 차단 wrapper 제거 (fossil v3 처치)

### Preserved
- 보안 가드 1-4번 (시스템 프롬프트 노출 금지, mode 비공개, XML 구조 비공개, 우선순위 명시)
- pumasi-job-worker.js wrapper의 도메인-종속 가드는 음성적 지식(과거 codex crash 흔적 추정)으로 보존

## [1.7.2] - 2026-04-24

### Fixed
- `--ephemeral` 플래그 실제 코드에서 제거 (CHANGELOG v1.2.0 기록과 코드 불일치 수정)

## [1.7.1] - 2026-04-22

### Fixed
- `/pumasi:image` 저장 경로를 **git root 기준으로 동적 계산**하도록 수정
  - 기존: 단순 상대 경로 `images/{날짜}/` → Claude Code 세션 cwd가 홈일 때 `~/images/...`로 엉뚱하게 저장되는 문제
  - 수정: `git rev-parse --show-toplevel || pwd` 로 기준 디렉토리 결정 후 그 하위에 저장
  - 프로젝트 작업 중이면 프로젝트 루트 `images/{날짜}/` 에 저장 보장
  - 하드코딩 절대경로 없음 (어느 프로젝트에서든 동작)

## [1.7.0] - 2026-04-22

### Added
- `/pumasi:image` 서브커맨드 신설 — Codex `/imagen`으로 이미지 생성
  - 기존 `/pumasi`(코드 병렬 외주)와 완전히 독립된 스킬 모듈
  - 자동 트리거 키워드: "이미지/그림/썸네일/로고/일러스트/포스터/아이콘"
  - 코드 키워드("함수/컴포넌트/페이지 만들어줘")엔 트리거되지 않음
- `skills/pumasi-image/SKILL.md` — 8단계 워크플로우
  - Step 0: `image_generation` feature flag 자동 활성화
  - Step 1: 7가지 모드 자동 감지 (MODE_A~G)
  - Step 2: 키워드 자동 매핑 (비율·퀄리티)
  - Step 3: AskUserQuestion (최대 5개 — 기술 2 + 의도 3)
  - Step 4: image-studio 시스템 프롬프트 내면화 + Output Template 작성
  - Step 5: 저장 경로 계산 `images/{YYYY-MM-DD}/{slug}-{seq}.png`
  - Step 6: `scripts/imagen.sh` 호출 + 후처리 금지 가드
  - Step 7: Read로 결과 표시
  - Step 8: MODE_REFINE 멀티턴 루프
- `references/image-studio-prompt.md` — 모드 분류 + 모드별 Output Template
- `references/clarification-matrix.md` — 모드별 의도 파악 질문 매트릭스
  - 모드당 3개 슬롯 (스타일/분위기/색감/구도/용도/텍스트공간/사용맥락/배경 등)
  - 각 카테고리 5개 이상 선택지 + 1~2개 창의적 대안 + "자동 추천" 안전망
- `references/keyword-mapping.md` — 비율·퀄리티 키워드 자동 매핑 + 자연어 힌트 변환표
- `scripts/imagen.sh` — Codex 호출 래퍼
  - feature flag 자동 활성화
  - 후처리 금지 가드 자동 주입
  - SHA1 해시 일치 검증 (원본 ↔ 저장본)

### Notes
- 백엔드는 **Codex `/imagen` 단일**. nanobanana(Gemini API) 의존성 없음.
- Codex CLI의 기술 파라미터 제어 한계로 인해 Size/Quality는 **자연어 힌트**로만 전달됨 (정확한 해상도 보장 X).
- 9:16 세로, 4:1 배너는 Codex 지원 여부 불확실 (실험적).
- 투명 배경은 현재 스코프 밖 (Codex CLI에서 alpha 채널 지원 불가 확인됨).

## [1.6.0] - 2026-03-18

### Changed
- SKILL.md Progressive Disclosure 리팩토링: 705줄 → 281줄 (60% 감소)
  - 레퍼런스 콘텐츠를 `references/` 디렉토리로 분리 (6개 파일)
  - anti-patterns.md, role-separation.md, codex-guide.md, instruction-templates.md, tech-stack.md, examples.md
  - SKILL.md에 참조 포인터 유지, 필요 시 Read로 로드하는 구조
  - 핵심 실행 흐름(트리거, 워크플로우, Phase 0~6)은 SKILL.md에 유지

## [1.3.1] - 2026-03-02

### Fixed
- Command file Execute 섹션: "located at" 정보 제공 → 명시적 Read 지시로 변경
  - SKILL.md를 반드시 Read하도록 번호 리스트 추가
  - AskUserQuestion 도구 호출 필수 규칙 명시

## [1.3.0] - 2026-02-28

### Added
- Phase 5.5: `/simplify` 코드 정리 단계 (게이트 PASS 후, 통합 전)
  - 병렬 에이전트가 코드 품질/컨벤션을 자동 점검
  - Claude PM 토큰을 거의 사용하지 않으면서 Codex 코드 품질 보완
  - `/simplify` 후 게이트 재실행으로 기능 보존 확인
- `/batch`와의 관계 가이드 섹션
  - 품앗이(Greenfield) vs /batch(Brownfield) 포지셔닝 명확화
  - 작업 유형별 도구 선택 가이드

## [1.2.0] - 2026-02-28

### Changed
- SKILL.md 전면 개정: "복붙형 instruction" 안티패턴 근절
  - Claude는 시그니처 + 요구사항만 작성, 함수 body 작성 금지
  - Codex가 실제 구현자로 동작하도록 역할 분리 명확화
- pumasi.config.yaml 예시를 시그니처 패턴으로 전면 교체
  - 이전: 전체 코드 블록 포함된 테스트용 config
  - 이후: auth-token, auth-password, user-model 시그니처 예시
- 게이트 설계 원칙 변경: ls/grep 중심 → tsc/build/test 중심

### Added
- 안티패턴 경고 섹션 (SKILL.md 최상단)
- Claude vs Codex 역할 분리 표 (제공 vs 금지 명확화)
- 게이트 셸 호환성 가이드: `test -f` → `[ -f ]` POSIX 브래킷 문법
- Phase 5에 Step 0 "의존성 확인" 단계 추가 (npm install 후 게이트 실행)
- 작업 규모별 분기 가이드 (1-2개: Claude 직접, 5+: 품앗이 권장)
- instruction 자기 점검 체크리스트 (코드 블록/복붙 패턴 감지)
- 좋은 instruction vs 나쁜 instruction 비교 예시

### Removed
- "import 문과 초기화 코드까지 직접 작성해서 제공" 가이드 삭제
- better-sqlite3 "좋은 instruction" 예시 (전체 코드 제공 패턴) 삭제
- 기본 Codex 명령어의 `--ephemeral` 플래그 제거

## [1.1.0] - 2026-02-27

### Added
- 워커 프롬프트에 코드 스타일 규칙 추가 (정확성 최우선 + 관용적 패턴)
- config `style` 필드로 프로젝트별 커스텀 코드 스타일 주입 지원
- 라운드 기반 실행 (round 1 완료 후 round 2 자동 시작)
- 게이트(gates) 실행 및 자동 검증
- 재위임(redelegate) + 자동수정(autofix) 워크플로우
- `--output-schema` 구조화 JSON 출력 지원
- 빈 프롬프트 감지 및 에러 처리 (DOE E06e)
- `package.json` 추가 (yaml 의존성 관리)

### Changed
- 기본 Codex 명령어에 `--ephemeral` 플래그 추가
- `reference_files` 경로 해석: SKILL_DIR → workingDir 기준으로 변경
- 에러 메시지 구체화 (워커 필수 인자 안내)

### Fixed
- `startedAt` 타이밍 데이터 누락 수정 (에러/종료 핸들러)

## [1.0.0] - 2026-02-26

### Added
- 최초 릴리스 (CCPS v2.0 준수)
- Claude PM + Codex 병렬 워커 아키텍처
- N개 Codex 인스턴스 병렬 실행
- 태스크별 instruction 자동 구성
- 워커 프로세스 관리 (start/status/wait/results/stop/clean)
- `pumasi.config.yaml` 기반 태스크 설정
- 컨텍스트 파일 참조 (`reference_files`)
