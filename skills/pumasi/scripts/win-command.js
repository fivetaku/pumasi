'use strict';
/**
 * win-command.js — 윈도우에서 바깥 명령(codex, npm …)을 띄우고 끄는 방법
 *
 * npm으로 깐 명령은 윈도우에서 codex.exe가 아니라 codex.cmd다. spawn('codex')은 .cmd를 찾지 않아 ENOENT로 끝나고,
 * 셸을 거쳐 .cmd를 띄우면 여러 줄 지시가 첫 줄에서 잘린다. 그래서 .cmd 안에 적힌 진짜 대상(노드 스크립트나 exe)을
 * 읽어 직접 띄운다. 맥·리눅스에서는 받은 그대로 돌려준다.
 */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

function isFile(p) {
  try { return fs.statSync(p).isFile(); } catch { return false; }
}

function shimTarget(shim) {
  const dir = path.dirname(shim);
  // npm·npx 자신의 .cmd는 대상을 변수로 적어 둬서 이름으로 찾는다
  const own = path.join(dir, 'node_modules', 'npm', 'bin', `${path.basename(shim, '.cmd')}-cli.js`);
  if (isFile(own)) return own;
  const m = /"%(?:~dp0|dp0%)\\?([^"%]+)"\s+%\*/i.exec(fs.readFileSync(shim, 'utf8'));
  const target = m && path.join(dir, m[1].split('\\').join(path.sep));
  return target && isFile(target) ? target : null;
}

/** 이 컴퓨터에서 바로 띄울 수 있는 [파일, 인자]. 못 찾으면 받은 그대로라 부르는 쪽이 ENOENT로 안다. */
function resolveCommand(program, args, env = process.env) {
  if (process.platform !== 'win32' || /[\\/]/.test(program)) return [program, args];
  const name = program.replace(/\.cmd$/i, '');
  const key = Object.keys(env).find((k) => k.toUpperCase() === 'PATH');
  for (const raw of String(env[key] || '').split(';')) {
    const dir = raw.replace(/"/g, '');
    if (!path.isAbsolute(dir)) continue; // 지금 폴더에 든 같은 이름의 파일은 부르지 않는다
    const exe = ['.exe', '.com'].map((ext) => path.join(dir, name + ext)).find(isFile);
    if (exe) return [exe, args];
    const shim = path.join(dir, `${name}.cmd`);
    const target = isFile(shim) && shimTarget(shim);
    if (target) return /\.(exe|com)$/i.test(target) ? [target, args] : [process.execPath, [target, ...args]];
  }
  return [program, args];
}

/** 윈도우에서 프로세스를 자식까지 끈다. 노드로 띄운 CLI는 진짜 프로그램을 자식으로 둔다. */
function killTree(pid) {
  const taskkill = path.join(process.env.SystemRoot || 'C:\\Windows', 'System32', 'taskkill.exe');
  try { execFileSync(taskkill, ['/F', '/T', '/PID', String(pid)], { stdio: 'ignore' }); } catch { /* 이미 끝났다 */ }
}

module.exports = { resolveCommand, killTree };
