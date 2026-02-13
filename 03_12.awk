#! /usr/bin/awk -f

BEGIN {
    if (ARGC != 3 || (ARGV[1] != "part1" && ARGV[1] != "part2")) {
        print "Specify 'part1' or 'part2' as the second argument"
        exit -1
    }

    part = ARGV[1]
    delete ARGV[1]

    FS = ","
}

function abs(x) {
    return x < 0 ? -x : x
}

# Convert horizontal movement direction into the number of steps
function shift_horizontal(step, ___, dir, n) {
    dir = substr(step, 1, 1)
    n = int(substr(step, 2))

    if (dir == "R")
        return n
    else if (dir == "L")
        return -n
    else
        return 0
}

# Convert vertical movement direction into the number of steps
function shift_vertical(step, ___, dir, n) {
    dir = substr(step, 1, 1)
    n = int(substr(step, 2))

    if (dir == "U")
        return n
    else if (dir == "D")
        return -n
    else
        return 0
}

function read_wire(wires, start_dirs, wire_i, ___, i, steps) {
    getline < FILENAME
    split($0, steps, ",")

    for (i = 1; i <= NF; i++) {
        dir_now = (steps[i] ~ /R/ || steps [i] ~ /L/) ? "h" : "v"
        dir_next = (steps[i] ~ /R/ || steps [i] ~ /L/) ? "v" : "h"

        # if a wire starts with a horizontal direction, then the "previous"
        # segment (if it existed) would be vertical, and vice versa
        if (i == 1) {
            start_dirs[wire_i] = dir_next
            wires[wire_i, 0, dir_next, "x"] = 0
            wires[wire_i, 0, dir_next, "y"] = 0
        }

        wires[wire_i, i, dir_now, "x"] = \
             wires[wire_i, i - 1, dir_next, "x"] + shift_horizontal(steps[i])
        wires[wire_i, i, dir_now, "y"] = \
             wires[wire_i, i - 1, dir_next, "y"] + shift_vertical(steps[i])
    }
}

# Helper function for iterating along the wire paths
function switch_direction(dir) {
    return dir == "h" ? "v" : "h"
}

function detect_cross(crosses, dir1, ax, ay, bx, by, dir2, cx, cy, dx, dy, ___, cross_i) {
    # assign values of h and v variables based on the orientation of both segments
    if (dir1 == "h" && dir2 == "v") {
        h1x = ax; h1y = ay; h2x = bx; h2y = by
        v1x = cx; v1y = cy; v2x = dx; v2y = dy
    } else if (dir1 == "v" && dir2 == "h") {
        h1x = cx; h1y = cy; h2x = dx; h2y = dy
        v1x = ax; v1y = ay; v2x = bx; v2y = by
    } else {
        # to parallel lines can never cross
        return
    }
    
    # make the horizontal segment go left-right
    if (h1x > h2x) {
        # flip x coordinates between both points
        tmp = h2x; h2x = h1x; h1x = tmp
    }
    # make the vertical segment go down-up
    if (v1y > v2y) {
        tmp = v2y; v2y = v1y; v1y = tmp
    }

    # finally, detect if the horizontal and vertical segments cross
    if (h1x <= v1x && v1x <= h2x && v1y <= h1y && h1y <= v2y) {
        # skip crosses at the origin
        if (v1x == 0 && h1y == 0) {
            return
        }

        cross_i = (length(crosses) / 2) + 1
        crosses[cross_i, "x"] = v1x
        crosses[cross_i, "y"] = h1y
    }
}

