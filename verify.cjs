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
console.log('OK: browser script syntax, CSP hashes and DOM references');
const input = JSON.parse(read('ShifuV4.standard.json'));
assert.equal(input.sources['ShifuV4.sol'].content, read('ShifuV4.sol'));
assert.equal(input.settings.evmVersion, 'paris');
assert.deepEqual(input.settings.optimizer, {enabled:true, runs:200});
const solc = require('solc');
assert.match(solc.version(), /^0\.8\.26\+commit\.8a97fa7a/);
const result = JSON.parse(solc.compile(JSON.stringify(input)));
for (const e of result.errors || []) if (e.severity === 'error') throw Error(e.formattedMessage);
const {abi, evm} = result.contracts['ShifuV4.sol'].ShifuV4;
const bytecode = '0x' + evm.bytecode.object;
const runtime = '0x' + evm.deployedBytecode.object;
assert(bytecode.length>2 && runtime.length>2);
const artifact = JSON.parse(scripts[1].match(/\}\)\((\{"abi":.*\}),true,"0x[a-f0-9]+"\);\s*$/)[1]);
assert.deepEqual(artifact, {abi, bytecode, runtime}, 'Embedded V4 artifact mismatch');
assert(worker.includes('"'+runtime+'"'), 'Worker does not contain this V4 runtime');
console.log('OK: Solidity source, ABI, creation bytecode and runtime match the web app; Worker contains the V4 runtime.');
