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

    print ""
}

function print_line(coords, counts, x1, y1, x2, y2, ___, i, n) {
    printf("Asteroids along %d,%d-%d,%d:\n", x1, y1, x2, y2)

    n = counts[x1, y1, x2, y2] + 0

    if (n == 0) {
        print "NONE"
        return
    }

    for (i = 0; i < n; i++) {
        print coords[x1, y1, x2, y2, i, "x"], coords[x1, y1, x2, y2, i, "y"]
    }
}


# Compute the line between two given points using a DDA integer-based
# algorithm modified to handle non-diagonal lines
function traverse_line(x1, y1, x2, y2, coords, counts, ___, dx, dy, step, i) {
    # avoid duplicate processing
    if (done[x1, y1, x2, y2])
        return

    done[x1, y1, x2, y2] = 1

    dx = x2 - x1
    dy = y2 - y1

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
    x = x1
    y = y1

    if (DEBUG) printf("Asteroids along (%d,%d)-(%d,%d):\n", x1, y1, x2, y2)

    for (i = 0; i <= step; i++) {
        if (is_integer(x) && is_integer(y)) {
            if (map[x, y] == "#") {
                n = counts[x1, y1, x2, y2] + 0
                if (DEBUG) print x, y, "HIT", n
                coords[x1, y1, x2, y2, n, "x"] = x
                coords[x1, y1, x2, y2, n, "y"] = y
                counts[x1, y1, x2, y2]++
            } else {
                if (DEBUG) print x, y, "NO HIT"
            }
        }
        x += dx
        y += dy
    }
}

function traverse_all(map, coords, counts, ___, i, j) {
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            traverse_line(i, 0,     0,     j,     coords, counts, done) # top -> left edge
            traverse_line(i, 0,     j,     N - 1, coords, counts, done) # top -> bottom edge
            traverse_line(i, 0,     N - 1, j,     coords, counts, done) # top -> right edge

            traverse_line(0, i,     j,     N - 1, coords, counts, done) # left -> bottom edge
            traverse_line(0, i,     N - 1, j,     coords, counts, done) # left -> right edge

            traverse_line(i, N - 1, N - 1, j,     coords, counts, done) # bottom -> right edge
        }
    }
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

    print_map(map)

    traverse_all(map, coords, counts)

    print_line(coords, counts, 0, 0, 4, 4)
    print_line(coords, counts, 0, 4, 4, 0)
    print_line(coords, counts, 0, 2, 4, 2)
}
