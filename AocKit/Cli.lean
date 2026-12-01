import AocKit.Input

/-!
Command-line parsing for a day runner.

Unknown flags and missing values are hard errors rather than being ignored, so
a typo'd flag can never silently fall back to the default day.
-/

namespace AocKit.Cli

/-- Parsed command line. Paths are `String` rather than `FilePath` so that
`Options` can derive `BEq`/`Repr` and be compared directly in tests; convert
at the IO boundary with `inputPath`. -/
structure Options where
  day     : Option Nat := none
  part    : Option Nat := none
  input   : Option String := none
  dataDir : String := "data"
  help    : Bool := false
  deriving Repr, BEq, Inhabited

def usage : String := String.intercalate "\n" [
  "usage: aoc2026 [options]",
  "",
  "  -d, --day N         puzzle day (1-25)",
  "  -p, --part N        puzzle part (1 or 2)",
  "  -i, --input PATH    read this file instead of <data-dir>/dayNN.txt",
  "      --data-dir DIR  directory holding inputs (default: data)",
  "  -h, --help          show this message"]

private def bounded (flag val : String) (lo hi : Nat) : Except String Nat :=
  match val.toNat? with
  | none => .error s!"{flag}: expected a number, got {val.quote}"
  | some n =>
    if n < lo || n > hi then .error s!"{flag}: expected {lo}-{hi}, got {n}"
    else .ok n

private def go : List String → Options → Except String Options
  | [], o => .ok o
  | "-h" :: _, o
  | "--help" :: _, o => .ok { o with help := true }
  | ["-d"], _ | ["--day"], _ => .error "--day: missing value"
  | "-d" :: v :: r, o
  | "--day" :: v :: r, o => do go r { o with day := some (← bounded "--day" v 1 25) }
  | ["-p"], _ | ["--part"], _ => .error "--part: missing value"
  | "-p" :: v :: r, o
  | "--part" :: v :: r, o => do go r { o with part := some (← bounded "--part" v 1 2) }
  | ["-i"], _ | ["--input"], _ => .error "--input: missing value"
  | "-i" :: v :: r, o
  | "--input" :: v :: r, o => go r { o with input := some v }
  | ["--data-dir"], _ => .error "--data-dir: missing value"
  | "--data-dir" :: v :: r, o => go r { o with dataDir := v }
  | f :: _, _ => .error s!"unknown option {f.quote}"

/-- Parse an argument list, as handed to `main`. -/
def parse (args : List String) : Except String Options := go args {}

/-- The file to read: `--input` wins, otherwise `<data-dir>/dayNN.txt`. -/
def inputPath (o : Options) : Except String System.FilePath :=
  match o.input, o.day with
  | some p, _ => .ok p
  | none, some d => .ok (Input.dayPath o.dataDir d)
  | none, none => .error "need --day N or --input PATH"

end AocKit.Cli
