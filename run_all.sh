#!/bin/bash

day="01"
echo -e "Day ${day}\n=="
echo "Part 1:"
awk -f ${day}_1.awk < data/${day}_full.txt
echo "Part 2:"
awk -f ${day}_2.awk < data/${day}_full.txt
echo

day="02"
echo -e "Day ${day}\n=="
echo "Part 1:"
awk -f intcode.awk -f ${day}_1.awk < data/${day}_full.txt
echo "Part 2:"
awk -f intcode.awk -f ${day}_2.awk < data/${day}_full.txt
echo
