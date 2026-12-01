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
mise run test    # lake test  — AocKit test suite
mise run run     # lake exe aoc2026 -- see Running below
mise run clean   # lake clean
mise run deps    # lake update
```

## Running

```sh
lake exe aoc2026 --day 1            # every implemented part of day 1
lake exe aoc2026 --day 1 --part 1   # one part; errors if not implemented
lake exe aoc2026 -d 1 -i other.txt  # override the input path
lake exe aoc2026 --help
```

Input defaults to `data/dayNN.txt` (two digits, zero-padded). Parts 1 and 2
share one input file, as AoC serves one input per day.

Add a day by writing `Aoc2026/DayNN.lean` with a `parse` and a `partN`, then
registering an arm in `solve` in `Main.lean`.

## Layout

```
AocKit.lean          helper-lib root
AocKit/Parse.lean    pure string -> data (words, lines, blocks, numbers)
AocKit/Input.lean    file loading (IO wrappers over Parse)
AocKit/Cli.lean      argument parsing
Tests/Main.lean      AocKit test suite (`mise run test`)
Aoc2026.lean         solution library root
Aoc2026/Basic.lean   solution source
Aoc2026/DayOne.lean  day 1
Main.lean            executable entry point (`aoc2026`)
lakefile.toml        Lake package configuration
data/                puzzle inputs (git-ignored except .gitkeep)

`AocKit` is deliberately free of puzzle logic so it can be lifted into its own
package and reused across years. Solutions live in `Aoc2026`.
```
