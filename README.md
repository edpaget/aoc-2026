# aoc-2026

Advent of Code 2026 solutions in Lean 4.

## Toolchain

Local tooling is managed by [mise](https://mise.jdx.dev). The Lean version is
pinned in two places, kept in sync:

- `mise.toml` — `lean = "4.36.0"`, what mise installs and puts on `PATH`
- `lean-toolchain` — `leanprover/lean4:v4.36.0`, what Lake/elan and editors read

Install the toolchain:

```sh
mise install
```

If mise is not activated in your shell, prefix commands with `mise exec --`.

## Tasks

```sh
mise run build   # lake build
mise run run     # lake exe aoc2026
mise run clean   # lake clean
mise run deps    # lake update
```

## Layout

```
Aoc2026.lean        library root, imports each module
Aoc2026/Basic.lean  library source
Main.lean           executable entry point (`aoc2026`)
lakefile.toml       Lake package configuration
inputs/             puzzle inputs (git-ignored)
```
