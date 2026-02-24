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


# Compute the line between two given points (using a DDA integer-based
# algorithm modified to handle non-diagonal lines) and collect the number
# and coordinates of asteroids intersected by it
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

# Traverse the asteroid map in all directions, collecting asteroids
# intersected by each line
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

function max(a, b) {
    return (a > b) ? a : b
}

function min(a, b) {
    return (a < b) ? a : b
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

#   traverse_all(map, coords, counts)

#   print "==="

#   print_line(coords, counts, 0, 0, 4, 4)
#   print_line(coords, counts, 0, 4, 4, 0)
#   print_line(coords, counts, 0, 2, 4, 2)
#   print_line(coords, counts, 4, 4, 4, 4)
#   print_line(coords, counts, 0, 0, 0, 0)

#   print "==="

    cast_ray(3, 4, 1, 2)
    print "==="
    cast_ray(1, 2, 3, 4)
    print "==="
    cast_ray(2, 2, 1, 0)
    print "==="
    cast_ray(1, 3, 4, 3)
    print "==="
    cast_ray(0, 0, 0, 0)
    print "==="
    cast_ray(2, 2, 0, 4)
    print "==="
    cast_ray(2, 2, 4, 4)
    print "==="
}
