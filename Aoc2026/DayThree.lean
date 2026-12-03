import AocKit

import Std.Data.HashMap

/-!
Day 3.
-/

namespace Aoc2026.DayThree

open AocKit

inductive Square where
  | tree
  | open
  deriving Repr, DecidableEq

abbrev Grid :=
  Array (Array Square)

def Square.ofChar? : Char -> Option Square
  | '#' => some .tree
  | '.' => some .open
  | _ => none

def Square.parse (s : String) : Except String (Array Square) :=
  Parse.allBy Square.ofChar? "'#' or '.'" s.chars.toArray

/-- Day 3 input: many lines of '#' = tree and '.' open ground. -/
def parse (path : System.FilePath) : IO Grid := do
  let lines ← Input.readLines path
  Input.ofExcept path (lines.mapM Square.parse)

def squarePresent (grid : Grid) (row a b : Nat) : Bool :=
  let distance := b - a
  if H : row + distance < grid.size then
    match (grid[row][a]?, grid[row][b]?, grid[row + distance][a]?, grid[row + distance][b]?) with
    | (some .tree, some .tree, some .tree, some .tree) => true
    | _ => false
  else false

def combinationsOfTrees (row : Array Square) : Array (Nat × Nat) :=
  Id.run do
    let mut pairs := #[]
    for h1 : i in [0:row.size] do
      for h2 : j in [i + 1:row.size] do
        if (row[i], row[j]) == (.tree, .tree) then
          pairs := pairs.push (i, j)
    return pairs

/-- Part 1: count the number of squares that can be made by trees on the grid. -/
def part1 (grid : Grid) : Nat :=
  grid.zipIdx.foldl (init := 0) fun acc (row, i) =>
    acc + (combinationsOfTrees row).countP fun (a, b) => squarePresent grid i a b

end Aoc2026.DayThree
