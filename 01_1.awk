#!/usr/bin/env awk -f

{
    total += int($0 / 3) - 2
}

END {
    print "Part 1:", total
}
