# My demo steps

Do one step at a time. Tick it off, then go to the next.

---

## PART 1 — Before the marker comes

### Step 1. Open a terminal
Press **Ctrl + Alt + T**.

### Step 2. Check the Docker image is there
```
docker image inspect fielddrop-course:1.0 > /dev/null && echo "image ready"
```
- Says `image ready` → go to Step 4.
- Says an error → do Step 3.

### Step 3. Build the image (only if Step 2 failed)
```
mkdir -p ~/dockerimg && cd ~/dockerimg
```
```
printf 'FROM kathara/base@sha256:8a2e70ac8f51bb283b8549fd686f65f9a1ef4487fe2c81849cb74d301e61970b\nRUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends g++ make zlib1g-dev iproute2 iputils-ping coreutils zip ca-certificates && rm -rf /var/lib/apt/lists/*\n' > Dockerfile
```
```
docker build -t fielddrop-course:1.0 -f Dockerfile .
```

### Step 4. Make a fresh demo folder
In the **Files** app:
1. Delete the old `demo` folder in Home (if there is one).
2. Make a new folder in Home called `demo`.
3. Copy `FieldDrop_Group03_SUBMITTED.zip` and `FieldDrop_Student_Starter.zip` into `demo`.
4. Right-click each ZIP → **Extract Here**.

### Step 5. Copy my code into the lab
```
cd ~/demo/FieldDrop_Student_Starter/FieldDrop_Student_Starter
```
```
sh kathara/stage_submission.sh ~/demo/FieldDrop_Group03
```
Should say: `Staged submitted Makefile and source`.

### Step 6. Start the lab
```
cd kathara && kathara lstart --shared
```
Two small windows open: **pc1** and **pc2**.

### Step 7. Build — type in pc1, then in pc2
```
cd /shared/fielddrop && make clean && make
```

### Step 8. Check the network — type in pc1
```
ping -c 3 10.0.0.2
```
Look for `0% packet loss`.

### ✋ STOP. Wait for the marker.

---

## PART 2 — With the marker

The marker tells me the file names. Below, `IN` and `OUT` are their names.

### Step 9. pc2 — start the receiver FIRST
```
./fielddrop-recv /tmp/OUT 43000; echo $?
```

### Step 10. pc1 — start the sender
```
./fielddrop-send /tmp/IN 10.0.0.2 43000; echo $?
```
pc1 prints `0`.

### Step 11. Wait about 6 seconds
pc2 prints `0`.

### Step 12. pc1 — hash
```
sha256sum /tmp/IN
```

### Step 13. pc2 — hash
```
sha256sum /tmp/OUT
```

### ✅ Done when
- both printed `0`
- both hashes are the same

---

## To practise (I am the marker)

After Step 8, type in **pc1**:
```
head -c 50000 /dev/urandom > /tmp/IN
```
Then do Steps 9–13.

## When finished
In the main terminal:
```
kathara lclean
```

---

## If something goes wrong
- `image ... not available` → do Step 3, then `kathara lclean` and Step 6 again.
- `stage_submission.sh: No such file` → the folder is inside another folder. Run `find ~/demo -name stage_submission.sh`.
- `Staged files already exist` → start again from Step 4 with a fresh `demo` folder.
- Can't see pc1/pc2 windows → in the `kathara` folder type `kathara connect pc1` (and in another tab `kathara connect pc2`).
- Don't change the code. Read the log out loud and explain it.
