import AocKit

import Std.Data.TreeSet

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

abbrev Point :=
  (Nat × Nat)

def Point.cmp (a b : Point) : Ordering :=
  (compare a.1 b.1).then (compare a.2 b.2)

def Point.distance (a b : Point) : (Int × Int) :=
  ((a.1 : Int) - (b.1 : Int), (b.2 : Int) - (a.2 : Int))

def Point.move (a : Point) (dist : (Int × Int)) : Option Point := do
  let x ← (a.1 + dist.2).toNat?
  let y ← (a.2 + dist.1).toNat?
  (x, y)

instance : Ord Point :=
  ⟨Point.cmp⟩

abbrev PointSquare :=
  { s : Std.TreeSet Point compare // s.size = 4 }

def PointSquare.cmp (a b : PointSquare) : Ordering :=
  compare a.val.toList b.val.toList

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

def Grid.get (grid : Grid) (p : Point) : Option Square := do
  let row ← grid[p.2]?
  row[p.1]?

def square (grid : Grid) (a b : Point) : Option PointSquare := do
  let distance := Point.distance a b
  let c ← Point.move a distance
  let d ← Point.move b distance
  match (Grid.get grid c, Grid.get grid d) with
  | (some .tree, some .tree) =>
    let s := Std.TreeSet.ofList [a, b, c, d]
    if h : s.size = 4 then
      .some ⟨s, h⟩
    else
      .none
  | _ =>
    .none

def combinationsOfTrees (row : Array Square) : Array Point :=
  Id.run do
    let mut pairs := #[]
    for h1 : i in [0:row.size] do
      for h2 : j in [i + 1:row.size] do
        if (row[j], row[i]) == (.tree, .tree) then
          pairs := pairs.push (j, i)
    return pairs

def allTreePairs (grid : Grid) : Array (Point × Point) :=
  let vectorGrid := grid.zipIdx.flatMap fun (row, y) => row.zipIdx.map fun (v, x) => (x, y, v)
  let filtered := vectorGrid.filterMap fun (x, y, v) => if v == .tree then some (x, y) else none
  filtered.zipIdx.flatMap fun (p, i) => (filtered.extract (i + 1)).map fun (p2) => (p, p2)

/-- Part 1: count the number of squares that can be made by trees on the grid. -/
def part1 (grid : Grid) : Nat :=
  grid.zipIdx.foldl (init := 0) fun acc (row, i) =>
    acc + (combinationsOfTrees row).countP fun (a, b) => square grid (a, i) (b, i) != .none

/-- Part 2: count the number of squares that can be made by trees on the grid. -/
def part2 (grid : Grid) : Nat :=
  let s := (allTreePairs grid).filterMap fun (a, b) => square grid a b
  let sqs := Std.TreeSet.ofArray s PointSquare.cmp
  sqs.size

end Aoc2026.DayThree
