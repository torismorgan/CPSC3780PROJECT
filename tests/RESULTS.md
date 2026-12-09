# Required test results (final)

Run on the course Linux PC `362telesto` (Ubuntu 24.04, g++ 13.3), course tools 1.0.0, code commit `969e958`, on 2026-12-09, with:

```sh
sh tests/run_all.sh ../FieldDrop_Course_Tools
```

**Result: 54 of 54 runs PASS** (18 tests × 3 pairs).

- **group**: our sender → our receiver
- **oursend**: our sender → reference receiver
- **ourrecv**: reference sender → our receiver

Each run's exact command, relay/injector rule, course-script output, sender/receiver/relay logs and SHA-256 values are in `evidence/tests/<pair>/caseNN/`. Machine-readable summary: `evidence/tests/summary.tsv`. Explained fault logs: `evidence/FAULT_TRACES.md`.

| Pair | Test | Relay / injector rule | Sender exit | Receiver exit | Course script | Input SHA-256 (first 16) | Output SHA-256 (first 16) |
|---|---:|---|---:|---:|---|---|---|
| group | 1 | `none` | 0 | 0 | PASS: transferred bytes match | e3b0c44298fc1c14… | e3b0c44298fc1c14… |
| group | 2 | `none` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 3 | `none` | 0 | 0 | PASS: transferred bytes match | 40aff2e9d2d8922e… | 40aff2e9d2d8922e… |
| group | 4 | `--fault delay:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | dc404a613fedaeb5… | dc404a613fedaeb5… |
| group | 5 | `none` | 0 | 0 | PASS: transferred bytes match | 2312394bd99545d9… | 2312394bd99545d9… |
| group | 6 | `--fault drop:s2c:ACK:0:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 7 | `--fault drop:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 8 | `--fault drop:s2c:ACK:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 9 | `--fault drop:s2c:FIN_ACK:2:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 10 | `--fault corrupt:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 11 | `--fault duplicate:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 12 | `--inject wrong-session` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 13 | `--inject wrong-endpoint` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 14 | `--inject early-fin` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| group | 15 | `relay with no fault (to show no packet was sent)` | 1 | NA | PASS: oversized input rejected | (262,145-byte file, not kept) | no output.bin |
| group | 16 | `none` | 1 | 1 | PASS: existing output unchanged | - | b48ed1895bff9421… |
| group | 17 | `--fault drop:c2s:DATA:1:all` | 1 | 1 | PASS: permanent loss failed and no output remains | - | no output.bin |
| group | 18 | `--inject bad-version` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 1 | `none` | 0 | 0 | PASS: transferred bytes match | e3b0c44298fc1c14… | e3b0c44298fc1c14… |
| oursend | 2 | `none` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 3 | `none` | 0 | 0 | PASS: transferred bytes match | 40aff2e9d2d8922e… | 40aff2e9d2d8922e… |
| oursend | 4 | `--fault delay:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | dc404a613fedaeb5… | dc404a613fedaeb5… |
| oursend | 5 | `none` | 0 | 0 | PASS: transferred bytes match | 2312394bd99545d9… | 2312394bd99545d9… |
| oursend | 6 | `--fault drop:s2c:ACK:0:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 7 | `--fault drop:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 8 | `--fault drop:s2c:ACK:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 9 | `--fault drop:s2c:FIN_ACK:2:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 10 | `--fault corrupt:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 11 | `--fault duplicate:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 12 | `--inject wrong-session` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 13 | `--inject wrong-endpoint` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 14 | `--inject early-fin` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| oursend | 15 | `relay with no fault (to show no packet was sent)` | 1 | NA | PASS: oversized input rejected | (262,145-byte file, not kept) | no output.bin |
| oursend | 16 | `none` | 1 | 1 | PASS: existing output unchanged | - | b48ed1895bff9421… |
| oursend | 17 | `--fault drop:c2s:DATA:1:all` | 1 | 1 | PASS: permanent loss failed and no output remains | - | no output.bin |
| oursend | 18 | `--inject bad-version` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 1 | `none` | 0 | 0 | PASS: transferred bytes match | e3b0c44298fc1c14… | e3b0c44298fc1c14… |
| ourrecv | 2 | `none` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 3 | `none` | 0 | 0 | PASS: transferred bytes match | 40aff2e9d2d8922e… | 40aff2e9d2d8922e… |
| ourrecv | 4 | `--fault delay:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | dc404a613fedaeb5… | dc404a613fedaeb5… |
| ourrecv | 5 | `none` | 0 | 0 | PASS: transferred bytes match | 2312394bd99545d9… | 2312394bd99545d9… |
| ourrecv | 6 | `--fault drop:s2c:ACK:0:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 7 | `--fault drop:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 8 | `--fault drop:s2c:ACK:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 9 | `--fault drop:s2c:FIN_ACK:2:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 10 | `--fault corrupt:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 11 | `--fault duplicate:c2s:DATA:1:first` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 12 | `--inject wrong-session` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 13 | `--inject wrong-endpoint` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 14 | `--inject early-fin` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |
| ourrecv | 15 | `relay with no fault (to show no packet was sent)` | 1 | NA | PASS: oversized input rejected | (262,145-byte file, not kept) | no output.bin |
| ourrecv | 16 | `none` | 1 | 1 | PASS: existing output unchanged | - | b48ed1895bff9421… |
| ourrecv | 17 | `--fault drop:c2s:DATA:1:all` | 1 | 1 | PASS: permanent loss failed and no output remains | - | no output.bin |
| ourrecv | 18 | `--inject bad-version` | 0 | 0 | PASS: transferred bytes match | b5d4045c3f466fa9… | b5d4045c3f466fa9… |

Notes: test 15 starts no receiver (N/A) and the relay log shows no packet. In test 16 the kept output hashes to `b48ed189…`, the SHA-256 of `preserve me` (unchanged). In test 17 no output or temporary file remains.
