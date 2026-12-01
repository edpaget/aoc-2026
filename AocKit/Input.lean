import AocKit.Parse

/-!
File loading. Thin `IO` wrappers over `AocKit.Parse`, with error messages that
name the offending path and line.
-/

namespace AocKit.Input

open System (FilePath)

/-- `data/day07.txt` — two-digit, zero-padded, matching AoC's own numbering. -/
def dayPath (dataDir : FilePath) (day : Nat) : FilePath :=
  dataDir / s!"day{if day < 10 then "0" else ""}{day}.txt"

/-- Read a whole file, failing with the path in the message if it is missing.
`IO.FS.readFile` alone reports a bare errno, which is miserable to debug. -/
def read (p : FilePath) : IO String := do
  unless ← p.pathExists do
    throw <| .userError s!"no input file at {p}"
  IO.FS.readFile p

/-- Lift a parse result into `IO`, tagging the error with its source path. -/
def ofExcept {α : Type} (p : FilePath) : Except String α → IO α
  | .ok v => pure v
  | .error e => throw <| .userError s!"{p}: {e}"

def readLines (p : FilePath) : IO (Array String) :=
  Parse.lines <$> read p

def readNonEmptyLines (p : FilePath) : IO (Array String) :=
  Parse.nonEmptyLines <$> read p

def readBlocks (p : FilePath) : IO (Array String) :=
  Parse.blocks <$> read p

def readWords (p : FilePath) : IO (Array String) :=
  Parse.words <$> read p

def readNatLines (p : FilePath) : IO (Array Nat) := do
  ofExcept p (Parse.natLines (← read p))

def readIntLines (p : FilePath) : IO (Array Int) := do
  ofExcept p (Parse.intLines (← read p))

def readNats (p : FilePath) : IO (Array Nat) := do
  ofExcept p (Parse.nats (← read p))

def readInts (p : FilePath) : IO (Array Int) := do
  ofExcept p (Parse.ints (← read p))

end AocKit.Input