function detect_crosses(crosses, wires, start_dirs,
                        ___, i, j, curr_dir1, curr_dir2, next_dir1, next_dir2) {
    # for each segment of wire #1 ...
    curr_dir1 = start_dirs[1]
    for (i = 0; i < NF; i++) {
        next_dir1 = switch_direction(curr_dir1)
        ax = wires[1, i,     curr_dir1, "x"]
        ay = wires[1, i,     curr_dir1, "y"]
        bx = wires[1, i + 1, next_dir1, "x"]
        by = wires[1, i + 1, next_dir1, "y"]

        # ... go over all segments of wire #2 ...
        curr_dir2 = start_dirs[2]
        for (j = 0; j < NF; j++) {
            next_dir2 = switch_direction(curr_dir2)
            cx = wires[2, j,     curr_dir2, "x"]
            cy = wires[2, j,     curr_dir2, "y"]
            dx = wires[2, j + 1, next_dir2, "x"]
            dy = wires[2, j + 1, next_dir2, "y"]

            # ... and check if the two segments cross
            detect_cross(crosses,
                         next_dir1, ax, ay, bx, by,
                         next_dir2, cx, cy, dx, dy)

            curr_dir2 = next_dir2
        }

        curr_dir1 = next_dir1
    }
}

# Compute solution to Part 1
function find_closest(closest, crosses, ___, i, x, y) {
    closest = "INF"

    for (i = 1; i <= length(crosses) / 2; i++) {
        x = abs(crosses[i, "x"])
        y = abs(crosses[i, "y"])

        if (closest > x + y) {
            closest = x + y
        }
    }

    return closest
}

function count_steps(crosses, cross_i, wires, wire_i, start_dirs,
                     ___, crossx, crossy, curr_dir, next_dir, i, ax, ay, bx, by, 
                     segment_len, diff, total) {
    crossx = crosses[cross_i, "x"]
    crossy = crosses[cross_i, "y"]

    curr_dir = start_dirs[wire_i]
    for (i = 0; i < NF; i++) {
        next_dir = switch_direction(curr_dir)

        ax = wires[wire_i, i,     curr_dir, "x"]
        ay = wires[wire_i, i,     curr_dir, "y"]
        bx = wires[wire_i, i + 1, next_dir, "x"]
        by = wires[wire_i, i + 1, next_dir, "y"]

        segment_len = abs(ax - bx) + abs(ay - by)

        # left-right segment crosses
        if      (crossy == ay && ay == by && ax <= crossx && crossx <= bx) {
            diff = abs(bx - crossx)
        }
        # right-left segment crosses
        else if (crossy == ay && ay == by && bx <= crossx && crossx <= ax) {
            diff = abs(bx - crossx)
        }
        # down-top segment crosses
        else if (crossx == ax && ax == bx && ay <= crossy && crossy <= by) {
            diff = abs(by - crossy)
        }
        # top-down segment crosses
        else if (crossx == ax && ax == bx && by <= crossy && crossy <= ay) {
            diff = abs(by - crossy)
        }
        # segment doesn't cross
        else {
            diff = 0
        }

        total += segment_len - diff

        if (diff > 0) {
            break
        }

        curr_dir = next_dir
    }

    return total
}

# Compute solution to Part 2
function find_shortest(crosses, wires, start_dirs, ___, cross_i, s1, s2, min_steps) {
    min_steps = "INF"
    for (cross_i = 1; cross_i <= length(crosses) / 2; cross_i++) {
        s1 = count_steps(crosses, cross_i, wires, 1, start_dirs)
        s2 = count_steps(crosses, cross_i, wires, 2, start_dirs)
        if (min_steps > s1 + s2) {
            min_steps = s1 + s2
        }
    }
    return min_steps
}

function print_wire(wires, start_dirs, wire_i, ___, i, dir) {
    dir = start_dirs[wire_i]
    for (i = 0; i <= NF; i++) {
        printf("%d (%d, %d) [dir %s]\n",
               i,
               wires[wire_i, i, dir, "x"],
               wires[wire_i, i, dir, "y"],
               dir)
        dir = switch_direction(dir)
    }
}

END {
    read_wire(wires, start_dirs, 1)
    read_wire(wires, start_dirs, 2)

    detect_crosses(crosses, wires, start_dirs)

    if (part == "part1") {
        closest = find_closest(closest, crosses)
        print closest
    } else if (part == "part2") {
        shortest = find_shortest(crosses, wires, start_dirs)
        print shortest
    }
}
