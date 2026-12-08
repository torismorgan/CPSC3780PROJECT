# Kathará run — step by step

Do this on a course Linux PC. Copy every command and its output into
`evidence/kathara/kathara-run.txt` (copy and paste from the terminals is fine).

## 1. Start the lab (host terminal, from the project root)

```sh
sh kathara/prepare_shared.sh
cd kathara
kathara lstart --shared
```

Two terminal windows open: **pc1** and **pc2**.

## 2. pc2 — build, check address, start the receiver

```sh
ip address show eth0
cd /shared/fielddrop
make clean && make
./fielddrop-recv /tmp/fielddrop-output.bin 43000
echo "receiver exit: $?"
```

## 3. pc1 — check address and link, then send

```sh
ip address show eth0
ping -c 3 10.0.0.2
cd /shared/fielddrop
./fielddrop-send input.bin 10.0.0.2 43000
echo "sender exit: $?"
sha256sum input.bin
```

## 4. pc2 — after the receiver exits (about 6 seconds after FIN)

```sh
sha256sum /tmp/fielddrop-output.bin
ls -l /tmp/fielddrop-output.bin
```

The two SHA-256 values must be the same. Both exit codes must be `0`.

## 5. (Optional, good evidence) send the field-trial file too

On pc1, copy it into pc1's own `/tmp` first, so the receiver cannot read it
through `/shared`:

```sh
cp /shared/fielddrop/station_readings.csv /tmp/station.csv   # only if you copied it to kathara/shared/fielddrop
```

Then repeat steps 2–4 with a new output name such as `/tmp/fielddrop-output2.bin`.

## 6. Shut down (host terminal, in `kathara/`)

```sh
kathara lclean
```

## What to save in `evidence/kathara/`

- `kathara-run.txt`: all commands and output from the host, pc1 and pc2
- the two `sha256sum` lines (pc1 input, pc2 output)
- both exit codes
