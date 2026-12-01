/-!
Pure string → data helpers. Kept free of `IO` so they can be tested without
touching the filesystem; `AocKit.Input` wraps them for real files.

Note on `String.split` (Lean 4.36): it does *not* collapse consecutive
separators, so `"a b  c".split Char.isWhitespace` yields an empty slice in the
middle. Every helper here filters those out, which is most of the point.
-/

namespace AocKit.Parse

/-- Whitespace-separated, non-empty tokens. -/
def words (s : String) : Array String :=
  (s.split Char.isWhitespace).toArray.filterMap fun w =>
    if w.isEmpty then none else some w.toString

/-- Split on `sep`, trimming each field and dropping empties.
Handles `"1, 2,,3"` the way you would want. -/
def fields (sep : Char) (s : String) : Array String :=
  (s.split sep).toArray.filterMap fun f =>
    let t := f.trimAscii
    if t.isEmpty then none else some t.toString

/-- Lines, with one trailing newline ignored. Interior blank lines are kept,
since puzzles use them as group separators — see `blocks`. -/
def lines (s : String) : Array String :=
  let ls := (s.split '\n').toArray.map (·.toString)
  match ls.back? with
  | some "" => ls.pop
  | _ => ls

/-- Lines with all blanks dropped. -/
def nonEmptyLines (s : String) : Array String :=
  (lines s).filter (!·.isEmpty)

/-- Blank-line-separated blocks, each trimmed. The usual AoC "groups" shape. -/
def blocks (s : String) : Array String :=
  (s.splitOn "\n\n").toArray.filterMap fun b =>
    let t := b.trimAscii
    if t.isEmpty then none else some t.toString

/-- Apply `f` to every element, reporting the 1-based index of the first
failure. Deliberately not `filterMap` — a puzzle input with a bad line should
be an error, not a silently dropped or zeroed element. -/
def allBy {α : Type} (f : String → Option α) (what : String)
    (xs : Array String) : Except String (Array α) :=
  xs.zipIdx.foldlM (fun acc (x, i) =>
    match f x with
    | some v => .ok (acc.push v)
    | none => .error s!"item {i + 1}: expected {what}, got {x.quote}") #[]

/-- All whitespace-separated tokens as `Nat`s. -/
def nats (s : String) : Except String (Array Nat) :=
  allBy String.toNat? "a natural number" (words s)

/-- All whitespace-separated tokens as `Int`s. -/
def ints (s : String) : Except String (Array Int) :=
  allBy String.toInt? "an integer" (words s)

/-- One `Nat` per non-blank line. -/
def natLines (s : String) : Except String (Array Nat) :=
  allBy String.toNat? "a natural number" (nonEmptyLines s)

/-- One `Int` per non-blank line. -/
def intLines (s : String) : Except String (Array Int) :=
  allBy String.toInt? "an integer" (nonEmptyLines s)

end AocKit.Parse
