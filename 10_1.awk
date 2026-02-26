#! /usr/bin/awk -f

function min(a, b) {
    return a < b ? a : b
}

function max(a, b) {
    return a > b ? a : b
}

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

function look_around(map, x, y, ___, i, j) {
    for (i = 0; i < N; i++) {
        delete done
        look_towards(map, x, y, i,     0,     "top", done) # top
        delete done
        look_towards(map, x, y, i,     N - 1, "bottom", done) # bottom
        delete done
        look_towards(map, x, y, 0,     i,     "left", done) # left
        delete done
        look_towards(map, x, y, N - 1, i,     "right", done) # right
    }
}

function look_towards(map, x1, y1, x2, y2, done, ___, dx, dy, step, i, n) {
    if (DEBUG) printf("===\nLooking from (%d,%d) towards (%d,%d):\n", x1, y1, x2, y2)

    # avoid duplicate processing
    if (done[x1, y1, x2, y2]) {
        if (DEBUG) print "Already passed through this line..."
        return
    } else {
        done[x1, y1, x2, y2] = 1
    }

    if (x1 == x2 && y1 == y2) {
        print "Skipping the starting point itself..."
        return
    }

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

    for (i = 1; i <= step; i++) {
        # increment first in order to avoid counting the starting asteroid
        x = x1 + i * dx
        y = y1 + i * dy

        if (is_integer(x) && is_integer(y)) {
            if (map[x, y] == "#") {
                if (DEBUG) print x, y, "HIT", n
                return 1
            } else {
                if (DEBUG) print x, y, "NO HIT"
            }
        }
    }

    return 0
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

#    traverse_all(map, coords, counts)

#   print_line(coords, counts, 0, 0, 4, 4)
#   print_line(coords, counts, 0, 4, 4, 0)
#   print_line(coords, counts, 0, 2, 4, 2)
#   print_line(coords, counts, 4, 4, 4, 4)
#   print_line(coords, counts, 0, 0, 0, 0)

#   print "==="

#   cast_ray(4, 3, 4, 0, ray)
#   print_line(coords, counts, ray["x1"], ray["y1"], ray["x2"], ray["y2"])
#   print_line(coords, counts, ray["x2"], ray["y2"], ray["x1"], ray["y1"])
    print look_around(map, 1, 2, done)
    #for (xyz in done) print xyz
}
