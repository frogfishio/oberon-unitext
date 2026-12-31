# @oberon/unitext

Compare text that people typed in different ways, bring it into one form, change its case, and ask what a character is. This package
implements normalization, case mapping, caseless matching and character properties of the Unicode® Standard, version 16.0.0, for
Oberon-07z.

`"André"` can be five characters or six: the accent can be part of the letter or stand behind it. Both look the same, and `=` says that they
differ. This library knows that they are the same text, that `STRASSE` and `Straße` differ only in case, and that a capital sigma gives
another small letter at the end of a word.

```oberon
MODULE Main;
(* Compare and look up names that people typed in different ways. *)
IMPORT UniText, IO, IO.Console;

PROCEDURE Say(line: STRING);
BEGIN ASSERT(Console.PrintLine(line) = IO.Ok)
END Say;

PROCEDURE main(): INTEGER;
VAR stored, typed: STRING;
BEGIN
  stored := "Andr\u{E9} Strau\u{DF}";       (* e with acute as one character *)
  typed := "ANDRE\u{301} STRAUSS";          (* E, and behind it a combining acute *)
  IF stored # typed THEN Say("Not the same characters") END;
  IF UniText.EqualFold(stored, typed) THEN Say("but the same name.") END;

  (* Names that match have the same key, so a key can index a table. *)
  IF UniText.CaselessKey(stored) = UniText.CaselessKey(typed) THEN Say("One key for both.") END;

  (* Store text in one form: NFC joins the letter and its accent. *)
  typed := UniText.NFC(typed);
  Say(UniText.Upper(stored) + ", " + UniText.Lower(typed));

  IF UniText.IsLetter(stored[4]) & UniText.IsLower(stored[4]) THEN Say("A lowercase letter.") END;
  IF UniText.Category("+") = UniText.Sm THEN Say("A mathematical symbol, by Unicode " + UniText.Version()) END
RETURN 0 END main;
END Main.
```

Run it as shown below and it prints:

```text
Not the same characters
but the same name.
One key for both.
ANDRÉ STRAUSS, andré strauss
A lowercase letter.
A mathematical symbol, by Unicode 16.0.0
```

