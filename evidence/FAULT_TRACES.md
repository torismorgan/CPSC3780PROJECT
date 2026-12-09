# Explained fault traces

All three come from the course relay (tools 1.0.0) on the course Linux PC
`362telesto`, 2026-12-09, code commit `969e958`. Relay log fields: `t_ms` time
in ms, `dir` (`c2s` sender→receiver, `s2c` receiver→sender), `type`, `sid`
(Session ID, decimal), `seq`, `fault` applied, and `endpoint_response` (which
endpoint the forwarded packet went to). Full logs are in the listed folders.

## Trace 1 — Test 7, lost DATA: group sender → reference receiver

Folder: `evidence/tests/oursend/case07/results-folder/`. Rule `drop:c2s:DATA:1:first`.

```
t_ms=197818118 dir=c2s type=HELLO   sid=3718977717 seq=0 fault=pass endpoint_response=receiver
t_ms=197818119 dir=s2c type=ACK     sid=3718977717 seq=0 fault=pass endpoint_response=sender
t_ms=197818119 dir=c2s type=DATA    sid=3718977717 seq=1 fault=drop endpoint_response=receiver
t_ms=197818619 dir=c2s type=DATA    sid=3718977717 seq=1 fault=pass endpoint_response=receiver
t_ms=197818619 dir=s2c type=ACK     sid=3718977717 seq=1 fault=pass endpoint_response=sender
t_ms=197818619 dir=c2s type=FIN     sid=3718977717 seq=2 fault=pass endpoint_response=receiver
t_ms=197818620 dir=s2c type=FIN_ACK sid=3718977717 seq=2 fault=pass endpoint_response=sender
```

Our sender opened session 3718977717 (`0xddab18b5` in its own log) and got
ACK 0. The relay dropped the first DATA 1, so the reference receiver never saw
it and sent nothing. Exactly 500 ms later (…119 → …619) our sender's timer
expired and it resent DATA 1 as transmission 2 of 10 (sender log:
`timeout waiting for ACK seq 1`, `send DATA seq 1 len 3 (transmission 2/10)`).
The reference receiver accepted it and sent ACK 1, then FIN 2 / FIN_ACK 2 ended
the transfer. Both exits 0; output equals `abc.txt`. This shows our sender's
retransmission working with an independent receiver.

## Trace 2 — Test 10, corrupted DATA: reference sender → group receiver

Folder: `evidence/tests/ourrecv/case10/results-folder/`. Rule `corrupt:c2s:DATA:1:first`.

```
t_ms=197956003 dir=c2s type=HELLO   sid=2769626785 seq=0 fault=pass    endpoint_response=receiver
t_ms=197956003 dir=s2c type=ACK     sid=2769626785 seq=0 fault=pass    endpoint_response=sender
t_ms=197956004 dir=c2s type=DATA    sid=2769626785 seq=1 fault=corrupt endpoint_response=receiver
t_ms=197956504 dir=c2s type=DATA    sid=2769626785 seq=1 fault=pass    endpoint_response=receiver
t_ms=197956504 dir=s2c type=ACK     sid=2769626785 seq=1 fault=pass    endpoint_response=sender
t_ms=197956505 dir=c2s type=FIN     sid=2769626785 seq=2 fault=pass    endpoint_response=receiver
t_ms=197956515 dir=s2c type=FIN_ACK sid=2769626785 seq=2 fault=pass    endpoint_response=sender
```

Our receiver log:

```
fielddrop-recv: accepted HELLO, session 0xa51526a1, advertised size 3 bytes
fielddrop-recv: ignored invalid packet: CRC-32 verification failed
fielddrop-recv: received DATA 1, 3/3 bytes
fielddrop-recv: file completed: .../output.bin (3 bytes)
```

The relay flipped one byte of the first DATA 1 without fixing the CRC. Our
receiver recomputed CRC-32, found a mismatch, dropped the packet and sent no
ACK. The reference sender timed out after 500 ms and resent DATA 1, which
passed the CRC check and was written once. FIN arrived with sequence 2 after
all 3 bytes, so the file was renamed into place and FIN_ACK 2 was sent. Both
exits 0; output equals `abc.txt`.

## Trace 3 — Test 8, lost data ACK (duplicate suppression): group → group

Folder: `evidence/tests/group/case08/results-folder/`. Rule `drop:s2c:ACK:1:first`.

```
t_ms=197707295 dir=c2s type=HELLO   sid=3188676767 seq=0 fault=pass endpoint_response=receiver
t_ms=197707295 dir=s2c type=ACK     sid=3188676767 seq=0 fault=pass endpoint_response=sender
t_ms=197707296 dir=c2s type=DATA    sid=3188676767 seq=1 fault=pass endpoint_response=receiver
t_ms=197707296 dir=s2c type=ACK     sid=3188676767 seq=1 fault=drop endpoint_response=sender
t_ms=197707795 dir=c2s type=DATA    sid=3188676767 seq=1 fault=pass endpoint_response=receiver
t_ms=197707795 dir=s2c type=ACK     sid=3188676767 seq=1 fault=pass endpoint_response=sender
t_ms=197707796 dir=c2s type=FIN     sid=3188676767 seq=2 fault=pass endpoint_response=receiver
t_ms=197707806 dir=s2c type=FIN_ACK sid=3188676767 seq=2 fault=pass endpoint_response=sender
```

Here DATA 1 did arrive: the receiver wrote 3 bytes, moved its expected
sequence to 2, and sent ACK 1, but the relay dropped that ACK. After 500 ms the
sender resent DATA 1. The receiver saw sequence `expected − 1`, so it did
**not** write the bytes again; it only resent ACK 1 (the receiver log shows a
single `received DATA 1, 3/3 bytes`). FIN 2 was accepted because all 3
advertised bytes had arrived. The output is exactly 3 bytes and equals
`abc.txt`, so the duplicate was suppressed.

## Rejection cases (tests 15–17, group → group)

| Test | Evidence | Observation |
|---|---|---|
| 15 | `group/case15/results-folder/relay.log` has only the `listening` line | Sender exited 1 (`input file is larger than 262144 bytes`) before sending any packet |
| 16 | `group/case16/hashes.txt` | Both exited 1. `output.bin` still hashes to `b48ed189…a45f4d`, the SHA-256 of `preserve me` |
| 17 | `group/case17/results-folder/` | Relay dropped DATA 1 ten times, 500 ms apart; sender exited 1 after the 10th. Receiver logged `transfer timed out` and exited 1; no `output.bin` and no temporary file left |
