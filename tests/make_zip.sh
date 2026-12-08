#!/bin/sh
# Builds FieldDrop_GroupXX.zip from the committed files in the required layout,
# then checks it: one top-level folder, size limit, no Python or course binaries,
# clean build from a fresh extraction, and one normal localhost transfer.
#
# Usage, from the project root:   sh tests/make_zip.sh 07
# Commit (and copy report.pdf to the project root) before running it.

set -eu

group=${1:?usage: sh tests/make_zip.sh TWO_DIGIT_GROUP_NUMBER}
case "$group" in [0-9][0-9]) ;; *) echo "group must be two digits, e.g. 07" >&2; exit 2;; esac
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$here"

name="FieldDrop_Group$group"
zip="$here/$name.zip"
[ -f report.pdf ] || { echo "report.pdf missing in the project root" >&2; exit 1; }
if [ -n "$(git status --porcelain -- README.md ACKNOWLEDGMENTS.md CONTRIBUTIONS.md Makefile source tests field-trial evidence)" ]; then
    echo "Commit your changes first (git status shows uncommitted files)." >&2; exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/$name"
git archive HEAD README.md ACKNOWLEDGMENTS.md CONTRIBUTIONS.md Makefile source tests field-trial evidence \
    | tar -x -C "$work/$name"
cp report.pdf "$work/$name/report.pdf"

# Things that must never be submitted.
bad=$(find "$work/$name" \( -name '*.py' -o -name '__pycache__' -o -name 'fielddrop-relay' \
      -o -name 'fielddrop-send' -o -name 'fielddrop-recv' -o -name '*.o' \) -print)
[ -z "$bad" ] || { echo "Refusing: these must not be in the ZIP:"; echo "$bad"; exit 1; } >&2

rm -f "$zip"
(cd "$work" && zip -qr "$zip" "$name")
size=$(wc -c < "$zip" | tr -d ' ')
echo "Created $zip ($size bytes)"
[ "$size" -le 26214400 ] || { echo "ZIP is over 25 MiB" >&2; exit 1; }

# Fresh extraction check.
check="$work/check"
mkdir "$check"
(cd "$check" && unzip -q "$zip")
top=$(ls "$check")
[ "$top" = "$name" ] || { echo "ZIP top level is '$top', expected '$name'" >&2; exit 1; }
for f in README.md ACKNOWLEDGMENTS.md CONTRIBUTIONS.md Makefile source tests field-trial evidence report.pdf; do
    [ -e "$check/$name/$f" ] || { echo "missing $f" >&2; exit 1; }
done
(cd "$check/$name" && make clean > /dev/null && make > /dev/null)
[ -x "$check/$name/fielddrop-send" ] && [ -x "$check/$name/fielddrop-recv" ] || { echo "build did not produce both programs" >&2; exit 1; }

"$check/$name/fielddrop-recv" "$check/out.bin" 43999 > "$check/recv.log" 2>&1 &
rpid=$!
sleep 0.3
"$check/$name/fielddrop-send" "$check/$name/tests/abc.txt" 127.0.0.1 43999 > "$check/send.log" 2>&1
sx=$?
wait "$rpid"; rx=$?
if [ "$sx" -eq 0 ] && [ "$rx" -eq 0 ] && cmp -s "$check/$name/tests/abc.txt" "$check/out.bin"; then
    echo "Fresh extract: make clean && make OK; ABC transfer OK (sender $sx, receiver $rx)"
else
    echo "Fresh extract transfer FAILED (sender $sx, receiver $rx)" >&2; exit 1
fi
echo "Ready to submit: $zip"
