#!/bin/bash

for f in solution_*.py; do
    uv run python3 $f
    echo "---"
done
