#!/bin/sh
# Field trial runner. Only orchestrates commands and records results; all
# protocol logic is in the C++ programs.
#
# Usage, from the project root on a course Linux PC:
#   sh field-trial/run_trial.sh PATH_TO_FieldDrop_Course_Tools
#
# 1. Sends field-trial/station_readings.csv under two deterministic faults.
# 2. Runs 3 trials with the BEFORE sender and 3 with the AFTER sender under
#    setting A, and records elapsed time, retransmissions and peak memory.
# Each sender version is built from its own git commit.

set -u

BEFORE_COMMIT=12ab320   # input buffer always 262,145 bytes
AFTER_COMMIT=67bb798    # input buffer sized from the file

RULE_A="drop:c2s:DATA:10:first"
RULE_B="corrupt:s2c:ACK:20:first"

tools=${1:?usage: sh field-trial/run_trial.sh PATH_TO_FieldDrop_Course_Tools}
tools=$(CDPATH= cd -- "$tools" && pwd) || exit 2
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$here" || exit 2
input="$here/field-trial/station_readings.csv"
out="$here/field-trial/results"
relay="$tools/fielddrop-relay"
[ -x "$relay" ] || { echo "relay not found in $tools" >&2; exit 2; }
mkdir -p "$out"

build_version() {  # build_version COMMIT DIR
    rm -rf "$2"; mkdir -p "$2"
    git archive "$1" | tar -x -C "$2" && make -s -C "$2" > /dev/null || { echo "build of $1 failed" >&2; exit 1; }
}
build_version "$BEFORE_COMMIT" "$here/field-trial/build-before"
build_version "$AFTER_COMMIT"  "$here/field-trial/build-after"
recv="$here/field-trial/build-after/fielddrop-recv"

{
    echo "Date: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
    echo "Host: $(uname -a)"
    echo "Course tools: $(tr '\n' ' ' < "$tools/VERSION")"
    echo "Input: field-trial/station_readings.csv ($(wc -c < "$input") bytes)"
    echo "Input SHA-256: $(sha256sum "$input" | cut -d' ' -f1)"
    echo "Before commit: $BEFORE_COMMIT   After commit: $AFTER_COMMIT"
    echo "Setting A: $RULE_A   Setting B: $RULE_B"
} > "$out/environment.txt"

csv="$out/measurements.csv"
echo "phase,trial,fault_setting,code_commit,sender_exit,receiver_exit,sha256_match,elapsed_s,retransmissions,max_rss_kib" > "$csv"

# one_run NAME SENDER RULE PHASE TRIAL COMMIT
one_run() {
    name=$1; send=$2; rule=$3
    dir="$out/$name"; rm -rf "$dir"; mkdir -p "$dir"
    port=46000; rport=46001
    "$recv" "$dir/output.csv" "$port" > "$dir/receiver.log" 2>&1 & rpid=$!
    "$relay" "$rport" 127.0.0.1 "$port" --fault "$rule" > "$dir/relay.log" 2>&1 & lpid=$!
    sleep 0.3
    "$send" "$input" 127.0.0.1 "$rport" > "$dir/sender.log" 2>&1; sx=$?
    wait "$rpid"; rx=$?
    kill "$lpid" 2>/dev/null; wait "$lpid" 2>/dev/null
    if cmp -s "$input" "$dir/output.csv"; then match=yes; else match=no; fi
    stats=$(grep 'stats:' "$dir/sender.log" | tail -n 1)
    el=$(echo "$stats" | sed -n 's/.*elapsed_s=\([^ ]*\).*/\1/p')
    re=$(echo "$stats" | sed -n 's/.*retransmissions=\([^ ]*\).*/\1/p')
    rss=$(echo "$stats" | sed -n 's/.*max_rss_kib=\([^ ]*\).*/\1/p')
    echo "$4,$5,$rule,$6,$sx,$rx,$match,$el,$re,$rss" >> "$csv"
    echo "$name: sender=$sx receiver=$rx match=$match elapsed=$el retx=$re rss=${rss}KiB"
    sha256sum "$dir/output.csv" > "$dir/output.sha256" 2>/dev/null
}

one_run settingA-check "$here/field-trial/build-after/fielddrop-send" "$RULE_A" check 1 "$AFTER_COMMIT"
one_run settingB-check "$here/field-trial/build-after/fielddrop-send" "$RULE_B" check 1 "$AFTER_COMMIT"
for t in 1 2 3; do
    one_run "before-$t" "$here/field-trial/build-before/fielddrop-send" "$RULE_A" before "$t" "$BEFORE_COMMIT"
    one_run "after-$t"  "$here/field-trial/build-after/fielddrop-send"  "$RULE_A" after  "$t" "$AFTER_COMMIT"
done

echo
echo "Results in $out"
cat "$csv"
