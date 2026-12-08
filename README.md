# FieldDrop (CPSC 3780, Fall 2026)

Stop-and-wait file transfer over IPv4 UDP. `fielddrop-send` sends one file
(0–262,144 bytes) to `fielddrop-recv`, which writes it to a new output file.

## Build (course Linux PC)

Requires `g++`, `make` and the zlib development files (all on the course image).

```sh
make clean && make
```

This produces `./fielddrop-send` and `./fielddrop-recv`. `make clean` removes
all build outputs.

## Normal transfer

Terminal 1 (receiver; the output file must not already exist):

```sh
./fielddrop-recv received.bin 43000
```

Terminal 2 (sender):

```sh
./fielddrop-send tests/abc.txt 127.0.0.1 43000
```

Both programs exit 0 on success. The receiver stays up about six seconds after
FIN to answer a repeated FIN; that wait is expected. Check the result:

```sh
sha256sum tests/abc.txt received.bin
```

The sender prints a timestamped log of every packet on stderr. Its last line
reports elapsed time, retransmissions and peak memory.

Sender exit codes: `0` success; `2` wrong argument count or invalid port;
`1` any other failure (unreadable or oversized input, unresolvable host, no
reply after 10 transmissions). Receiver exit codes: `0` success; `1` failure
(output exists, file error, 15 s timeout); `2` usage error.

## Packet-vector check

```sh
make check-vectors
```

Encodes the published ABC packets and compares them with
`tests/packet-vectors.txt`. See `tests/PACKET_VECTORS.md`.

## Course tests (all 18, three peer pairs)

Course tools location: extract the course-tool ZIP matching `uname -m`
(`FieldDrop_Course_Tools/`) **next to** the unmodified
`FieldDrop_Student_Starter/` folder; the course script reads its fixtures from
the starter folder. Then, from this project folder:

```sh
sh tests/run_all.sh PATH_TO/FieldDrop_Course_Tools
```

It builds the project and runs tests 1–18 for group→group, group
sender→reference receiver, and reference sender→group receiver. Logs, hashes
and PASS/FAIL lines go to `evidence/tests/`; the summary is
`evidence/tests/summary.tsv`. A single case can be run directly:

```sh
PATH_TO/FieldDrop_Course_Tools/scripts/run_case.sh 8 "$PWD/fielddrop-send" "$PWD/fielddrop-recv"
```

## Field trial

```sh
sh field-trial/run_trial.sh PATH_TO/FieldDrop_Course_Tools
```

See `field-trial/README.md` for the data file, fault rules and the
before/after change.

## Kathará

Step-by-step commands: `evidence/KATHARA_STEPS.md`. Results: `evidence/kathara/`.

## Layout

- `source/` – C++: `fielddrop_packet.*` (encode, parse, CRC-32), `sender.cpp`, `receiver.cpp`.
- `tests/` – fixtures, packet-vector checker, test scripts, procedures and results.
- `field-trial/` – our data file and generator, trial script and measurements.
- `evidence/` – test logs, packet traces, Kathará proof.
- `report.pdf` – final report.
