# Contributions

## Victoria Morgan

- Sender (`source/sender.cpp`): argument and port validation, whole-file read
  with the 262,144-byte limit, IPv4 resolution, HELLO/DATA/FIN exchange with
  500 ms timeout and 10-transmission limit, reply filtering by endpoint,
  Session ID, type and sequence, timestamped packet log and run statistics.
- Makefile (links the shared packet code; `make check-vectors`).
- Packet-vector checker (`tests/packet_vector_check.cpp`) and write-up.
- Test scripts: `tests/run_cp1.sh`, `tests/run_all.sh`, `tests/make_zip.sh`.
- Field trial: data generator (`field-trial/make_field_data.cpp`), trial
  script, the sender memory change, and measurements.
- Receiver fix: exact DATA chunk-length check.
- Kathará guide, README, report.

## Joshua Oko

- Set up the GitHub repository with the starter files.
- Packet encoder and parser (`source/fielddrop_packet.cpp/.hpp`): header
  layout, network byte order, CRC-32, per-type validation.
- Receiver (`source/receiver.cpp`): single-session handling, endpoint and
  session filtering, duplicate DATA/HELLO/FIN handling, temporary file and
  rename, 15 s idle timeout and 6 s FIN linger, cleanup on failure.

## Shared

- Course-PC test runs, field trial and Kathará run: Victoria Morgan.
- Report review: both members.
