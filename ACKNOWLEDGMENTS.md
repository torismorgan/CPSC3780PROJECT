# Acknowledgments

## Who did what

- **Victoria Morgan** wrote the sender (`source/sender.cpp`), the test and
  field-trial scripts, ran all the course-PC tests, the field trial and the
  Kathará transfer, and prepared the report.
- **Joshua Oko** set up the GitHub repository and wrote the packet code
  (`source/fielddrop_packet.cpp`, `.hpp`): header encoding, CRC-32 and
  packet validation. He also wrote the receiver (`source/receiver.cpp`):
  it accepts one sender at a time, saves data to a temporary file that is
  renamed only after FIN, ignores duplicate DATA, times out after 15 seconds,
  waits 6 seconds after FIN, and deletes the temporary file if anything fails.

## AI assistance

We used Claude (Anthropic) as a coding assistant. It helped write the sender,
a small fix to the receiver's DATA-length check, the test and field-trial
scripts, the field-trial data generator, and drafts of the documentation and
report.

## What we verified ourselves

- Our encoder matches all five published ABC packets byte for byte
  (`make check-vectors`).
- All 18 required tests passed in all three pairs (54/54) with the course
  tools on a course Linux PC (`tests/RESULTS.md`, `evidence/tests/`).
- The Kathará pc1 → pc2 transfer succeeded with matching SHA-256 hashes
  (`evidence/kathara/`).
- The field-trial measurements were run by us on the course PC
  (`field-trial/results/`).
- We read and can explain the code we are each credited with.

## Other sources

- CPSC 3780 FieldDrop assignment, starter files and course tool guide.
- zlib `crc32`.
