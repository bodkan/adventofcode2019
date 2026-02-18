#!/bin/bash

echo -e "Day 01\n======"
./01_1.awk data/01.txt
./01_2.awk data/01.txt
echo

echo -e "Day 02\n======"
./02_1.awk data/02.txt
./02_2.awk data/02.txt
echo

echo -e "Day 03\n======"
./03_12.awk data/03.txt
echo

echo -e "Day 04\n======"
./04_12.awk data/04.txt
echo

echo -e "Day 05\n======"
./05_12.awk data/05.txt
echo

echo -e "Day 06\n======"
./06_1.awk data/06.txt
./06_2.awk data/06.txt
echo

echo -e "Day 07\n======"
./07_1.awk data/07.txt
./07_2.awk data/07.txt
echo

echo -e "Day 08\n======"
./08_1.awk -v W=25 -v H=6 data/08.txt
./08_2.awk -v W=25 -v H=6 data/08.txt
echo
