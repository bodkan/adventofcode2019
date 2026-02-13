#! /usr/bin/awk -f

BEGIN {
    if (ARGC != 3 || (ARGV[1] != "part1" && ARGV[1] != "part2")) {
        print "Please indicate 'part1' or 'part2' as the second argument"
        exit -1
    }

    part = ARGV[1]
    delete ARGV[1]

    FS = ","
}

function abs(x) {
    return x < 0 ? -x : x
}

function shift_horizontal(step) {
    dir = substr(step, 1, 1)
    n = int(substr(step, 2))

    if (dir == "R")
        return n
    else if (dir == "L")
        return -n
    else
        return 0
}

function shift_vertical(step) {
    dir = substr(step, 1, 1)
    n = int(substr(step, 2))

    if (dir == "U")
        return n
    else if (dir == "D")
        return -n
    else
        return 0
}

function read_wire(wires, start_dir, wire_i, ___, i) {
    getline line < FILENAME
    split(line, steps, ",")

    for (i = 1; i <= NF; i++) {
        dir_now = (steps[i] ~ /R/ || steps [i] ~ /L/) ? "h" : "v"
        dir_next = (steps[i] ~ /R/ || steps [i] ~ /L/) ? "v" : "h"

        # if a wire starts with a horizontal direction, then the "previous"
        # segment (if it existed) would be vertical, and vice versa
        if (i == 1) {
            start_dir[wire_i] = dir_next
            wires[wire_i, 0, dir_next, "x"] = 0
            wires[wire_i, 0, dir_next, "y"] = 0
        }

        wires[wire_i, i, dir_now, "x"] = \
             wires[wire_i, i - 1, dir_next, "x"] + shift_horizontal(steps[i])
        wires[wire_i, i, dir_now, "y"] = \
             wires[wire_i, i - 1, dir_next, "y"] + shift_vertical(steps[i])
    }
}

function switch_direction(dir) {
    return dir == "h" ? "v" : "h"
}

function print_wire(wires, start_dir, wire_i, ___, i) {
    print "Wire #" wire_i ":"
    dir = start_dir[wire_i]
    for (i = 0; i <= NF; i++) {
        printf("%d (%d, %d) [dir %s]\n",
               i,
               wires[wire_i, i, dir, "x"],
               wires[wire_i, i, dir, "y"],
               dir)
        dir = switch_direction(dir)
    }
}

function detect_cross(crosses, dir1, ax, ay, bx, by, dir2, cx, cy, dx, dy) {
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

#   printf("(%d,%d)-(%d,%d) VS ", h1x, h1y, h2x, h2y)
#   printf("(%d,%d)-(%d,%d)\n", v1x, v1y, v2x, v2y)

    # finally, detect if the horizontal and vertical segments cross
    if (h1x <= v1x && v1x <= h2x && v1y <= h1y && h1y <= v2y) {
        # skip crosses at the origin
        if (v1x == 0 && h1y == 0) return

        printf("Found cross at (%d,%d)!\n",v1x, h1y)

        next_i = (length(crosses) / 2) + 1
        crosses[next_i, "x"] = v1x
        crosses[next_i, "y"] = h1y
    }
}

function detect_crosses(wires, start_dir) {
    # for each segment of wire #1 ...
    curr_dir1 = start_dir[1]
    for (i = 0; i < NF; i++) {
        next_dir1 = switch_direction(curr_dir1)
        ax = wires[1, i,     curr_dir1, "x"]
        ay = wires[1, i,     curr_dir1, "y"]
        bx = wires[1, i + 1, next_dir1, "x"]
        by = wires[1, i + 1, next_dir1, "y"]

        # ... go over all segments of wire #2 ...
        curr_dir2 = start_dir[2]
        for (j = 0; j < NF; j++) {
            next_dir2 = switch_direction(curr_dir2)
            cx = wires[2, j,     curr_dir2, "x"]
            cy = wires[2, j,     curr_dir2, "y"]
            dx = wires[2, j + 1, next_dir2, "x"]
            dy = wires[2, j + 1, next_dir2, "y"]
            #printf(" (%d,%d)-(%d,%d)\n", cx, cy, dx, dy)

            # ... and check if the two segments cross
            detect_cross(crosses,
                         next_dir1, ax, ay, bx, by,
                         next_dir2, cx, cy, dx, dy)

            curr_dir2 = next_dir2
        }

        curr_dir1 = next_dir1
    }
}

function find_closest(crossings, ___, i, x, y) {
    closest["x"] = "INF"
    closest["y"] = "INF"

    for (i = 1; i <= length(crosses) / 2; i++) {
        x = abs(crosses[i, "x"])
        y = abs(crosses[i, "y"])

        if (closest["x"] + closest["y"] > x + y) {
            closest["x"] = x
            closest["y"] = y
        }

#       printf("(%d,%d)\n", crosses[i, "x"], crosses[i, "y"])
    }
}

END {
    read_wire(wires, start_dir, 1)
    print_wire(wires, start_dir, 1)

    read_wire(wires, start_dir, 2)
    print_wire(wires, start_dir, 2)

    detect_crosses(wires, start_dir)

    if (part == "part1") {
        find_closest(crosses, closest)
        print closest["x"] + closest["y"]
    }
}
