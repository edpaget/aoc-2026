import AocKit
import Aoc2026

/-!
Day runner. `AocKit.Cli` parses the arguments and resolves the input path;
`solve` is the one place to register a new day or part.
-/

open AocKit

/-- Registry of implemented solutions. `none` means "not implemented yet".
Add an arm here when you add a `partN` to a day module. -/
def solve (day part : Nat) (path : System.FilePath) : IO (Option String) :=
  match day, part with
  | 1, 1 => do
    let ns ← Aoc2026.DayOne.parse path
    return some (toString (Aoc2026.DayOne.part1 ns))
  | 1, 2 => do
    let ns ← Aoc2026.DayOne.parse path
    return some (toString (Aoc2026.DayOne.part2 ns))
  | 2, 1 => do
    let ns ← Aoc2026.DayTwo.parse path
    return some (toString (Aoc2026.DayTwo.part1 ns))
  | 2, 2 => do
    let ns ← Aoc2026.DayTwo.parse path
    return some (toString (Aoc2026.DayTwo.part2 ns))
  | 3, 1 => do
    let ns ← Aoc2026.DayThree.parse path
    return some (toString (Aoc2026.DayThree.part1 ns))
  | 3, 2 => do
    let ns ← Aoc2026.DayThree.parse path
    return some (toString (Aoc2026.DayThree.part2 ns))
  | _, _ => return none

private def fail (msg : String) (withUsage : Bool := true) : IO UInt32 := do
  IO.eprintln s!"error: {msg}"
  if withUsage then
    IO.eprintln Cli.usage
  return 1

def main (args : List String) : IO UInt32 := do
  let opts ←
    match Cli.parse args with
    | .error e =>
      return ← fail e
    | .ok o =>
      pure o
  if opts.help then
    IO.println Cli.usage
    return 0
  let some day := opts.day
    | return ← fail "need --day N"
  let path ←
    match Cli.inputPath opts with
    | .error e =>
      return ← fail e
    | .ok p =>
      pure p
  -- With no --part, run every part that is implemented.
  let parts :=
    match opts.part with
    | some p => [p]
    | none => [1, 2]
  let mut ran := 0
  for p in parts do
    -- Surface read/parse failures in the same `error:` shape as arg errors,
    -- rather than letting them escape as an uncaught exception.
    let result ←
      try
        solve day p path
      catch e =>
        return ← fail (toString e) (withUsage := false)
    match result with
    | some answer =>
      IO.println s!"day {day} part {p}: {answer}"
      ran := ran + 1
    | none =>
      -- Only noisy when the part was asked for explicitly.
      if opts.part.isSome then
        return ← fail s!"day {day} part {p} is not implemented" (withUsage := false)
  if ran == 0 then
    return ← fail s!"day {day} has no implemented parts" (withUsage := false)
  return 0
