#!/bin/bash

day="01"
echo -e "Day ${day}\n===="
echo "Part 1:"
./${day}_1.awk data/${day}_full.txt
echo "Part 2:"
./${day}_2.awk data/${day}_full.txt
echo

day="02"
echo -e "Day ${day}\n===="
echo "Part 1:"
./${day}_1.awk data/${day}_full.txt
echo "Part 2:"
./${day}_2.awk data/${day}_full.txt
echo

day="03"
echo -e "Day ${day}\n===="
echo "Part 1:"
./${day}_12.awk part1 data/${day}_full.txt
echo "Part 2:"
./${day}_12.awk part2 data/${day}_full.txt
echo

day="04"
echo -e "Day ${day}\n===="
./${day}_12.awk data/${day}_full.txt
echo
