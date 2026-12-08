# Acknowledgments

## AI assistance

**Claude (Anthropic), via Claude Code** helped write:

- `source/sender.cpp`, including the field-trial memory change;
- the receiver's exact DATA-length check in `source/receiver.cpp`;
- the Makefile change and `make check-vectors`;
- `tests/packet_vector_check.cpp`, `field-trial/make_field_data.cpp`;
- the orchestration scripts `tests/run_cp1.sh`, `tests/run_all.sh`,
  `tests/make_zip.sh`, `field-trial/run_trial.sh`;
- drafts of the README, field-trial and Kathará guides, and the report.

**What we verified ourselves:**

- All five published ABC packets are reproduced byte for byte, and a
  corrupted copy is rejected (`make check-vectors`).
- Localhost transfers of the empty, ABC, all-byte, 8 KiB and 262,144-byte
  fixtures with our sender and receiver: exit 0 and identical bytes.
- Rejection of a 262,145-byte input, invalid ports and wrong argument counts
  before any packet is sent; the receiver refuses an existing output.
- A retransmission after a lost DATA packet (`evidence/local/`).
- The course-tool runs, Kathará transfer and field-trial measurements in
  `evidence/` and `field-trial/results/` were run by the group on a course
  Linux PC.

Both members read and can explain the code they are credited with in
`CONTRIBUTIONS.md`.

## Other sources

- CPSC 3780 FieldDrop assignment, Checkpoint 1 handout, starter README and
  course tool guide.
- zlib `crc32` (linked with `-lz`).
