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

## AI Use

I've used an LLM to setup the aockit repeatable code and the project tooling. Solutions are my own work.
