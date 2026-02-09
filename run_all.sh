#!/bin/bash

for day in $(seq -f '%02g' 1 2); do
    echo "Day ${day}"

    echo "==="

    part1=${day}_1.awk
    if [[ -f $part1 ]]; then
        echo "Part 1:"
        awk -f $part1 < data/${day}_full.txt
    fi

    echo

    part2=${day}_2.awk
    if [[ -f $part2 ]]; then
        echo "Part 2:"
        awk -f $part2 < data/${day}_full.txt
    fi

    echo
done
