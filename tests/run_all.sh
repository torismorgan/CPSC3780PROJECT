#!/bin/sh
# Runs all 18 required tests with the course script for three pairs:
#   group sender -> group receiver
#   group sender -> reference receiver
#   reference sender -> group receiver
# and copies every log into evidence/tests/. This script only orchestrates
# commands and records results; all packet and protocol logic is in C++.
#
# Usage, from the project root on a course Linux PC:
#   sh tests/run_all.sh PATH_TO_FieldDrop_Course_Tools [PAIRS]
# PAIRS is optional: any of "group oursend ourrecv" (default: all three).
#
# The course script needs the unmodified FieldDrop_Student_Starter folder next
# to the course tools folder (it reads its fixtures from there).

set -u

tools=${1:?usage: sh tests/run_all.sh PATH_TO_FieldDrop_Course_Tools [PAIRS]}
pairs=${2:-"group oursend ourrecv"}
tools=$(CDPATH= cd -- "$tools" && pwd) || exit 2
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
fixtures="$tools/../FieldDrop_Student_Starter/tests"
out="$here/evidence/tests"

if [ ! -x "$tools/scripts/run_case.sh" ] || [ ! -x "$tools/fielddrop-relay" ]; then
    echo "Course tools not found in $tools" >&2; exit 2
fi
if [ ! -d "$fixtures" ]; then
    echo "Put the unmodified FieldDrop_Student_Starter folder next to $tools" >&2; exit 2
fi
mkdir -p "$out"

cd "$here" || exit 2
{
    echo "Date: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
    echo "Host: $(uname -a)"
    echo "Course tools: $(tr '\n' ' ' < "$tools/VERSION")"
    echo "Git commit: $(git rev-parse HEAD 2>/dev/null || echo 'not a git checkout')"
    echo "g++: $(g++ --version | head -n 1)"
} > "$out/environment.txt"

make clean > /dev/null && make > "$out/build.txt" 2>&1 || { echo "build failed, see $out/build.txt" >&2; exit 1; }
make check-vectors > "$out/packet-vector-check-linux.txt" 2>&1

send="$here/fielddrop-send"
recv="$here/fielddrop-recv"
ref_send="$tools/fielddrop-send"
ref_recv="$tools/fielddrop-recv"

# Input fixture and fault rule used by run_case.sh for each test number.
fixture_for() {
    case "$1" in
        1) echo "$fixtures/empty.bin";;
        3) echo "$fixtures/all_bytes.bin";;
        4) echo "$fixtures/kathara_8k.bin";;
        5) echo "$fixtures/max_256k.bin";;
        15|16|17) echo "";;
        *) echo "$fixtures/abc.txt";;
    esac
}
rule_for() {
    case "$1" in
        4) echo "--fault delay:c2s:DATA:1:first";;
        6) echo "--fault drop:s2c:ACK:0:first";;
        7) echo "--fault drop:c2s:DATA:1:first";;
        8) echo "--fault drop:s2c:ACK:1:first";;
        9) echo "--fault drop:s2c:FIN_ACK:2:first";;
        10) echo "--fault corrupt:c2s:DATA:1:first";;
        11) echo "--fault duplicate:c2s:DATA:1:first";;
        12) echo "--inject wrong-session";;
        13) echo "--inject wrong-endpoint";;
        14) echo "--inject early-fin";;
        15) echo "relay with no fault (to show no packet was sent)";;
        17) echo "--fault drop:c2s:DATA:1:all";;
        18) echo "--inject bad-version";;
        *) echo "none";;
    esac
}

summary="$out/summary.tsv"
[ -e "$summary" ] || printf 'pair\ttest\tsender\treceiver\trule\tsender_exit\treceiver_exit\tresult\tinput_sha256\toutput_sha256\tfolder\n' > "$summary"

run_one() {
    pair=$1; n=$2; s=$3; r=$4
    name=$(printf 'case%02d' "$n")
    dest="$out/$pair/$name"
    rm -rf "$dest"
    mkdir -p "$dest"
    input=$(fixture_for "$n")
    rule=$(rule_for "$n")
    echo "== $pair $name ($rule)"
    {
        echo "Pair: $pair"
        echo "Sender: $s"
        echo "Receiver: $r"
        echo "Relay/injector setting: $rule"
        echo "Command: \"$tools/scripts/run_case.sh\" $n \"$s\" \"$r\""
    } > "$dest/command.txt"
    "$tools/scripts/run_case.sh" "$n" "$s" "$r" > "$dest/run_case_output.txt" 2>&1
    echo "run_case.sh exit: $?" >> "$dest/run_case_output.txt"
    cat "$dest/run_case_output.txt"

    folder=$(sed -n 's/.*folder=\([^ ]*\).*/\1/p' "$dest/run_case_output.txt")
    sx=$(sed -n 's/.*sender_exit=\([^ ]*\).*/\1/p' "$dest/run_case_output.txt")
    rx=$(sed -n 's/.*receiver_exit=\([^ ]*\).*/\1/p' "$dest/run_case_output.txt")
    result=$(grep -E '^(PASS|FAIL)' "$dest/run_case_output.txt" | head -n 1)
    in_hash="-"; out_hash="-"
    if [ -n "$folder" ] && [ -d "$folder" ]; then
        mkdir -p "$dest/results-folder"
        cp -R "$folder"/. "$dest/results-folder/"
        [ -n "$input" ] && in_hash=$(sha256sum "$input" | cut -d' ' -f1)
        [ "$n" -eq 15 ] && in_hash="(262,145-byte file, not kept)"
        if [ -e "$folder/output.bin" ]; then
            out_hash=$(sha256sum "$folder/output.bin" | cut -d' ' -f1)
        else
            out_hash="no output.bin"
        fi
        {
            echo "Results folder: $folder"
            ls -la "$folder"
            echo "Input SHA-256:  $in_hash"
            echo "Output SHA-256: $out_hash"
            echo "Leftover temporary files in folder:"
            ls -a "$folder" | grep -vE '^(\.|\.\.|output\.bin|sender\.log|receiver\.log|relay\.log|too-large\.bin)$' || echo "(none)"
        } > "$dest/hashes.txt" 2>&1
        rm -f "$dest/results-folder/too-large.bin"
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
        "$pair" "$n" "$s" "$r" "$rule" "$sx" "$rx" "$result" "$in_hash" "$out_hash" "$folder" >> "$summary"
}

for pair in $pairs; do
    case "$pair" in
        group)   s=$send;     r=$recv;;
        oursend) s=$send;     r=$ref_recv;;
        ourrecv) s=$ref_send; r=$recv;;
        *) echo "unknown pair $pair" >&2; exit 2;;
    esac
    n=1
    while [ "$n" -le 18 ]; do
        run_one "$pair" "$n" "$s" "$r"
        n=$((n + 1))
    done
done

echo
echo "Evidence saved in $out"
echo "PASS: $(grep -c '	PASS' "$summary")   FAIL: $(grep -c '	FAIL' "$summary")"
grep '	FAIL' "$summary" | cut -f1,2,5 || true
