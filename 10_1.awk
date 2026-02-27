#! /usr/bin/awk -f

BEGIN {
    FS = ""
}

function print_map(map, ___, i, j) {
    # print column numbers first
    printf("  ")
    for (i = 0; i < NR; i++) printf("%d", i % NR)
    printf("\n +")
    for (i = 0; i < NR; i++) printf("-", i % NR)
    print ""

    for (j = 0; j < NR; j++) {
        # print the current row number
        printf("%d|", j)

        # then print the contents of that row
        for (i = 0; i < NR; i++) {
            printf("%s", map[i, j])
        }

        print ""
    }
}

# Find the maximum number of visible asteroids across all candidates
function find_optimal(counts) {
    for (i = 0; i < NR; i++) {
        for (j = 0; j < NR; j++) {
            if (counts[i, j] > maximum) {
                maximum = counts[i, j]
            }
        }
    }
    return maximum
}

# Count asteroids reachable from all possible candidate asteroids
function count_all(map, counts, ___, i, j) {
    for (i = 0; i < NR; i++) {
        for (j = 0; j < NR; j++) {
            if (map[i, j] == "#") {
                counts[i, j] = count_one(map, i, j)
            }
        }
    }
}

# Count asteroids visible unobstructed from a given asteroid
function count_one(map, x, y, ___, i, j, angles, alpha) {
    for (i = 0; i < NR; i++) {
        for (j = 0; j < NR; j++) {
            if (x == i && y == j) continue
            if (map[i, j] == "#") {
                alpha = atan2(y - j, x - i)
                angles[alpha] += 1
            }
        }
    }
    return length(angles)
}

{
    for (i = 0; i < NF; i++) {
        map[i, NR - 1] = $(i + 1)
    }
}

END {
    count_all(map, counts)
    print "Part 1:", find_optimal(counts)
}
