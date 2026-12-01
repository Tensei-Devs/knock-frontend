// Spec 006, CA-02: el cliente TypeScript no se edita a mano y corresponde al contrato vendorizado.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const api = path.join(root, 'src/app/api');
const manifest = JSON.parse(readFileSync(path.join(api, '.knock-manifest.json'), 'utf8'));

function sha256(file: string): string {
  const content = readFileSync(file, 'utf8').replaceAll('\r\n', '\n');
  return createHash('sha256').update(content).digest('hex');
}

test('CA_006_01 el cliente se generó con el contrato que está en contracts/', () => {
  assert.equal(manifest.contratoSha256, sha256(path.join(root, '../contracts/openapi.v1.json')));
});

test('CA_006_02 ningún archivo del cliente se editó, se agregó ni se quitó a mano', () => {
  const files = readdirSync(api, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && entry.name !== '.knock-manifest.json')
    .map((entry) => path.relative(api, path.join(entry.parentPath, entry.name)))
    .map((file) => file.replaceAll('\\', '/'))
    .sort();

  assert.deepEqual(files, Object.keys(manifest.archivos).sort());
  for (const file of files) {
    assert.equal(sha256(path.join(api, file)), manifest.archivos[file], file);
  }
});
