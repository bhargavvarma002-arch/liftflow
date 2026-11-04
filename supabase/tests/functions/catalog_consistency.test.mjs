import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';

function uuid5(name) {
  const namespace = Buffer.from('6ba7b8119dad11d180b400c04fd430c8', 'hex');
  const bytes = createHash('sha1').update(namespace).update(name).digest().subarray(0,16);
  bytes[6] = (bytes[6] & 0x0f) | 0x50;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  const hex=bytes.toString('hex');
  return `${hex.slice(0,8)}-${hex.slice(8,12)}-${hex.slice(12,16)}-${hex.slice(16,20)}-${hex.slice(20)}`;
}
test('server AI allowlist matches the Flutter catalog IDs and names', () => {
  const source=readFileSync(new URL('../../../lib/features/exercises/data/curated_exercises.dart',import.meta.url),'utf8');
  const server=JSON.parse(readFileSync(new URL('../../functions/_shared/exercise_catalog.json',import.meta.url),'utf8'));
  const pairs=[...source.matchAll(/_exercise\(\s*'([^']+)'\s*,\s*'([^']+)'/g)];
  assert.ok(pairs.length>=40);
  assert.equal(Object.keys(server).length,pairs.length);
  for (const [,slug,name] of pairs) assert.equal(server[uuid5(`liftflow:exercise:${slug}`)],name);
});
