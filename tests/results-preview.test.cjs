const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const script = path.join(__dirname, '../skills/pumasi/scripts/pumasi-job.js');

function fixture(t, output) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'pumasi-preview-'));
  t.after(() => fs.rmSync(root, { recursive: true, force: true }));
  const member = path.join(root, 'members/worker');
  fs.mkdirSync(member, { recursive: true });
  fs.writeFileSync(path.join(root, 'job.json'), JSON.stringify({ id: 'fixture' }));
  fs.writeFileSync(path.join(member, 'status.json'), JSON.stringify({ member: 'worker', state: 'done', exitCode: 0 }));
  fs.writeFileSync(path.join(member, 'output.txt'), output);
  return { root, env: { ...process.env, HOME: root, PUMASI_JOBS_DIR: path.join(root, 'empty-jobs') } };
}

test('text results show a preview and output_id when output exceeds the limit', (t) => {
  const output = 'raw worker output line\n'.repeat(5000); // 115,000 chars
  const { root, env } = fixture(t, output);
  const run = spawnSync(process.execPath, [script, 'results', root], { env, encoding: 'utf8', timeout: 30000 });
  assert.equal(run.status, 0, run.stderr);
  assert.ok(run.stdout.length < 10000, `preview too long: ${run.stdout.length}`);
  assert.match(run.stdout, /output_id: worker/);
  const full = spawnSync(process.execPath, [script, 'output', root, 'worker'], { env, encoding: 'utf8', timeout: 30000 });
  assert.equal(full.status, 0, full.stderr);
  assert.equal(full.stdout, output);
  t.diagnostic(`chars: full=${output.length}, text-results=${run.stdout.length}`);
});

test('small outputs and --json stay unchanged', (t) => {
  const output = 'short output\n';
  const { root, env } = fixture(t, output);
  const run = spawnSync(process.execPath, [script, 'results', root], { env, encoding: 'utf8', timeout: 30000 });
  assert.equal(run.status, 0, run.stderr);
  assert.ok(run.stdout.includes(output));
  assert.ok(!run.stdout.includes('output_id'));
  const big = fixture(t, 'x'.repeat(60000));
  const json = spawnSync(process.execPath, [script, 'results', '--json', big.root], { env: big.env, encoding: 'utf8', timeout: 30000 });
  assert.equal(JSON.parse(json.stdout).members[0].output.length, 60000);
});

test('output command rejects path-like ids', (t) => {
  const { root, env } = fixture(t, 'x');
  const run = spawnSync(process.execPath, [script, 'output', root, '../../etc'], { env, encoding: 'utf8', timeout: 30000 });
  assert.notEqual(run.status, 0);
});
