# Lab PC checklist (do this on a course Linux PC)

Tick each box as you go.

## 1. Set up (5 min)

- [ ] Open a terminal.
- [ ] Get the code:
  ```sh
  git clone https://github.com/torismorgan/CPSC3780PROJECT.git
  cd CPSC3780PROJECT
  ```
- [ ] Download from the course page (they are **not** on GitHub):
  `FieldDrop_Student_Starter.zip` and the course-tools ZIP that matches
  `uname -m` (`x86_64` or `arm64`). Save them in the folder **above** `CPSC3780PROJECT`.
- [ ] Unzip them side by side, outside the project:
  ```sh
  cd ..
  unzip FieldDrop_Student_Starter.zip
  unzip FieldDrop_Course_Tools_Linux_x86_64.zip    # use arm64 if uname -m says aarch64
  cd CPSC3780PROJECT
  ```
  You should now have `../FieldDrop_Student_Starter/` and `../FieldDrop_Course_Tools/`.

## 2. All 18 tests (about 10 min, it runs by itself)

- [ ] Run:
  ```sh
  sh tests/run_all.sh ../FieldDrop_Course_Tools
  ```
- [ ] At the end it prints `PASS: .. FAIL: ..`. Take a photo or copy it.

## 3. Field trial (about 2 min)

- [ ] Run:
  ```sh
  sh field-trial/run_trial.sh ../FieldDrop_Course_Tools
  ```

## 4. Kathará (10 min)

- [ ] Follow `evidence/KATHARA_STEPS.md`.
- [ ] Save everything you copied into `evidence/kathara/kathara-run.txt`.

## 5. Save it all to GitHub

- [ ] Run:
  ```sh
  git add evidence field-trial/results
  git commit -m "Lab results: tests, field trial, Kathara"
  git push
  ```

## 6. Tell Claude

- [ ] Say "lab results are pushed". (Group number 03 is already set.)
  Claude fills in the report, makes `report.pdf`, and builds the ZIP.
