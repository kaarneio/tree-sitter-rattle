# Provenance of the generated parser

| Item | Value |
|---|---|
| Grammar version | 0.1.0 (`tree-sitter.json`) |
| Base grammar | tree-sitter-rust **v0.24.2**, commit `77a3747266f4d621d0757825e6b11edcbf991ca5` (https://github.com/tree-sitter/tree-sitter-rust), its `grammar.js` copied unmodified to `vendor/tree-sitter-rust/grammar.js` |
| Generator | tree-sitter CLI **0.27.3** (`a1e07467b9bcfffe154936c496450ef0f7c0e80a`), which evaluated `grammar.js` with Node.js v24.14.1 |
| Generate line | `tree-sitter generate`, run in the repository root, no flag (the CLI's default ABI, 15) |
| ABI | `LANGUAGE_VERSION 15` in `src/parser.c` |
| Parser size | `src/parser.c` 9,680,647 bytes; 5,758 states, 388 symbols, 26 external tokens |
| Reproducible | two runs of the generate line give a byte-identical `src/parser.c` |

## SHA-256

| File | SHA-256 |
|---|---|
| `grammar.js` | `b64a60b1f02e9689a7d0aeba0a034846663dd6428813b42ada1a014cc30a4f4d` |
| `src/scanner.c` | `1973a4cf09be23ff4c8feb76335e26da16b383fac93643959c2f69d45c1c3836` |
| `src/parser.c` | `1816dbd872c3f149ba63e0dce8033ab4b1666ec9310b7070bae8b2b43b7d9566` |
| `vendor/tree-sitter-rust/grammar.js` (upstream v0.24.2, unmodified) | `e2b851418e14e3bacec9ef5993e0f8f05196a76641a5e1d488ab86d6973b3dc4` |
| `src/grammar.json` | `277d9273f9ff11250d70867d612aaf311c5fb84fa717e4b4150d16ceafa11c86` |
| `src/node-types.json` | `f4a40c4999c3e677e9ad68a9a70693cc64f7fdda3196fc7cef05ae077b518548` |
| `src/tree_sitter/alloc.h` | `b29c1c9fb7cc82f58c84b376df1297d6e2737a1d655fd356db0859e3c29c2fea` |
| `src/tree_sitter/array.h` | `e6484bb392134f733f803f2a14fef591b40010308ba39e23d64c71e5b70dff82` |
| `src/tree_sitter/parser.h` | `180b893c8734778fd32f372dfbc27bd6ad1cd2221f26150b31256ff6716320d2` |

`src/scanner.c` is written by hand (tree-sitter-rust's scanner, renamed, plus the Rattle parts);
every other file in `src/` is written by the generate line.

## Language rules

Learned from Rattle's syntax specification at commit
`3237c1496bb7566637d2bacf51c67d8c984d4e56` of https://github.com/anthropics/rattle; the files are
listed in `NOTICE.md`.
