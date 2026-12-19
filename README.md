# tree-sitter-rattle (experimental)

A [tree-sitter](https://tree-sitter.github.io/) grammar for
[Rattle](https://github.com/anthropics/rattle), a Rust-like language whose functions carry
contracts (`requires`, `ensures`, …) and ghost code written in its proof language, AnTT.

**This grammar is experimental.** It is version 0.1.0, it follows a language that is young, and it
may change in ways that break queries written against it. This independent grammar is not
affiliated with or endorsed by Anthropic or the Rattle project.

## What it parses

The grammar is tree-sitter-rust v0.24.2 with the Rattle forms added on top. Everything Rust has
parses as in tree-sitter-rust, and in addition:

| Rattle form | Example | Node |
|---|---|---|
| contract clauses between a signature and its body, any number, named or not, `*` | `requires { n ≤ 9 }`, `ensures sorted { … }`, `requires* { … }` | `contract_clause` (fields `kind`, `name`, `all`, `body`) under field `contract` of the function |
| other clause words | `always`, `canceled`, `panics_only_if`, `spec`, `total_if`, `ghost name: { … }`, `for "target" { … }` | `contract_clause` |
| clauses on function signatures, closures and async blocks | `fn f() ensures { … };`, `\|\| ensures { … } { … }` | `contract` field |
| ghost blocks, at item level and in mod, impl, trait and function bodies | `ghost { use Specs.Area };` | `ghost_block` |
| ghost members | `ghost Item = { … };`, `ghost origin: { T } = { … };` | `ghost_member` (`name`, `type`, `value`) |
| ghost struct fields | `ghost sized: { … },` | `ghost_field` (`name`, `type`) |
| levels | `<level l>`, `logic l`, `where p >= q + 1` | `level_parameter`, `logic_clause`, `level_bound` |
| level arguments | `F: Fn<m>(u8) -> u8`, `fn<m>(u8)` | field `levels` of `function_type` |
| `prove!` | `prove! { … }` | `prove_expression` |
| pins | `&pin mut self`, `pin self`, `let pin mut x`, `ref pin const x`, `(pin x: T)`, `pin` fields | `pin_access`, `pin`, `pin_pattern` |
| modifiers | `final fn`, `safe fn`, `asm fn`, `pub impl …`, `pub unsafe extern "C" { }` | |
| named impls | `impl Order for Pair as ByLeft { }` | field `name` of `impl_item` |
| `derive()` rules in `macro_rules!` | `derive() ($item:item) => { … };` | field `kind` of `macro_rule` |
| `do { } finally { }` | | `do_finally_expression` |
| smaller forms | `struct S<T> where …;`, `pub type X;`, `S { 0: a, 1: b }` patterns, `f::<-3>()`, `fn(u8) -> u8: Bound` and `(): Bound` as where predicates, `impl A + for<'a> B<'a>`, `..=x` | |

**The AnTT text is not parsed.** Everything between the braces of a contract, a ghost form or
`prove!` is one opaque token, `antt_text`, braces included. The external scanner finds where it
ends the way Rattle's own lexer does: braces do not count inside AnTT comments (`-- …`,
`{- … -}`), strings (which end at the end of a line), escaped names (`« … »`) and byte literals
(`b'}'`).

Words that Rattle reserves (`requires`, `ensures`, `ghost`) are keywords here. Every other new word
(`pin`, `safe`, `asm`, `logic`, `level`, the other clause words, `derive`, `do`, `finally`) is a
keyword only where the form allows it and the text after it fits; elsewhere it stays a plain name,
so `let pin = 1;`, `for pin in pins`, `|spec| spec + 1` and `let finally = 1;` parse as plain code.

## Not parsed yet

Measured on all of Rattle's own `.rt` files (see the numbers below), these are the forms that still
give an error, and the parts that are not parsed by design:

| What | Where it shows | Why |
|---|---|---|
| The AnTT proof text inside clauses, ghost forms and `prove!` | everywhere | by design: kept as one opaque `antt_text` token |
| Unsupported lifetime attribute and deliberate syntax errors | One Rust test and four Rattle files | The inherited grammar misses the attribute; invalid inputs are expected to report errors. |

Forms that Rattle's own files do not use may also be missing.

## Known limits

- **Use it for `.rt` files only. Keep `.rs` files on tree-sitter-rust.** Rattle allows a `.rs`
  file to use `ghost`, `requires` and `ensures` as names; this grammar reserves them. Of the 2,037
  `.rs` files in the Rattle repository, 2 parse with an error here and not with tree-sitter-rust
  (both use `ghost` as a name).
- **Error recovery.** While tree-sitter recovers from a syntax error, the external scanner is not
  asked for AnTT text, so an error just before a contract turns that contract into part of an
  `ERROR` node. The function's body and the items after it keep their place; see
  `test/corpus/rattle-errors.txt`.
- **Proof text that does not close.** A clause or ghost text that never closes (an unclosed `{-`
  comment), or whose braces stop counting because of an unmatched `"`, is cut back to the end of its
  first line and returned as `antt_text_unclosed`, a token no rule accepts. The parser reports an
  error there, and the code after it parses normally. A text is taken to run on when a later line
  starts with `{` while only its opening brace is still open. This never happens inside a valid
  clause in Rattle's repository: all 7,639 clean files stay clean with this rule.
- **Rattle may change.** The rules follow Rattle's syntax specification at commit
  `3237c1496bb7566637d2bacf51c67d8c984d4e56`. There is no upstream grammar to follow.
- **Size.** `src/parser.c` is 9.7 MB (tree-sitter-rust's is 6.5 MB).

## Numbers

Measured on the Rattle repository at commit `3237c1496bb7566637d2bacf51c67d8c984d4e56`, on the
repository's own bytes (LF line endings; the CRLF copy of a Windows checkout gives the same
counts). "Clean" means a tree with no `ERROR` and no `MISSING` node.

| Files | tree-sitter-rust v0.24.2 | this grammar |
|---|---:|---:|
| 7,643 `.rt` files (42.6 MB) | 3,618 clean (47.34%) | **7,639 clean (99.95%)** |
| 2,037 `.rs` files (54.2 MB) | 2,022 clean | 2,027 clean (2 files worse, 7 better) |

The 4 `.rt` files that are not clean are deliberate error tests of the Rattle repository (see
"Not parsed yet"). On the `.rs` files, about
1,990 trees are identical to tree-sitter-rust's; most of the others differ because `..=x` is now
read as a range (tree-sitter-rust reads it as `..` followed by `= x`), the rest are Rattle-dialect
`.rs` files that now parse.

## Use

The files a consumer compiles are `src/parser.c`, `src/scanner.c` and `src/tree_sitter/*.h`, all
checked in, plain C11. The language function is `tree_sitter_rattle()`. The parser is ABI 15: it
loads with a tree-sitter runtime of version 0.25 or later (checked with 0.26.11).

`queries/highlights.scm` (tree-sitter-rust's, with the Rattle forms added), `queries/tags.scm` and
`queries/injections.scm` are for editors and code-navigation tools. The tags query tags functions,
methods, structs, enums, unions, traits, impls (named impls as `definition.implementation`), modules,
constants, statics, type aliases and macros, as tree-sitter-rust's does, and in addition every
contract clause as `definition.contract.<word>` (`definition.contract.requires`,
`definition.contract.ensures`, …), named by the clause's name or else by its word, every ghost
member as `definition.ghost_member` and every ghost field as `definition.ghost_field`.

## Regenerate and test

The grammar is an overlay: `grammar.js` loads tree-sitter-rust's `grammar.js` from
`vendor/tree-sitter-rust/` (an unmodified copy of v0.24.2, with its licence) and adds or replaces
rules. Nothing has to be installed besides the tree-sitter CLI; `src/parser.c` was generated with
tree-sitter CLI **0.27.3**, which produces a byte-identical file from these sources:

```sh
tree-sitter generate
tree-sitter test -r
```

`tree-sitter generate` prints one warning, `rule _declaration_statement is both a supertype and
inlined`; it comes from tree-sitter-rust's grammar and is harmless. Use `-r` with `tree-sitter test`
when another grammar named `rattle` was built on the same machine: the CLI keeps one compiled
library per grammar name and may otherwise test the wrong one.

To move to a newer tree-sitter-rust, replace `vendor/tree-sitter-rust/grammar.js` and its `LICENSE`
with that release's, regenerate, run the tests, and check the rules `grammar.js` replaces (each is
marked with the Rattle form it adds).

`scripts/` holds the scripts used for the numbers above (`parse-corpus.sh`, `summarise.mjs`,
`tree-hashes.mjs`, `compare-trees.mjs`, `errors.scm`); they take the paths of the files to parse as
arguments, and need Node.js.

## Licence

MIT; see `LICENSE`. Rattle's Apache-2.0 specification informed the language rules. See `NOTICE.md`
for sources.
