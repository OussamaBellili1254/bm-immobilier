import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { getWatermarkPlacement, WATERMARK_LOGO_URL } from '../src/lib/watermark.ts';

assert.ok(existsSync(`public${WATERMARK_LOGO_URL}`), 'official transparent BM-IMMOBILIER PNG should be present');
for (const [name, width, height] of [['landscape',1600,900],['portrait',900,1600],['square',1000,1000]]) {
  const placed = getWatermarkPlacement(width,height,1254,1254);
  assert.ok(Math.abs(placed.x + placed.width/2 - width/2) < 1e-8, `${name}: horizontal center`);
  assert.ok(Math.abs(placed.y + placed.height/2 - height/2) < 1e-8, `${name}: vertical center`);
  assert.ok(placed.width <= Math.min(width,height)*0.34 + 1e-8, `${name}: fits within the short edge`);
  assert.equal(placed.width, placed.height, `${name}: logo proportions remain square`);
  console.log(`PASS ${name}: centered ${placed.width.toFixed(0)}px watermark`);
}
