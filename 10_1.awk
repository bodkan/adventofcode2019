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

# Compute the line between two given points (using a DDA integer-based
# algorithm modified to handle non-diagonal lines) and collect the number
# and coordinates of asteroids intersected by it
function traverse_line(x1, y1, x2, y2, visits, ___, dx, dy, step, i, n, line) {
    if (x1 == x2 && y1 == y2) return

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

    n = 0
    for (i = 0; i < step; i++) {
        # increment first to avoid counting the starting asteroid
        x += dx
        y += dy
        # if we already visited a coordinate along this line, we can
        # safely discard the rest of it
        if ((x "," y) in visits) {
            if (DEBUG) print x, y, "SKIPPING ALREADY VISITED"
            break
        } else {
            line[x "," y] = 1
        }

        if (is_integer(x) && is_integer(y)) {
            if (map[x, y] == "#") {
                if (DEBUG) print x, y, "HIT"
                n += 1
            } else {
                if (DEBUG) print x, y, "NO HIT"
            }
        }
    }
    if (DEBUG) printf("Total hits: %d\n", n)

    if (n > 0) {
        for (i in line) visits[i] = 1
        return 1
    } else {
        return 0
    }
}

function count_around(map, x, y, ___, i, n, visits) {
    print "\nCounts for", x, y, "\n==="
    print "Top boundary"
    n = 0
    for (i = 0; i < N; i++) {
        n += traverse_line(x, y, i, 0, visits) # look towards upper boundary
    }
    printf("Top boundary count: %d\n", n)

    print "Left boundary"
    n = 0
    for (i = 0; i < N; i++) {
        n += traverse_line(x, y, 0, i, visits) # look towards left boundary
    }
    printf("Left boundary count: %d\n", n)

    print "Bottom boundary"
    n = 0
    for (i = 0; i < N; i++) {
        n += traverse_line(x, y, i, N - 1, visits) # look towards bottom boundary
    }
    printf("Bottom boundary count: %d\n", n)

    print "Right boundary"
    n = 0
    for (i = 0; i < N; i++) {
        n += traverse_line(x, y, N - 1, i, visits) # look towards bottom boundary
    }
    printf("Right boundary count: %d\n", n)
}

function scan_map(map, counts, ___, i, j) {
    for (x = 0; x < N; x++) {
        for (y = 0; y < N; y++) {
            if (map[x, y] == "#") {
                counts[x, y] = 1 + count_around(map, x, y)
            }
        }
    }
}

function min(a, b) {
    return a < b ? a : b
}

function max(a, b) {
    return a > b ? a : b
}

function cast_ray(x1, y1, x2, y2, intersect,
                  ___,
                  dx, dy, t1_x, t1_y, t2_x, t2_y,
                  tmin_x, tmin_y, tmax_x, tmax_y, tnear, tfar) {
    printf("Tracing ray from (%d,%d)->(%d,%d)\n", x1, y1, x2, y2)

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
#   count_around(map, 3, 4)

#   traverse_all(map, coords, counts)

#   print "==="

#   print_line(coords, counts, 0, 0, 4, 4)
#   print_line(coords, counts, 0, 4, 4, 0)
#   print_line(coords, counts, 0, 2, 4, 2)
#   print_line(coords, counts, 4, 4, 4, 4)
#   print_line(coords, counts, 0, 0, 0, 0)

#   print "==="

    # FIND ENDPOINTS OF A RAY CAST FROM AN ASTEROID IN BOTH DIRECTIONS
    # (WELL, ONE DIRECTION, ACTUALLY)
    cast_ray(3, 2, 2, 2, ray)
    # THEN TRAVERSE THAT LINE AND COUNT ASTEROIDS ON IT
    traverse_line(ray["x1"], ray["y1"], ray["x2"], ray["y2"])
    # I ACTUALLY WANT TO FIND IF THERE'S AT LEAST ONE ASTEROID EITHER WAY?
}
