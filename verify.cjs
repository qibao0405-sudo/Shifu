// Offline checks only. Does not execute the site, sign anything or contact a chain.
const {readFileSync} = require('node:fs');
const {createHash} = require('node:crypto');
const {join} = require('node:path');
const assert = require('node:assert/strict');
const {Script} = require('node:vm');
const read = name => readFileSync(join(__dirname, name), 'utf8').replace(/\r\n/g, '\n');
const html = read('index.html');
const worker = read('_worker.js');
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
assert.equal(scripts.length, 3);
for (const js of scripts) new Script(js);
const hashes = scripts.map(js => 'sha256-' + createHash('sha256').update(js).digest('base64'));
assert.deepEqual(hashes, [...html.split('</head>')[0].matchAll(/'(sha256-[^']+)'/g)].map(m => m[1]), 'CSP hash mismatch');
const ids = [...html.split('<script>')[0].matchAll(/\bid="([\w-]+)"/g)].map(m => m[1]);
assert.equal(ids.length, new Set(ids).size, 'Repeated HTML id');
for (const js of scripts.slice(1)) {
  for (const [,id] of js.matchAll(/\$\('([\w-]+)'\)/g)) assert(ids.includes(id), 'Missing id: '+id);
}
const art = Buffer.from(read('kitty.svg')).toString('base64');
assert(art && html.includes('data:image/svg+xml;base64,' + art), 'Kitty artwork mismatch');
console.log('OK: Kitty artwork, browser script syntax, CSP hashes and DOM references');
const solc = require('solc');
assert.match(solc.version(), /^0\.8\.26\+commit\.8a97fa7a/);
function compile(name) {
  const input = JSON.parse(read(name + '.standard.json'));
  const file = name + '.sol';
  assert.equal(input.sources[file].content, read(file));
  assert.equal(input.settings.evmVersion, 'paris');
  assert.deepEqual(input.settings.optimizer, {enabled:true, runs:200});
  const result = JSON.parse(solc.compile(JSON.stringify(input)));
  for (const e of result.errors || []) if (e.severity === 'error') throw Error(e.formattedMessage);
  const {abi, evm} = result.contracts[file][name];
  const bytecode = '0x' + evm.bytecode.object;
  const runtime = '0x' + evm.deployedBytecode.object;
  assert(bytecode.length > 2 && runtime.length > 2);
  return {abi, bytecode, runtime};
}
const args = scripts[1].match(/\}\)\((\{"abi":.*\}),true,"(0x[a-f0-9]+)","(0x[a-f0-9]+)"\);\s*$/);
assert(args, 'Expected V5 artifact and V3/V4 compatibility runtimes');
const v5 = compile('ShifuV5');
assert.deepEqual(JSON.parse(args[1]), v5, 'Embedded V5 artifact mismatch');
assert.equal(args[3], compile('ShifuV4').runtime, 'Embedded V4 runtime mismatch');
for (const runtime of [args[2], args[3], v5.runtime]) {
  assert(worker.includes(JSON.stringify(runtime)), 'Worker and browser runtime mismatch');
}
for (const route of ['/api/gas', '/api/gas/v4', '/api/gas/v5']) {
  assert(worker.includes(`'${route}'`), 'Missing Worker route: ' + route);
}
console.log('OK: V5 ABI and bytecode, V4 runtime, and V3/V4/V5 Worker compatibility. V3 is compared only, not compiled.');
