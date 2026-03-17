#!/usr/bin/env awk -f

{
    current = $0;
    while (current > 0) {
        current = int(current / 3) - 2
        if (current < 0) {
            break
        } else {
            total += current
        }
    }
}

END {
    print "Part 2:", total
}
