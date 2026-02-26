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

function print_line(coords, counts, x1, y1, x2, y2, ___, i, n) {
    printf("Printing line %d,%d-%d,%d:\n", x1, y1, x2, y2)

    n = counts[x1, y1, x2, y2] + 0

    if (n == 0) {
        print "NONE"
        return
    }

    for (i = 0; i < n; i++) {
        print coords[x1, y1, x2, y2, i, "x"], coords[x1, y1, x2, y2, i, "y"]
    }
}

function traverse_all(map, coords, counts, ___, i, j) {
    for (i = 0; i < N; i++) {
        for (j = 0; j < N; j++) {
            traverse_line(i, 0,     0,     j,     coords, counts, done) # top -> left
            traverse_line(i, 0,     j,     N - 1, coords, counts, done) # top -> bottom
            traverse_line(i, 0,     N - 1, j,     coords, counts, done) # top -> right

            traverse_line(0, i,     j,     N - 1, coords, counts, done) # left -> bottom
            traverse_line(0, i,     N - 1, j,     coords, counts, done) # left -> right

            traverse_line(i, N - 1, N - 1, j,     coords, counts, done) # bottom -> right
        }
    }
}

# Compute the line between two given points (using a DDA integer-based
# algorithm modified to handle non-diagonal lines) and collect the number
# and coordinates of asteroids intersected by it
function traverse_line(x1, y1, x2, y2, coords, counts, done, ___, dx, dy, step, i, n) {
    # avoid duplicate processing
    if (done[x1, y1, x2, y2]) {
        #if (DEBUG) printf("Skipping already visited line %d,%d-%d,%d...\n", x1, y1, x2, y2)
        return
    } else {
        done[x1, y1, x2, y2] = 1
    }

#    if (x1 == x2 && y1 == y2) {
#        printf("Skipping singular point %d,%d-%d,%d\n", x1, y1, x2, y2)
#        return
#    }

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

    #if (DEBUG) printf("===\nAsteroids along (%d,%d)-(%d,%d):\n", x1, y1, x2, y2)

    for (i = 0; i <= step; i++) {
        if (is_integer(x) && is_integer(y)) {
            if (map[x, y] == "#") {
                n = counts[x1, y1, x2, y2] + 0
                #if (DEBUG) print x, y, "HIT", n
                coords[x1, y1, x2, y2, n, "x"] = x
                coords[x1, y1, x2, y2, n, "y"] = y
                counts[x1, y1, x2, y2]++
            } else {
                #if (DEBUG) print x, y, "NO HIT"
            }
        }
        x += dx
        y += dy
    }
}

#function count_around(map, x, y, ___, i, n, visits) {
#    print "\nCounts for", x, y, "\n==="
#    print "Top boundary"
#    n = 0
#    for (i = 0; i < N; i++) {
#        n += traverse_line(x, y, i, 0, visits) # look towards upper boundary
#    }
#    printf("Top boundary count: %d\n", n)
#
#    print "Left boundary"
#    n = 0
#    for (i = 0; i < N; i++) {
#        n += traverse_line(x, y, 0, i, visits) # look towards left boundary
#    }
#    printf("Left boundary count: %d\n", n)
#
#    print "Bottom boundary"
#    n = 0
#    for (i = 0; i < N; i++) {
#        n += traverse_line(x, y, i, N - 1, visits) # look towards bottom boundary
#    }
#    printf("Bottom boundary count: %d\n", n)
#
#    print "Right boundary"
#    n = 0
#    for (i = 0; i < N; i++) {
#        n += traverse_line(x, y, N - 1, i, visits) # look towards bottom boundary
#    }
#    printf("Right boundary count: %d\n", n)
#}

#function scan_map(map, counts, ___, i, j) {
#    for (x = 0; x < N; x++) {
#        for (y = 0; y < N; y++) {
#            if (map[x, y] == "#") {
#                counts[x, y] = 1 + count_around(map, x, y)
#            }
#        }
#    }
#}

function cast_ray(x1, y1, x2, y2, intersect,
                  ___,
                  dx, dy, t1_x, t1_y, t2_x, t2_y,
                  tmin_x, tmin_y, tmax_x, tmax_y, tnear, tfar) {
    printf("===\nTracing ray from (%d,%d)->(%d,%d)\n", x1, y1, x2, y2)

    dx = x2 - x1; dy = y2 - y1

    if (dx == 0 && dy == 0) {
        intersect[0] = "NONE"
    } else if (dx == 0) {
        intersect["x1"] = x1
        intersect["y1"] = 0
        intersect["x2"] = x1
        intersect["y2"] = N - 1
    } else if (dy == 0) {
        intersect["x1"] = 0
        intersect["y1"] = y1
        intersect["x2"] = N - 1
        intersect["y2"] = y1
    } else {
        # compute where along the given line lies its intersection with the x and
        # y axis boundaries of the square map (separately for each axis)
        t1_x = (0 - x1) / dx;     t1_y = (0 - y1) / dy
        t2_x = (N - 1 - x1) / dx; t2_y = (N - 1 - y1) / dy

        # find absolute entry point along both x and y axes
        tmin_x = min(t1_x, t2_x)
        tmin_y = min(t1_y, t2_y)
        # find absolute exit point along both x and y axes
        tmax_x = max(t1_x, t2_x)
        tmax_y = max(t1_y, t2_y)

        # compute the latest time the line entered the boundary along all axes
        tnear = max(tmin_x, tmin_y)
        # compute the earliest time the line left the boundary along all axes
        tfar = min(tmax_x, tmax_y)

        # the line only intersects the map if it leaves only after it entered
        # (which will always be true in our case, but isn't generally true)
        if (tfar >= max(tnear, 0)) {
            intersect["x1"] = x1 + tnear * dx; intersect["y1"] = y1 + tnear * dy
            intersect["x2"] = x1 + tfar * dx;  intersect["y2"] = y1 + tfar * dy
        } else {
            intersect[0] = "NONE"
        }
    }

    if (intersect[0] == "NONE") {
        print "NO INTERSECT"
    } else {
        print "NEAR:", intersect["x1"], intersect["y1"]
        print "FAR:", intersect["x2"], intersect["y2"]
    }
}

function look_around(map, x, y, ___, i, j) {
    for (i = 0; i < N; i++) {
        delete done
        look_towards(map, x, y, i,     0,     done) # top
        delete done
        look_towards(map, x, y, i,     N - 1, done) # bottom
        delete done
        look_towards(map, x, y, 0,     i,     done) # left
        delete done
        look_towards(map, x, y, N - 1, i,     done) # right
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
