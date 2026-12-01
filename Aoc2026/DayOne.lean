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

def vkCmp {V K : Type} [Ord V] [Ord K] (a b : V × K) : Ordering :=
  match compare a.1 b.1 with
    | Ordering.eq => compare a.2 b.2
    | ord => ord

def valueCounted (ns : Array Nat) : Std.HashMap Nat Nat :=
  ns.foldl (init := ∅) fun acc num =>
    acc.alter num fun
      | none => some 1
      | some n => some (n + 1)

def topN {K V : Type} [BEq K] [Hashable K] [Ord V] [Ord K]
    (m : Std.HashMap K V) (n : Nat) : Std.TreeSet (V × K) vkCmp :=
    if n == 0 then ∅
    else
      m.fold (init := (∅ : Std.TreeSet (V × K) vkCmp)) fun acc k v =>
      let candidate := (v, k)
      if acc.size < n then
        acc.insert candidate
      else
        match acc.min? with
        | some smallest =>
          if vkCmp candidate smallest == Ordering.gt then
            (acc.erase smallest).insert candidate
          else
            acc
        | none => acc

/-- Day 1 part 1: find the three most common numbers and take their product. -/
def part1 (ns : Array Nat) : Nat :=
  (topN (valueCounted ns) 3).iter
    |>.map Prod.snd
    |>.fold (init := 1) (· * ·)

end Aoc2026.DayOne
