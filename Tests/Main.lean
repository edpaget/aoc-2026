import AocKit

/-!
Tests for `AocKit`. Run with `mise run test` (`lake test`).

Pure checks are values in `pureChecks`; cases needing real files go in
`ioChecks` and run inside a temp dir that is cleaned up afterwards.
-/

open AocKit

/-- `Except` ships no `BEq`, but comparing whole results — including the exact
error message — is most of what these tests want to do. -/
instance {ε α : Type} [BEq ε] [BEq α] : BEq (Except ε α) where
  beq
    | .ok a, .ok b => a == b
    | .error a, .error b => a == b
    | _, _ => false

structure Check where
  name : String
  ok : Bool
  detail : String

/-- Assert `got == expected`, recording both sides for the failure report. -/
def eq {α : Type} [BEq α] [Repr α] (name : String) (got expected : α) : Check :=
  { name, ok := got == expected, detail := s!"expected {repr expected}, got {repr got}" }

/-- Assert a result is an error, without pinning the exact message. -/
def isErr {α : Type} (name : String) (got : Except String α) : Check :=
  match got with
  | .error _ => { name, ok := true, detail := "" }
  | .ok _ => { name, ok := false, detail := "expected an error, got .ok" }

def pureChecks : List Check :=
  [
    -- Parse.words / fields: the separator-collapsing that `String.split` lacks
    eq "words splits on whitespace" (Parse.words "a b c") #["a", "b", "c"],
    eq "words collapses runs" (Parse.words "a b  c   d") #["a", "b", "c", "d"],
    eq "words ignores lead/trail" (Parse.words "  a b  ") #["a", "b"],
    eq "words handles tabs/newlines" (Parse.words "a\tb\nc") #["a", "b", "c"],
    eq "words of empty is empty" (Parse.words "") (#[] : Array String),
    eq "fields trims each" (Parse.fields ',' "1, 2 ,3") #["1", "2", "3"],
    eq "fields drops empties" (Parse.fields ',' "1,,2") #["1", "2"],
    -- Parse.lines: one trailing newline dropped, interior blanks preserved
    eq "lines splits" (Parse.lines "a\nb\nc") #["a", "b", "c"],
    eq "lines drops one trailing nl" (Parse.lines "a\nb\n") #["a", "b"],
    eq "lines keeps interior blank" (Parse.lines "a\n\nb\n") #["a", "", "b"],
    eq "lines keeps second trailing nl" (Parse.lines "a\n\n") #["a", ""],
    eq "nonEmptyLines drops blanks" (Parse.nonEmptyLines "a\n\nb\n") #["a", "b"],
    -- Parse.blocks: AoC "groups"
    eq "blocks splits on blank line" (Parse.blocks "a\nb\n\nc") #["a\nb", "c"],
    eq "blocks trims trailing nl" (Parse.blocks "a\n\nb\n") #["a", "b"],
    eq "blocks of single group" (Parse.blocks "a\nb") #["a\nb"],
    -- Parse number conversion: success and indexed failure
    eq "nats parses tokens" (Parse.nats "1 2 3") (.ok #[1, 2, 3]),
    eq "natLines parses lines" (Parse.natLines "1\n2\n\n3\n") (.ok #[1, 2, 3]),
    eq "ints parses negatives" (Parse.ints "-1 2 -3") (.ok #[-1, 2, -3]),
    eq "nats reports bad index" (Parse.nats "1 x 3")
      (.error "item 2: expected a natural number, got \"x\""),
    isErr "nats rejects negative" (Parse.nats "1 -2"),
    isErr "natLines rejects garbage" (Parse.natLines "1\nnope\n"),
    -- Cli.parse: long flags, short flags, defaults
    eq "parse defaults" (Cli.parse []) (.ok {}),
    eq "parse --day" (Cli.parse ["--day", "7"]) (.ok { day := some 7 }),
    eq "parse -d" (Cli.parse ["-d", "7"]) (.ok { day := some 7 }),
    eq "parse --part" (Cli.parse ["--part", "2"]) (.ok { part := some 2 }),
    eq "parse --input" (Cli.parse ["--input", "f.txt"]) (.ok { input := some "f.txt" }),
    eq "parse --data-dir" (Cli.parse ["--data-dir", "d"]) (.ok { dataDir := "d" }),
    eq "parse combines flags" (Cli.parse ["-d", "3", "-p", "2", "--data-dir", "d"])
      (.ok { day := some 3, part := some 2, dataDir := "d" }),
    eq "parse --help" (Cli.parse ["--help"]) (.ok { help := true }),
    eq "parse -h wins over rest" (Cli.parse ["-h", "--bogus"]) (.ok { help := true }),
    -- Cli.parse: rejections. A typo must never silently use the default.
    isErr "reject unknown flag" (Cli.parse ["--nope"]),
    isErr "reject bare positional" (Cli.parse ["7"]),
    isErr "reject missing day value" (Cli.parse ["--day"]),
    isErr "reject missing input value" (Cli.parse ["--input"]),
    isErr "reject non-numeric day" (Cli.parse ["--day", "x"]),
    isErr "reject day 0" (Cli.parse ["--day", "0"]),
    isErr "reject day 26" (Cli.parse ["--day", "26"]),
    isErr "reject part 3" (Cli.parse ["--part", "3"]),
    -- Cli.inputPath: resolution and zero-padding
    eq "inputPath pads single digit" ((Cli.inputPath { day := some 7 }).map (·.toString))
      (.ok "data/day07.txt"),
    eq "inputPath keeps two digits" ((Cli.inputPath { day := some 21 }).map (·.toString))
      (.ok "data/day21.txt"),
    eq "inputPath honours data-dir"
      ((Cli.inputPath { day := some 1, dataDir := "in" }).map (·.toString)) (.ok "in/day01.txt"),
    eq "inputPath: --input wins over --day"
      ((Cli.inputPath { day := some 1, input := some "f.txt" }).map (·.toString)) (.ok "f.txt"),
    isErr "inputPath needs day or input" (Cli.inputPath {})]

/-- Checks that touch the filesystem, inside a throwaway directory. -/
def ioChecks : IO (List Check) :=
  IO.FS.withTempDir fun dir => do
    let good := dir / "day01.txt"
    IO.FS.writeFile good "1721\n979\n366\n"
    let blocky := dir / "blocks.txt"
    IO.FS.writeFile blocky "a\nb\n\nc\n"
    let bad := dir / "bad.txt"
    IO.FS.writeFile bad "1\nnope\n"
    let missing := dir / "nope.txt"
    let readOk ← Input.readNatLines good
    let linesOk ← Input.readLines good
    let blocksOk ← Input.readBlocks blocky
    -- a missing file and a bad parse must both throw, not return junk
    let missingThrew ←
      (do
            let _ ← Input.read missing;
            pure false) <|>
          pure true
    let badThrew ←
      (do
            let _ ← Input.readNatLines bad;
            pure false) <|>
          pure true
    -- and the missing-file message must name the path
    let missingMsg ←
      try
        let _ ← Input.read missing;
        pure ""
      catch e =>
        pure (toString e)
    return [eq "readNatLines parses a file" readOk #[1721, 979, 366],
        eq "readLines drops trailing nl" linesOk #["1721", "979", "366"],
        eq "readBlocks groups" blocksOk #["a\nb", "c"],
        eq "read throws on missing file" missingThrew true,
        eq "readNatLines throws on bad line" badThrew true,
        { name := "missing-file error names the path"
          ok := (missingMsg.splitOn "nope.txt").length == 2
          detail := s!"message was {missingMsg.quote}" },
        eq "dayPath pads" ((Input.dayPath "data" 7).toString) "data/day07.txt"]

def main : IO UInt32 := do
  let checks := pureChecks ++ (← ioChecks)
  let failed := checks.filter (!·.ok)
  for c in checks do
    IO.println s!"{if c.ok then "ok  " else "FAIL"} {c.name}"
  unless failed.isEmpty do
    IO.println ""
    for c in failed do
      IO.println s!"FAIL {c.name}: {c.detail}"
    IO.println s!"\n{failed.length} of {checks.length} checks failed"
    return 1
  IO.println s!"\nall {checks.length} checks passed"
  return 0
