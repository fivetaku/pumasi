'use strict';
// 윈도우에서 npm으로 깐 명령을 띄우는 도우미. 맥·리눅스에서는 윈도우인 척하고 .cmd 모양만 확인한다.
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { resolveCommand } = require('../skills/pumasi/scripts/win-command.js');

function onWindows(fn) {
  const real = Object.getOwnPropertyDescriptor(process, 'platform');
  Object.defineProperty(process, 'platform', { ...real, value: 'win32' });
  try { return fn(); } finally { Object.defineProperty(process, 'platform', real); }
}

function put(file, text = '') {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, text);
  return file;
}

const NPM_SHIM = (target) => `@ECHO off\r\nGOTO start\r\n:find_dp0\r\nSET dp0=%~dp0\r\nEXIT /b\r\n:start\r\nSETLOCAL\r\nCALL :find_dp0\r\n\r\n`
  + `IF EXIST "%dp0%\\node.exe" (\r\n  SET "_prog=%dp0%\\node.exe"\r\n) ELSE (\r\n  SET "_prog=node"\r\n  SET PATHEXT=%PATHEXT:;.JS;=;%\r\n)\r\n\r\n`
  + `endLocal & goto #_undefined_# 2>NUL || title %COMSPEC% & "%_prog%"  "%dp0%\\${target}" %*\r\n`;

test('맥·리눅스에서는 받은 그대로', { skip: process.platform === 'win32' }, () => {
  assert.deepEqual(resolveCommand('codex', ['exec', 'x']), ['codex', ['exec', 'x']]);
});

test('윈도우에서는 .cmd가 가리키는 진짜 대상을 띄운다', (t) => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'win-command-'));
  t.after(() => fs.rmSync(root, { recursive: true, force: true }));
  const bin = path.join(root, 'npm');
  const js = put(path.join(bin, 'node_modules', '@openai', 'codex', 'bin', 'codex.js'));
  put(path.join(bin, 'codex.cmd'), NPM_SHIM('node_modules\\@openai\\codex\\bin\\codex.js'));
  const exe = put(path.join(bin, 'node_modules', 'claude', 'claude.exe'));
  put(path.join(bin, 'claude.cmd'), NPM_SHIM('node_modules\\claude\\claude.exe').replace('"%_prog%"  ', ''));
  put(path.join(bin, 'agy.cmd'), '@IF EXIST "%~dp0\\node.exe" (\r\n  "%~dp0\\node.exe"  "%~dp0\\global\\5\\agy.js" %*\r\n) ELSE (\r\n  node  "%~dp0\\global\\5\\agy.js" %*\r\n)\r\n');
  const agy = put(path.join(bin, 'global', '5', 'agy.js'));
  const cli = put(path.join(bin, 'node_modules', 'npm', 'bin', 'npm-cli.js'));
  put(path.join(bin, 'npm.cmd'), 'SET "NPM_CLI_JS=%~dp0\\node_modules\\npm\\bin\\npm-cli.js"\r\n"%NODE_EXE%" "%NPM_CLI_JS%" %*\r\n');
  const native = put(path.join(root, 'native', 'codex.exe'));
  const env = { Path: `;.;${bin}` };
  const many = '첫 줄\n둘째 줄 "따옴표" & %PATH%';
  onWindows(() => {
    assert.deepEqual(resolveCommand('codex', ['exec', many], env), [process.execPath, [js, 'exec', many]]);
    assert.deepEqual(resolveCommand('codex.cmd', [], env), [process.execPath, [js]]);
    assert.deepEqual(resolveCommand('claude', ['-p'], env), [exe, ['-p']]);
    assert.deepEqual(resolveCommand('agy', [], env), [process.execPath, [agy]]);
    assert.deepEqual(resolveCommand('npm', ['test'], env), [process.execPath, [cli, 'test']]);
    // 먼저 적힌 폴더가 이긴다
    assert.deepEqual(resolveCommand('codex', [], { PATH: `${path.join(root, 'native')};${bin}` }), [native, []]);
    // 없는 명령, 경로로 준 명령은 그대로
    assert.deepEqual(resolveCommand('nope', ['a'], env), ['nope', ['a']]);
    assert.deepEqual(resolveCommand('C:/x/codex.cmd', [], env), ['C:/x/codex.cmd', []]);
  });
});

test('지금 폴더에 든 같은 이름은 고르지 않는다', (t) => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'win-command-'));
  const here = process.cwd();
  t.after(() => { process.chdir(here); fs.rmSync(root, { recursive: true, force: true }); });
  put(path.join(root, 'codex.exe'));
  process.chdir(root);
  onWindows(() => assert.deepEqual(resolveCommand('codex', [], { PATH: '.;' }), ['codex', []]));
});
