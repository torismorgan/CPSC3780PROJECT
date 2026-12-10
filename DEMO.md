# Demo steps

## Before the marker

1. Open terminal: **Ctrl + Alt + T**

2. Check image:
```
docker image inspect fielddrop-course:1.0 > /dev/null && echo "image ready"
```
If no `image ready`:
```
cd ~/dockerimg && docker build -t fielddrop-course:1.0 -f Dockerfile .
```

3. In **Files**: make folder `demo` in Home. Copy both ZIPs into it. Right-click each → **Extract Here**.

4. Stage code:
```
cd ~/demo/FieldDrop_Student_Starter/FieldDrop_Student_Starter
```
```
sh kathara/stage_submission.sh ~/demo/FieldDrop_Group03
```

5. Start lab:
```
cd kathara && kathara lclean && kathara lstart --shared
```

6. In **pc1** and **pc2**:
```
cd /shared/fielddrop && make clean && make
```

7. In **pc1**:
```
ping -c 3 10.0.0.2
```

**STOP. Wait for marker.**

## With the marker

8. **pc2** (first):
```
./fielddrop-recv /tmp/OUT 43000; echo $?
```

9. **pc1**:
```
./fielddrop-send /tmp/IN 10.0.0.2 43000; echo $?
```

10. Wait 6 seconds.

11. **pc1**:
```
sha256sum /tmp/IN
```

12. **pc2**:
```
sha256sum /tmp/OUT
```

Both `0`, same hash = done.

## Finish
```
kathara lclean
```