## Getting started

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/unitext 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`. You need Oberon 1.2.0 or later.

## Which call

| You want to | Use |
|---|---|
| Know whether two names are the same, whatever their case and however their accents are encoded | `EqualFold(a, b)` |
| Find such names in a table | `CaselessKey(s)` as the key |
| Know whether two texts are the same, where case counts | `Equivalent(a, b)` |
| Store or send text in one form | `NFC(s)` |
| Show text in capitals or small letters | `Upper(s)`, `Lower(s)`, and for text that can be Greek `Upper(NFD(s))` |
| Ask what one character is | `IsLetter(c)`, `IsSpace(c)`, `Category(c)` and others |
| Compare words of a protocol or a file format, such as `Content-Type` | `Text.EqualFoldASCII` of the standard library |

The standard library knows the letters of ASCII only: `Text.UpperASCII`, `Text.LowerASCII`, `Text.EqualFoldASCII`, `Text.Trim` and
`Text.ASCII.IsSpace` leave every other character alone. For ASCII text both give the same, with one difference that matters: here `k`
also matches the Kelvin sign U+212A, and `s` the long s U+017F. So use `Text.EqualFoldASCII` where a format says which ASCII words it
knows, and this library for what people write.

## Text

`IMPORT UniText;` Every call takes and gives plain values. None of them can fail on any STRING, also not on an empty one.

| Call | Result |
|---|---|
| `NFC(s)` | Normalization Form C: accents joined to their letters where possible. |
| `NFD(s)` | Normalization Form D: accents taken apart and put in canonical order. |
| `Equivalent(a, b)` | Whether the texts are canonically equivalent: the same text, however its accents are encoded. |
| `EqualFold(a, b)` | Whether the texts match when neither case nor the encoding of accents counts. |
| `CaselessKey(s)` | A text that is the same for exactly those texts that `EqualFold` matches. |
| `Fold(s)` | Full default case folding: `"Straße"` gives `"strasse"`. The result need not be normalized. |
| `Upper(s)` | Full uppercase: `"Straße"` gives `"STRASSE"`. |
| `Lower(s)` | Full lowercase, with the final sigma: `"ΟΔΟΣ"` gives `"οδος"`. |
| `Version()` | The version of the Unicode Standard, `"16.0.0"`. |
| `Describe(status)` | A sentence for a status of `UniText.Core`. |

- **`EqualFold`** is canonical caseless matching, definition D145 of the Unicode Standard: it compares `NFD(Fold(NFD(s)))` of both texts.
  `Fold` alone is not enough, because it calls `"É"` and an `"e"` with a combining accent different. Accents themselves count: `"e"` does
  not match `"é"`.
- **`Upper` and `Lower`** are for people to read, not for comparing. A result can be longer than its source, and `Lower(Upper(s))` need not
  be `Lower(s)`. For text that can be Greek write `UniText.Upper(UniText.NFD(s))`. The small iota below a letter becomes a capital letter
  behind it, and that comes out right only if the iota is the last of the marks. In NFD it always is, in NFC not always: `"ῃ̄"` would get
  its bar on the iota. The result has its accents apart. Put `UniText.NFC` around it to join them again.
- **A result** of any call in this table has at most three times as many UTF-8 bytes as its source. NFC too can make a text longer: some
  characters come apart in every form. A kind of conversion that a later version adds can need more, and will say so.

### Turkish and other languages

No call here knows a language. That matters for Turkish and Azeri, where `i` and `İ` are a pair, and `ı` and `I`. Change these letters first,
on text in NFC:

```oberon
IF Text.Replace(s, "i", "İ", s) THEN s := UniText.Upper(s) END;                                      (* Turkish uppercase *)
IF Text.Replace(s, "İ", "i", s) & Text.Replace(s, "I", "ı", s) THEN s := UniText.Lower(s) END;       (* Turkish lowercase *)
```

`Text.Replace` is FALSE only when the text would become too long. The rules of Lithuanian, which keep the dot of a small i under an
accent, are left out. So are titles, where each word begins with a capital.

## Characters

| Call | Result |
|---|---|
| `Category(c)` | The general category, as one of the constants `Lu`, `Ll`, `Nd`, `Zs`, ... `Cn`. |
| `IsLetter(c)` | The category is one of `Lu`, `Ll`, `Lt`, `Lm`, `Lo`. A combining accent is a mark, not a letter. |
| `IsDigit(c)` | The category is `Nd`: a decimal digit of any script, not only `0` to `9`. |
| `IsSpace(c)` | The property White_Space: tab, line feed, space, the space without a break, and spaces of other widths. |
| `IsUpper(c)`, `IsLower(c)` | The properties Uppercase and Lowercase. They include `Ⅰ`, which is not a letter by category. |
| `UpperChar(c)`, `LowerChar(c)` | The one character in the other case, or `c` itself. `"ß"` has no single uppercase character here. |
| `IsAssigned(c)` | Whether version 16.0.0 knows the character: the category is not `Cn`. |

The zero width space U+200B lacks that property, so `IsSpace` is FALSE for it. A CHAR is never a surrogate, so no CHAR has the
category `Cs`.

What a reader sees as one character can be several: a letter with two accents, or a flag. This library does not find such groups.

## Keys that you store

A new version of the Unicode Standard adds characters, and a later version of this library will use it. Its answers then change for the
characters that are new, and can change for others: a category is sometimes corrected.

- **A new Unicode version is a new minor version of this package**, such as 1.1.0, never only 1.0.1, and CHANGELOG.md names it. To stay with
  one, write `"@oberon/unitext" = "=1.0.0"` in `gritpack.toml`.
- **Store `UniText.Version()` beside keys** and normalized text that you keep, in a database or an index. When it is another one than that of
  the running program, make the keys again from the original texts. So keep the originals: a key cannot be turned back.
- **Two programs that exchange keys** need the same version. The Unicode Consortium promises that a text in which all characters are
  assigned keeps its normal forms in every later version. You can refuse all others:

```oberon
PROCEDURE AllAssigned(s: STRING): BOOLEAN;
VAR i, count: INTEGER;
BEGIN
  i := 0; count := LEN(s);
  WHILE (i < count) & UniText.IsAssigned(s[i]) DO INC(i) END
RETURN i = count
END AllAssigned;
```

## Without a heap, and texts in pieces

Most programs need only `UniText`, as above. This part is for programs without a heap, and for texts too long to have in memory.

`IMPORT UniText.Core;` does the same on UTF-8 in arrays of yours, and builds with `--heap none`. `UniText` calls it, so both give the same
results. It has the same questions about characters, and three more calls:

```oberon
PROCEDURE Transform*(kind: INTEGER; src: ARRAY OF BYTE; part: Bytes.Range;
                     VAR dst: ARRAY OF BYTE; VAR written, errorAt: INTEGER): INTEGER;
