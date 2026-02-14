#!/bin/bash

if [ $# -ne 1 ]; then
    echo "Day number must be provided as a command-line argument"
    exit
fi

if [ ! -f SESSION ]; then
    echo "Missing SESSION file with the Advent of Code session cookie"
    exit
fi

year=2019
day_number=$1

printf -v day "%02d" $day_number
data_path="data/${day}_full.txt"
example_path="data/${day}_example.txt"
script_prefix="${day}"

echo "Fetching puzzle data for year ${year}, day ${day}..."
echo "---------------------------------------------"

mkdir -p data/
curl -s https://adventofcode.com/${year}/day/${day_number}/input --cookie "session=$(cat SESSION)" -o ${data_path}

if grep -Eq '404 Not Found|endpoint' $data_path; then
    echo "Data not found online!"
    rm $data_path
    exit 1
else
    echo "Full data saved in ${data_path}"
fi

vi ${example_path}
echo "Example data saved in ${example_path}"

echo "#! /usr/bin/awk -f" > ${script_prefix}_1.awk
echo "#! /usr/bin/awk -f" > ${script_prefix}_2.awk

chmod +x ${script_prefix}_1.awk
chmod +x ${script_prefix}_2.awk

