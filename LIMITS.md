# Limits

`UniText` works on texts of up to 1 TiB of UTF-8, if there is memory for them, and `UniText.Core` on any text that fits in
your arrays. No letter has too many marks: a run of marks is put in order without storing it. This page gives the reason for each number
that stands in the code.

## fixed-by-the-standard
- Value: 3, 4, 19, 21, 28, 64, 254, 4352, 4449, 4519, 44032
- Why: the Unicode Standard and the size of a SET fix them. 4352, 4449, 4519 and 44032 are the first Hangul consonant, vowel, last
  consonant and syllable, and 19, 21 and 28 say how many of each there are (chapter 3.12). A combining class is a number up to 254, so
  four sets of 64 hold them all. In version 16.0.0 no character comes apart into more than four, and none becomes more than three when
  its case changes. The program that makes the tables stops if a later version has a longer one.
- At the limit: nothing happens. No input can reach these numbers as a limit.

## sizes-of-room
- Value: 256, 1024, 4096, 16384, 65536, 262144, 1048576, 4194304, 16777216, 67108864, 268435456, 1073741824, 4294967296, 17179869184,
  68719476736, 274877906944, 1099511627776
- Why: the length of an array is fixed in Oberon, so the module `UniText` has one array for each of many sizes, each four times as long
  as the one before, and works in the smallest that fits. It is freed before the call returns. `UniText.Core` has no such sizes: it works
  in arrays of yours.
- At the limit: a STRING whose UTF-8 text, or that of its result, has more than 1 TiB stops the program, as running out of memory does.
