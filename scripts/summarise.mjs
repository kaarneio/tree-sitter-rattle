// Summarise the output of scripts/parse-corpus.sh: files, clean files (no ERROR and no MISSING node),
// the CLI's cumulative parse time, and the list of files that are not clean (written next to the input).
// Usage: node scripts/summarise.mjs <parse-output-file>
import fs from 'node:fs';
const txt = fs.readFileSync(process.argv[2], 'utf8');
const j = JSON.parse(txt.slice(txt.indexOf('{')));
const s = j.cumulative_stats;
const failing = j.parse_summaries.filter(p => !p.successful).map(p => p.file);
const ms = s.total_duration.secs * 1000 + s.total_duration.nanos / 1e6;
console.log(JSON.stringify({ total: s.total_parses, clean: s.successful_parses,
  cleanPct: +(100 * s.successful_parses / s.total_parses).toFixed(2), bytes: s.total_bytes,
  parseMs: +ms.toFixed(0), failing: failing.length }));
fs.writeFileSync(process.argv[2] + '.failing', failing.join('\n') + (failing.length ? '\n' : ''));
