#!/usr/bin/env awk -f

BEGIN {
    FS = "-"
}

{
    start = $1
    end = $2
}

function is_monotonic(pairs, ___, i) {
    for (i = 0; i < length(pairs) / 2; i++) {
        if (pairs[1, i] > pairs[2, i]) {
            return 0
        }
    }
    return 1
}

function has_any_double(pairs, ___, i) {
    for (i = 0; i < length(pairs) / 2; i++) {
        if (pairs[1, i] == pairs[2, i])
            return 1
    }
    return 0
}

function has_isolated_double(pairs, ___, counter, i, a, b, prev_a, prev_b) {
    for (i = 0; i < length(pairs) / 2; i++) {
        a = pairs[1, i]
        b = pairs[2, i]

        if (a == b) {
            if (prev_a == prev_b && a == prev_a) {
                delete counter[a, b]
            } else {
                counter[a, b] += 1
                prev_a = a
                prev_b = b
            }
        }
    }

    return length(counter) > 0
}

function generate_pairs(str, pairs, ___, i) {
    split(str, array, "")

    for (i = 1; i < length(str); i++) {
        pairs[1, i - 1] = array[i]
        pairs[2, i - 1] = array[i + 1]
    }
}

function print_pairs(pairs, ___, i) {
    for (i = 0; i < length(pairs) / 2; i++) {
        print i ":", pairs[1, i] "-" pairs[2, i]
    }
}

END {
    for (x = start; x <= end; x++) {
        generate_pairs(x, pairs)
        counter_part1 += is_monotonic(pairs) && has_any_double(pairs)
        counter_part2 += is_monotonic(pairs) && has_isolated_double(pairs)
    }

    printf("Part 1: %d\n", counter_part1)
    printf("Part 2: %d\n", counter_part2)
}
