import AocKit

/-!
Day 1.

Loading and parsing go through `AocKit`; only the `partN` bodies are puzzle
logic. Replace the `part1` body — it is a placeholder sum, not the real answer.
-/

namespace Aoc2026.DayOne

open AocKit

/-- Day 1 input: one `Nat` per line. Throws if any line is not a number. -/
def parse (path : System.FilePath) : IO (Array Nat) :=
  Input.readNatLines path

/-- PLACEHOLDER: sums the input. Replace with the actual day 1 part 1 logic. -/
def part1 (ns : Array Nat) : Nat :=
  ns.foldl (· + ·) 0

end Aoc2026.DayOne
