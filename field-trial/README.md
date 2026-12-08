# Field trial

## The file

`station_readings.csv` (33,496 bytes, inside the 8,192–65,536 byte range) is
our own simulated field-station file. It holds one week of readings from an
imaginary prairie weather and soil station, `LETH-FS01`, one row every 15
minutes (672 rows). Each row records:

- UTC timestamp
- air temperature (°C), following a daily cycle that is coolest near 05:00
  and warmest near 15:00, with slight cooling over the week
- relative humidity (%), moving opposite to temperature
- wind speed (m/s)
- soil moisture (% volumetric), slowly drying
- battery voltage (V), charging by day and draining at night

Small pseudo-random noise is added with a fixed-seed xorshift generator, so
the file is the same every time. It was produced by our C++ program
`make_field_data.cpp`:

```sh
g++ -std=c++17 -O2 -o field-trial/make-field-data field-trial/make_field_data.cpp
./field-trial/make-field-data field-trial/station_readings.csv
```

SHA-256: `b88d593efa4bfa7ea0d7c450575563a65d94a4658aa723c60f3f4638230aa105`

The file needs 66 DATA packets (65 full 512-byte packets and one 216-byte packet).

## Fault settings

| Setting | Exact relay rule | What it does |
|---|---|---|
| A | `drop:c2s:DATA:10:first` | Drops the first copy of DATA 10, so the sender must time out and resend it |
| B | `corrupt:s2c:ACK:20:first` | Flips one byte in the first ACK 20; the sender must reject it by CRC-32, time out and resend DATA 20 |

Both settings use our sender and our receiver, through the course relay.

## Before-and-after comparison (setting A)

**Change:** the sender used to allocate a 262,145-byte buffer for every
input file, then shrink it. The new version finds the file size first,
rejects oversize files at that point, and allocates only the file size + 1.

- Before: commit `12ab320`
- After: commit `67bb798`

**Expected effect (stated before measuring):** peak sender memory (max RSS)
should drop by roughly 220 KiB for this 33 KiB file, because about 229 KiB
less memory is touched. Completion time and retransmissions should not
change, because under setting A the time is dominated by the single 500 ms
timeout.

**Metric:** `max_rss_kib` (peak resident memory from `getrusage`), plus
`elapsed_s` and `retransmissions`. The sender prints all three on its last
`stats:` line.

## How to run

On a course Linux PC, with the course tools extracted:

```sh
sh field-trial/run_trial.sh PATH_TO/FieldDrop_Course_Tools
```

The script builds each version from its own git commit, runs one check
transfer under each setting, then alternates 3 BEFORE and 3 AFTER trials
under setting A. Results: `field-trial/results/measurements.csv`, with every
sender, receiver and relay log in `field-trial/results/<run>/`.

## Results

_Filled in after the lab run — copy rows from `results/measurements.csv`._

| Phase | Trial | Commit | Exit (send/recv) | SHA-256 match | Elapsed (s) | Retransmissions | Max RSS (KiB) |
|---|---|---|---|---|---|---|---|
| before | 1 | 12ab320 | | | | | |
| before | 2 | 12ab320 | | | | | |
| before | 3 | 12ab320 | | | | | |
| after | 1 | 67bb798 | | | | | |
| after | 2 | 67bb798 | | | | | |
| after | 3 | 67bb798 | | | | | |

A local preview on macOS (no relay, so no fault) already showed the expected
direction: before 1568–1696 KiB, after 1280–1472 KiB.