PROCEDURE Measure*(kind: INTEGER; src: ARRAY OF BYTE; part: Bytes.Range; VAR size, errorAt: INTEGER): INTEGER;
PROCEDURE LastBoundary*(kind: INTEGER; src: ARRAY OF BYTE; part: Bytes.Range; VAR cut: INTEGER): INTEGER;
```

`kind` is `NFC`, `NFD`, `Fold`, `Upper` or `Lower`. **`Transform`** writes the result at the start of `dst`, and **`Measure`** tells how many
bytes that takes. For a caseless key, transform with `NFD`, then `Fold`, then `NFD`. `VersionMajor`, `VersionMinor` and `VersionUpdate` are
the version as numbers.

**`LastBoundary`** is for a text that does not fit in one array. A mark at the start of the next piece can still change the letter at the end
of this one, so a text cannot be cut anywhere. The call gives a safe place: convert what is before it, and keep the rest for the next piece.
This program copies a text of any length:

```oberon
MODULE Main;
(* Copy text from standard input to standard output in NFC, piece by piece, however long it is. *)
IMPORT U := UniText.Core, C := IO.Console, IO, Bytes;

CONST Room = 4096;                          (* the longest piece, and so the longest run of marks that is accepted *)

VAR
  piece: ARRAY Room OF BYTE;                (* read, and not converted yet *)
  out: ARRAY 3 * Room OF BYTE;              (* a result has at most three times as many bytes *)

(* A full piece has no place to cut: 1 if it is not UTF-8, else 2. Its last character may be cut off, which is no fault. *)
PROCEDURE WhyFull(): INTEGER;
VAR all: Bytes.Range; size, errorAt, exit: INTEGER;
BEGIN
  all.start := 0; all.count := Room; exit := 2;
  IF (U.Measure(U.NFC, piece, all, size, errorAt) = U.InvalidUTF8) & (errorAt < Room - 3) THEN exit := 1 END
RETURN exit
END WhyFull;

