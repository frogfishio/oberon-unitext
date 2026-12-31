# Changelog

## 1.0.0

Implements the parts of the Unicode® Standard, version 16.0.0, that README.md names.

- The first version.
- `UniText`, on STRING: normal forms NFC and NFD, comparing without regard to case and keys for it, full uppercase and lowercase with the
  final sigma, categories, white space and other questions about characters, and the version of the Unicode Standard.
- `UniText.Core`, on arrays without a heap: the same, and `LastBoundary`, which cuts a long text into pieces that can be converted apart.
