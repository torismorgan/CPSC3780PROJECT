# Demo prep — FieldDrop Group 03

## Part 1 — Set up BEFORE the marker comes (about 10 min)

Do this on the lab PC. Use the **exact ZIP you submitted**.

1. Unzip your submitted ZIP and a **fresh** starter into a new folder:
   ```sh
   rm -rf ~/demo && mkdir ~/demo && cd ~/demo
   unzip -q ~/Desktop/FieldDrop_Group03_SUBMITTED.zip
   unzip -q ~/FieldDrop_Student_Starter.zip
   ```
2. Stage your code into the clean Kathará lab:
   ```sh
   cd ~/demo/FieldDrop_Student_Starter
   sh kathara/stage_submission.sh ~/demo/FieldDrop_Group03
   ```
3. Start the lab (pc1 and pc2 windows open):
   ```sh
   cd kathara && kathara lstart --shared
   ```
4. In **pc1** and in **pc2**, build and check:
   ```sh
   cd /shared/fielddrop && make clean && make
   ip address show eth0
   ```
   In pc1 also run `ping -c 3 10.0.0.2`.
5. **Stop here.** Do not start the sender or receiver. Wait for the marker.

If `kathara lstart` says the image is missing, build it from the course
`Dockerfile` first: `docker build -t fielddrop-course:1.0 -f Dockerfile .`

## Part 2 — During the demo

The marker makes a file on pc1 and picks an output name on pc2.
Use **their** file names in place of the ones below.

**pc2 (start first):**
```sh
./fielddrop-recv /tmp/OUTPUT_NAME 43000; echo "exit: $?"
```

**pc1:**
```sh
./fielddrop-send /tmp/INPUT_NAME 10.0.0.2 43000; echo "exit: $?"
sha256sum /tmp/INPUT_NAME
```

**pc2 (after it exits — about 6 seconds):**
```sh
sha256sum /tmp/OUTPUT_NAME
```

Show: both exits are `0`, and both hashes are the same.
Say: "The 6-second wait after FIN is expected. The receiver answers any
repeated FIN."

## Part 3 — Questions they may ask YOU (the sender)

**What does the sender do, step by step?**
It checks the arguments and reads the whole file first. Then it sends
HELLO with the file size and waits for ACK 0. Then it sends the file in
512-byte DATA packets, one at a time, each waiting for its ACK. Last it
sends FIN and waits for FIN_ACK. Only then does it exit 0.

**What is stop-and-wait?**
Only one packet is "in the air" at a time. We send one, wait for its ACK,
then send the next.

**How does retransmission work?**
After each send, the sender waits up to 500 ms. If the right ACK does not
come, it sends the same packet again. It tries at most 10 times. After the
10th try plus 500 ms, it gives up and exits 1.

**What if a wrong or bad reply arrives while waiting?**
It is ignored, and the 500 ms timer does **not** restart. The deadline is
set once per send; `poll` only waits for the time that is left.

**Which replies does the sender accept?**
Only replies that: come from the receiver's IP and port, pass the CRC and
header checks, have our Session ID, and are the right type and sequence.

**Why read the whole file first?**
So the size in HELLO and the bytes we send come from the same snapshot.
And so a file over 262,144 bytes is rejected before any packet is sent.

**What is the Session ID?**
A random nonzero 32-bit number picked for each transfer. It lets both
sides ignore packets from an old or different transfer.

**Why one socket?**
The receiver only accepts packets from the first sender's IP and port.
One socket keeps the same source port for the whole transfer.

**What sequence does FIN use?**
The number after the last DATA. Empty file: FIN 1. 256 KiB file: FIN 513.

**What was your field-trial change?**
Before, the sender always set aside 256 KiB of memory for the file.
After, it checks the file size first and uses only what it needs.
Result: about 260 KiB less memory, same speed.

**Explain a fault trace.** (Use test 8 in `evidence/FAULT_TRACES.md`.)
The ACK for DATA 1 was dropped. After 500 ms the sender resent DATA 1.
The receiver saw it was a duplicate (sequence = expected − 1), did not
save it again, and just resent ACK 1. Then FIN and FIN_ACK finished it.

**How did you test with the reference programs?**
Our sender with the course receiver, and the course sender with our
receiver — all 18 tests each way. All 54 runs passed.

## Part 4 — Questions they may ask Joshua (the receiver)

- **How does CRC-32 work here?** It is computed over header bytes 0–15 and
  the payload, with zlib. If it does not match, the packet is dropped.
- **How are duplicates handled?** DATA with sequence `expected − 1` is
  re-ACKed but not written again.
- **Why a temporary file?** So a failed transfer never leaves a finished
  output file. It is renamed only after a valid FIN.
- **When is FIN accepted?** Only if its sequence is the expected one and
  all advertised bytes have arrived. An early FIN is ignored.
- **Timers?** No timer before HELLO. 15 s of silence → give up and delete
  the temp file. After FIN, wait 6 s for repeated FINs.
- **Which packets are accepted?** Only from the IP, port and Session ID of
  the first valid HELLO.

## Part 5 — If something goes wrong in the demo

- Do **not** change the code.
- Read the sender log: it shows every send, ACK and timeout.
- Explain what you see, e.g. "no ACK 0, so the receiver was not running or
  the address was wrong."
