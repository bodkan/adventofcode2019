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
data_path="data/full_${day}.txt"
example_path="data/example_${day}.txt"
script_path="solution_${day}.py"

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

if [ ! -f $script_path ]; then
    #sed "s/DAY <- NA/DAY <- ${day_number}/" solution_template.py > $script_path
    cp solution_template.py $script_path
    echo "Solution script saved as ${script_path}"
else
    echo "Script ${script_path} already present"
fi
