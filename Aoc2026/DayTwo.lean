import AocKit

import Std.Data.HashMap

/-!
Day 2.
-/

namespace Aoc2026.DayTwo

open AocKit

inductive Color where
  | red | orange | yellow | green | blue | violet
  deriving Repr, DecidableEq, Hashable, Inhabited

def Color.ofChar? : Char -> Option Color
  | 'r' => some .red
  | 'o' => some .orange
  | 'y' => some .yellow
  | 'g' => some .green
  | 'b' => some .blue
  | 'v' => some .violet
  | _   => none

def Color.array (s : String) : Except String (Array Color) :=
  s.chars.foldM (init := #[]) fun acc c =>
    match Color.ofChar? c with
    | some col => .ok (acc.push col)
    | none => if c.isWhitespace then .ok acc else .error s!"unexpected character {c.quote}"

def Color.distance (a b : Color)  : Nat :=
  match compare a.ctorIdx b.ctorIdx with
  | .gt => (b.ctorIdx + 6) - a.ctorIdx
  | .lt => b.ctorIdx - a.ctorIdx
  | .eq => 6

/-- Day 2 input: one line of characters we want to look at individually. -/
def parse (path : System.FilePath) : IO (Array Color) := do
  match Color.array (← Input.read path) with
  | .ok cs => return cs
  | .error e => throw <| .userError s!"{path}: {e}"

/-- Part 1: find the distance travelled given the input program. -/
def part1 (cs : Array Color) : Nat := Id.run do
  let mut start : Color := .red
  let mut distance : Nat := 0
  for dest in cs do
    distance := distance + Color.distance start dest
    start := dest
  return distance
   
end Aoc2026.DayTwo