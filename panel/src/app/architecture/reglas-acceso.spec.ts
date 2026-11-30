// Spec 023, CA-10 y CA-15: las reglas se comprueban sobre los archivos reales del acceso, no solo sobre ejemplos.
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';
import { ESLint } from 'eslint';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const eslint = new ESLint({ cwd: root });

function sources(folder: string): string[] {
  return readdirSync(path.join(root, folder), { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && /\.(ts|html)$/.test(entry.name))
    .filter((entry) => !entry.name.endsWith('.spec.ts'))
    .map((entry) => path.join(entry.parentPath, entry.name));
}

test('CA_023_10 la pantalla de acceso no importa HttpClient y el lint lo impediría', async () => {
  const [result] = await eslint.lintText(
    "import { HttpClient } from '@angular/common/http';\nexport const client = HttpClient;\n",
    { filePath: path.join(root, 'src/app/features/acceso/pages/acceso-page.ts') },
  );

  assert.ok(result.messages.some((message) => message.ruleId === 'no-restricted-imports'));
  for (const file of sources('src/app/features')) {
    const isService = file.endsWith('.service.ts');
    assert.ok(isService || !readFileSync(file, 'utf8').includes('@angular/common/http'), file);
  }
});

// El nombre se compone para que este texto no coincida con la regla de Semgrep que lo prohíbe.
test('CA_023_15 sin innerHTML ni saltos del saneado, y ningún texto sale del cuerpo de la respuesta', () => {
  const forbidden = new RegExp(`innerHTML|bypassSecurity${'Trust'}`);
  for (const file of [...sources('src/app/features'), ...sources('src/app/core')]) {
    const content = readFileSync(file, 'utf8');
    assert.ok(!forbidden.test(content), file);
    assert.ok(!/\.(detail|title)\b.*error|error\.error\.(detail|title|message)/.test(content), file);
  }
});
