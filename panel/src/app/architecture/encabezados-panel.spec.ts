// Spec 023, CA-11 y R-14: encabezados de seguridad del despliegue. En el entorno desplegado los comprueba una persona.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const caddyfile = readFileSync(path.join(root, 'Caddyfile'), 'utf8');

function header(name: string): string {
  const match = caddyfile.match(new RegExp(`^\\s*${name} "([^"]*)"`, 'm'));
  assert.ok(match, `falta el encabezado ${name}`);
  return match[1];
}

function directive(policy: string, name: string): string {
  return policy.split(';').map((part) => part.trim()).find((part) => part.startsWith(`${name} `)) ?? '';
}

test('CA_023_11 noindex, sin marcos, sin referente y HTTPS obligatorio', () => {
  assert.match(header('X-Robots-Tag'), /noindex/);
  assert.equal(header('X-Frame-Options'), 'DENY');
  assert.equal(header('Referrer-Policy'), 'no-referrer');
  assert.match(header('Strict-Transport-Security'), /max-age=\d{7,}/);
});

test('CA_023_11 la CSP no permite scripts en línea ni orígenes abiertos', () => {
  const policy = header('Content-Security-Policy');
  const scripts = directive(policy, 'script-src');
  assert.ok(scripts, 'falta script-src');
  assert.ok(!scripts.includes("'unsafe-inline'") && !scripts.includes("'unsafe-eval'"), scripts);
  assert.ok(!/\s\*(\s|;|$)|\shttps:(\s|$)/.test(policy), 'la CSP no admite comodines');
  assert.equal(directive(policy, 'frame-ancestors'), "frame-ancestors 'none'");
  assert.equal(directive(policy, 'default-src'), "default-src 'self'");
});

test('CA_023_11 la CSP permite la API configurada y la configuración no se cachea', () => {
  assert.ok(directive(header('Content-Security-Policy'), 'connect-src').includes('{$KNOCK_API_URL}'));
  assert.match(caddyfile, /handle \/config\.json \{[^}]*Cache-Control "no-store"/s);
});
