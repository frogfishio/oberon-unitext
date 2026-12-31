#!/bin/sh
# same.sh PROGRAM DATA FOLDER STORED [WORD]: the stored source is the one that the program makes from the Unicode files.
"$1" "$2" ${5:+"$5"} >"$3/made.ob" && cmp "$3/made.ob" "$4"
