# What remains

Nothing here breaks the interface: each is a new call or a new kind for `Transform`.

- [ ] A newer version of the Unicode Standard. New files in `tests/tables` and `tests/oracle`, their checksums in both programs and in
      README.md, and a new minor version of the package, because answers change. README.md, "Keys that you store", says what users were
      promised.
      Look also for a composite that ends in a mark and then joins a character of class 0, and for a decomposition with a mark before a
      starter. Version 16.0.0 has neither, so no test shows whether `Segment` in Core.ob treats them right.
- [ ] NFKC and NFKD. UnicodeData.txt has what they need.
- [ ] Titlecase. SpecialCasing.txt has the mappings, but where a word begins needs WordBreakProperty.txt.
- [ ] Case rules of Turkish, Azeri and Lithuanian by a language that the caller names. SpecialCasing.txt has them.
- [ ] Characters as readers see them (grapheme clusters), and their width on a screen. Needs GraphemeBreakProperty.txt, emoji-data.txt and
      EastAsianWidth.txt.
- [ ] A comparison without regard to case on arrays that needs no room for keys.
- [ ] A faster table lookup, if a real program needs it. The tables are text, searched by halving.

Build note: no module here may import `Storage`. The compiler then refuses any program that also uses `IO.Directories`.
`tests/together` guards this.