(* 0 when all is copied, 1 for text that is not UTF-8, 2 for too many marks in a row, 3 when reading or writing fails. *)
PROCEDURE main(): INTEGER;
VAR part, ready: Bytes.Range; used, got, cut, written, errorAt, sent, status, exit: INTEGER;
BEGIN
  used := 0; exit := 0;
  REPEAT
    status := C.ReadSome(piece, used, Room - used, got);
    IF status = IO.Ok THEN INC(used, got) ELSIF status # IO.End THEN exit := 3 END;
    (* At the end all that is left is converted. Before it only what the next piece cannot change. *)
    part.start := 0; part.count := used; cut := used;
    IF status = IO.Ok THEN ASSERT(U.LastBoundary(U.NFC, piece, part, cut) = U.Ok) END;
    IF exit = 0 THEN
      part.count := cut;
      IF U.Transform(U.NFC, piece, part, out, written, errorAt) # U.Ok THEN exit := 1
      ELSIF (cut = 0) & (used = Room) THEN exit := WhyFull()
      ELSE
        ready.start := 0; ready.count := written;
        IF C.WriteAllRange(C.Stdout, out, ready, sent) # IO.Ok THEN exit := 3 END;
        ASSERT(Bytes.Move(piece, cut, used - cut, 0)); DEC(used, cut)
      END
    END
  UNTIL (status # IO.Ok) OR (exit # 0)
RETURN exit END main;
END Main.
```

It ends with 1 for bytes that are not UTF-8, and with 2 when 4096 bytes in a row hold no place to cut, as a letter with thousands of marks.

- **A piece may end in the middle of a character.** The rest of it comes with the next piece.
- **`cut` is the start of the part when no safe place was found behind it.** At the end of the text convert all that is left. Before the end
  read more behind the piece and call again. If your array is full, use a longer one or refuse the text, as the program does.
- **For `Lower` the places are spaces, digits and other characters that end a word**, because the final sigma depends on the whole word.
- **For a caseless key** convert the whole text three times, piece by piece: with `NFD`, then `Fold`, then `NFD`.

| Status | Meaning | What to do |
|---|---|---|
| `Ok` | The call did what it says. | |
| `InvalidRange` | `part` is not inside `src`. | Correct the program. |
| `NoSpace` | `dst` is too short. | Give a longer one: `Measure` tells the size, and three times `part.count` is always enough for these five kinds. |
| `InvalidUTF8` | `part` is not valid UTF-8. | `errorAt` is the offset in `src` where the first bad character begins. Otherwise it is -1. |
| `Unsupported` | `kind` is none of the five constants. | Correct the program. |

On failure `dst`, `written`, `size` and `cut` are as before. On success the rest of `dst` is as before. Surrogates, codes above 10FFFF and
longer forms than needed are not valid UTF-8, and nothing is ever replaced by a question mark. `src` and `dst` must be different arrays. The
library cannot check that; the same array for both gives a wrong result or stops the program.

## Text from strangers

There is no limit on the number of marks behind a letter, and none is needed: the time grows with the length of the text, not with its
square, whatever the text is. Marks of many classes in a row take the longest, because the run is
read once for each class. So limit the length of what strangers send before you convert it.

`UniText` needs a heap. If memory runs out, or a text has more than 1 TiB, the program stops, as it does for any operation on a STRING.
[LIMITS.md](LIMITS.md) gives the reason for every fixed number.

## Not supported

- NFKC and NFKD, which also join characters that only look alike, such as `ﬁ` and `fi`.
- Rules of one language for case, as said above, and titlecase.
- Sorting in the order of a language, groups of characters that are read as one, breaking lines, and the width on a screen.
- Finding names that only look the same, such as a Latin `a` and a Cyrillic `а`. They do not match here.

## Data and its licence

The tables in `src/UniText/Internal.ob` are made from the Unicode Character Database, version 16.0.0, by the program in `tests/tables`. The
code of this package is under the MIT licence, [LICENSE](LICENSE). The data in `src/UniText/Internal.ob` and, in the repository, in
`tests/core/src/Vectors.ob` and `tests/every/src/Sums.ob` is copyright Unicode, Inc. and under the Unicode License V3,
[LICENSE-UNICODE.txt](LICENSE-UNICODE.txt). Pass both files on with the package.

## Running the tests

Tested on macOS arm64 with Oberon 1.2.0 and 1.4.0. The package holds only the library. Its tests are in the repository:

```sh
git clone https://github.com/frogfishio/oberon-unitext
cd oberon-unitext
gritpack sync
oberon run --release --member tests/core
oberon run --release --member tests/easy
oberon run --release --member tests/every
oberon run --release --member tests/pieces
oberon run --release --member tests/together
```

No output and exit status 0 mean that every test passed. A failure names the line that failed. `tests/every` compares the library, block by
block, with numbers made from the Unicode files: the category, properties and mappings of every character, and for every character below
U+30000 and from U+E0000 to U+E01FF also the conversions, the combining class, the effect on a final sigma and the cuts. Of the others, which
no conversion changes, it takes one in 64 for that. `tests/core` has a selection of the lines of the official conformance test. The whole
of it needs a file of the Unicode Consortium, which is not in the repository:
<https://www.unicode.org/Public/16.0.0/ucd/NormalizationTest.txt>. Give its place as the argument:

```sh
oberon run --release --member tests/official -- /path/to/NormalizationTest.txt
```

It prints `19965 lines`, `1094979 characters that part 1 does not name` and `0 wrong`: every line of every part holds for NFC and NFD, and
every character that part 1 does not name is its own NFC and NFD.

Two more programs need all seven files below in one folder, from <https://www.unicode.org/Public/16.0.0/ucd/>. `tests/tables` writes
`src/UniText/Internal.ob` again. `tests/oracle` has a second implementation, which shares no code with the library or with `tests/tables`.
It writes `tests/core/src/Vectors.ob`, and with `sums` it writes `tests/every/src/Sums.ob`. With `compare` it checks the category,
properties, mappings and conversions of each of the 1112064 characters alone, and the conversions of 41774 generated texts:

```sh
oberon run --release --member tests/tables -- /path/to/folder | cmp - src/UniText/Internal.ob
oberon run --release --member tests/oracle -- /path/to/folder | cmp - tests/core/src/Vectors.ob
oberon run --release --member tests/oracle -- /path/to/folder sums | cmp - tests/every/src/Sums.ob
oberon run --release --member tests/oracle -- /path/to/folder compare
```

| File | SHA-256 |
|---|---|
| UnicodeData.txt | `ff58e5823bd095166564a006e47d111130813dcf8bf234ef79fa51a870edb48f` |
| CaseFolding.txt | `6f1f9c588eb4a5c718d9e8f93b782685e5c7fec872cf05e8e6878053599e09bb` |
| DerivedNormalizationProps.txt | `4d4c03892dea9146d674b686e495df2d55a28d071ac474041d73518f887abddc` |
| DerivedCoreProperties.txt | `39d35161f2954497f69e08bdb9e701493f476a3d30222de20028feda36c1dabd` |
| SpecialCasing.txt | `8d5de354eef79f2395a54c9c7dcebbaf3d30fc962d0f85611ea97aa973a0c451` |
| PropList.txt | `53d614508e2a0b2305a8aa21cd60d993de9326cdf65993660dfcce4503548583` |
| NormalizationTest.txt | `d811971453e7075e1ad56fb1b301eece5aa80757b81f6156e74a1bfb3ae5ceb1` |

## Licence

MIT for the code, see [LICENSE](LICENSE), and Unicode License V3 for the data, see [LICENSE-UNICODE.txt](LICENSE-UNICODE.txt).

This package is not made, checked or endorsed by Unicode, Inc.

Unicode and the Unicode Logo are registered trademarks of Unicode, Inc. in the United States and other countries.
