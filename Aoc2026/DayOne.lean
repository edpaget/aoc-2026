import AocKit
import Std.Data.Iterators
import Std.Data.TreeSet
import Std.Data.HashMap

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

def valueCounted (ns : Array Nat) : Std.HashMap Nat Nat :=
  ns.foldl (init := ∅) fun acc num =>
    acc.alter num fun v => some (v.getD 0 + 1)

def topN {K V : Type} [BEq K] [Hashable K]
    (cmp : V × K -> V × K -> Ordering) (m : Std.HashMap K V) (n : Nat) : 
    Std.TreeSet (V × K) cmp :=
  m.fold (init := (∅ : Std.TreeSet (V × K) cmp)) fun acc k v =>
  let candidate := (v, k)
  if acc.size < n then
    acc.insert candidate
  else
    match acc.min? with
    | some weakest =>
      if cmp candidate weakest == Ordering.gt then
        (acc.erase weakest).insert candidate
      else
        acc
    | none => acc

/-- Day 1 part 1: find the three most common numbers and take their product. -/
def part1 (ns : Array Nat) : Nat :=
  (topN lexOrd.compare (valueCounted ns) 3).foldl (init := 1) fun acc (_, k) => acc * k

/-- Day 1 part 2: find the three least common numbers and take their product. -/
def part2 (ns : Array Nat) : Nat :=
  (topN lexOrd.opposite.compare (valueCounted ns) 3).foldl (init := 1) fun acc (_, k) => acc * k

end Aoc2026.DayOne
