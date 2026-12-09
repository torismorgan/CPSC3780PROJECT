# Evidence

Course tools 1.0.0, course Linux PC `362telesto`, 2026-12-09.

| What | Where |
|---|---|
| All 18 tests × 3 pairs (54/54 PASS): commands, rules, logs, hashes | `tests/<pair>/caseNN/`, summary `tests/summary.tsv` (overview in `../tests/RESULTS.md`) |
| Three explained fault traces (both reference-peer directions) + rejection cases | `FAULT_TRACES.md` |
| Build log, packet-vector check on Linux, environment | `tests/build.txt`, `tests/packet-vector-check-linux.txt`, `tests/environment.txt` |
| Kathará pc1 → pc2 transfer: commands, output, exit codes, matching SHA-256 | `kathara/pc1-log.txt`, `kathara/pc2-log.txt`, `kathara/*-screenshot.png` |
| Kathará procedure | `KATHARA_STEPS.md` |
| Early local retransmission trace (macOS, before lab runs) | `local/retransmission-trace.txt` |
