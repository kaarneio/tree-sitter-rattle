#!/usr/bin/env bash
# Parse every file named in a paths file with one grammar directory and keep the CLI's JSON summary.
# Usage: scripts/parse-corpus.sh <grammar-dir> <paths-file> <output-file>
# The output is the raw `tree-sitter parse -q --json-summary` text; read it with scripts/summarise.mjs.
set -u
grammar="$1"; paths="$2"; out="$3"
start=$(date +%s%N)
tree-sitter parse -p "$grammar" -q --json-summary --paths "$paths" > "$out" 2> "$out.err"
end=$(date +%s%N)
echo "wall_ms=$(( (end - start) / 1000000 ))" | tee "$out.time"
