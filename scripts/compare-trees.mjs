// Compare two outputs of scripts/tree-hashes.mjs made from the same paths file (same order):
// identical trees, different trees, and files that went from clean to error or back.
// Usage: node scripts/compare-trees.mjs <before.tsv> <after.tsv> [<list-of-differing-paths-out>]
import fs from 'node:fs';
const read = f => fs.readFileSync(f, 'utf8').split('\n').filter(Boolean).map(l => l.split('\t'));
const a = read(process.argv[2]), b = read(process.argv[3]);
if (a.length !== b.length) throw new Error('the two files list a different number of paths');
let same = 0, differ = 0, cleanBefore = 0, cleanAfter = 0;
const toError = [], toClean = [], differing = [];
for (let i = 0; i < a.length; i++) {
  const [ha, ea, pa] = a[i], [hb, eb, pb] = b[i];
  if (pa !== pb) throw new Error('paths out of order at line ' + (i + 1));
  if (ha === hb) same++; else { differ++; differing.push(pa); }
  if (ea === '0') cleanBefore++;
  if (eb === '0') cleanAfter++;
  if (ea === '0' && eb !== '0') toError.push(pa);
  if (ea !== '0' && eb === '0') toClean.push(pa);
}
console.log(JSON.stringify({ files: a.length, identical: same, differ, cleanBefore, cleanAfter,
  cleanToError: toError.length, errorToClean: toClean.length }));
for (const p of toError) console.log('clean_to_error\t' + p);
for (const p of toClean) console.log('error_to_clean\t' + p);
if (process.argv[4]) fs.writeFileSync(process.argv[4], differing.join('\n') + (differing.length ? '\n' : ''));
