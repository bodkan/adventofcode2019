#! /usr/bin/awk -f

function abs(i) {
    return (i >= 0) ? i : -i
}

function is_integer(i) {
    return i % 1 == 0
}

function print_map(map, ___, i, j) {
    # print column numbers first
    printf("  ")
    for (i = 0; i < N; i++) printf("%d", i % N)
    printf("\n +")
    for (i = 0; i < N; i++) printf("-", i % N)
    print ""

    for (j = 0; j < N; j++) {
        # print the current row number
        printf("%d|", j)

        # then print the contents of that row
        for (i = 0; i < N; i++) {
            printf("%s", map[i, j])
        }

        print ""
    }
}

function look_towards(map, xfrom, yfrom, xto, yto, reachable, visits, ___, dx, dy, step, i, hit) {
    if (DEBUG) printf("Looking from (%d,%d) to (%d,%d) ", xfrom, yfrom, xto, yto)

    if (xfrom == xto && yfrom == yto) {
        if (DEBUG) print "Skipping the starting point..."
        return
    }

    dx = xto - xfrom
    dy = yto - yfrom

    if (dx == 0 && dy > 0) {
        # vertical line
        step = abs(dy)
    } else if (dy == 0 && dx > 0) {
        # horizontal line
        step = abs(dx)
    } else if (dx == 0 && dy == 0) {
        # corners
        step = 0.001
    } else {
        # diagonals
        step = abs(dx) > abs(dy) ? abs(dx) : abs(dy)
    }

    dx = dx / step
    dy = dy / step
    x = xfrom
    y = yfrom

    # has an asteroid been already reached?
    hit = 0

    for (i = 1; i <= step; i++) {
        # increment first in order to avoid counting the starting asteroid
        x = xfrom + i * dx
        y = yfrom + i * dy

        if (is_integer(x) && is_integer(y)) {
            visits[x, y] = 1
            if (map[x, y] == "#") {
                if (DEBUG) printf("| HIT (%d,%d)%s", x, y, (hit) ? " [ignore]" : " ")

                if (!hit) {
                    reachable[x, y] = 1
                    hit = 1
                }
            } else {
                if (DEBUG) printf("| NO HIT (%d,%d) ", x, y)
            }
        }
    }

    if (DEBUG) print ""
}

# Count asteroids reachable from all possible candidate asteroids
function scan_all(map, counts, ___, i, j) {
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            counts[i, j] = map[i, j] == "#" ? look_around(map, i, j) : " "
        }
    }
}

# Count reachable asteroids visible from the asteroid at (x, y)
function look_around(map, x, y, ___, i, j, reachable, visits) {
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            if (map[i, j] == "#") {
                look_towards(map, x, y, i, j, reachable, visits)
            }
        }
    }
    return length(reachable)
}

function find_optimal(counts) {
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            if (counts[i, j] > maximum) {
                maximum = counts[i, j]
            }
        }
    }
    return maximum
}

BEGIN {
    FS = ""
}

{
    for (i = 0; i < NF; i++) {
        map[i, NR - 1] = $(i + 1)
    }
}

END {
    N = NR

    if (DEBUG) print_map(map)

    scan_all(map, counts)
    #print_map(counts)

    print "Part 1:", find_optimal(counts)
}
