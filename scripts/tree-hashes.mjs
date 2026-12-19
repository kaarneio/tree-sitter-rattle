// Read `tree-sitter parse` S-expression output on stdin (trees in --paths order), hash each tree
// (node kinds, fields, ranges), and tie each tree to its path by the tree's end point, which must
// equal the file's own end (rows = newlines, column = bytes after the last one). A path with no
// tree (the CLI printed none) is reported as missing.
// Usage: tree-sitter parse -p <grammar-dir> --paths <paths-file> | node scripts/tree-hashes.mjs <paths-file> <out.tsv>
import fs from 'node:fs';
import crypto from 'node:crypto';
import readline from 'node:readline';
const paths = fs.readFileSync(process.argv[2], 'utf8').split('\n').filter(Boolean);
const ends = paths.map(p => { const b = fs.readFileSync(p); let rows = 0, last = -1;
  for (let i = 0; i < b.length; i++) if (b[i] === 10) { rows++; last = i; }
  return `[${rows}, ${b.length - last - 1}]`; });
const res = new Map();
let h = null, errs = 0, end = null, pi = 0;
function flush() {
  if (!h) return;
  while (pi < paths.length && ends[pi] !== end) pi++;
  if (pi < paths.length) res.set(paths[pi++], h.digest('hex') + '\t' + errs);
}
const rl = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });
rl.on('line', line => {
  const m = line.match(/^\(source_file \[0, 0\] - (\[\d+, \d+\])/);
  if (m) { flush(); h = crypto.createHash('sha1'); errs = 0; end = m[1]; }
  // Skip the CLI's own per-file line (path, parse time, first error): it is not part of the tree.
  if (!h || line.includes('\tParse: ')) return;
  if (line.includes('(ERROR') || line.includes('(MISSING')) errs++;
  h.update(line + '\n');
});
rl.on('close', () => {
  flush();
  const lines = paths.map(p => (res.get(p) || 'MISSING_TREE\t-1') + '\t' + p);
  fs.writeFileSync(process.argv[3], lines.join('\n') + '\n');
  console.log('paths', paths.length, 'trees matched', res.size);
});
