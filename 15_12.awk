#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    MOVE["NORTH"] = 1
    MOVE["SOUTH"] = 2
    MOVE["WEST"] = 3
    MOVE["EAST"] = 4

    WALL   = 0
    EMPTY  = 1
    TARGET = 2

    ELEMENT[WALL]   = "#"
    ELEMENT[EMPTY]  = "."
    ELEMENT[TARGET] = "o"
}

function draw_map(map, i, j, ___, coord, dim, xy, x, y, char) {
    # get the dimensions of the map explored during recursive search
    for (coord in map) {
        split(coord, xy, ":")
        if (xy[1] <= dim["x1"]) dim["x1"] = xy[1]
        if (xy[1] >= dim["x2"]) dim["x2"] = xy[1]
        if (xy[2] <= dim["y1"]) dim["y1"] = xy[2]
        if (xy[2] >= dim["y2"]) dim["y2"] = xy[2]
    }

    print ""
    for (y = dim["y2"]; y >= dim["y1"]; y--) {
        for (x = dim["x1"]; x <= dim["x2"]; x++) {
            if (x == i && y == j) {
                char = "R"
            } else if (x == 0 && y == 0) {
                char = "S"
            } else if ((x  ":" y ":" "element") in map) {
                char = ELEMENT[map[x ":" y ":" "element"]]
            } else {
                char = " "
            }
            printf("%s", char)
        }
        print ""
    }
    print ""
}

# Recursively (and exhaustingly) explore the map using the robot until
# the oxygen system is found
function search(robot, map, best, current, pointer, x, y, ___, dir, r, s, i, x_, y_) {
    for (dir in MOVE) {
        # compute the next coordinate to potentially move to ...
        if      (dir == "NORTH") { x_ = x;     y_ = y + 1 }
        else if (dir == "SOUTH") { x_ = x;     y_ = y - 1 }
        else if (dir == "WEST")  { x_ = x - 1; y_ = y }
        else if (dir == "EAST")  { x_ = x + 1; y_ = y }

        # ... but only move to that coordinate if it hasn't been already reached
        if ((x_ ":" y_ ":" "n") in map && map[x_ ":" y_ ":" "n"] <= current) continue

        # initialize the robot's program for the next step
        delete r; delete s; delete i
        copy_program(robot, r)
        s["pointer"] = pointer
        i[0] = MOVE[dir]

        execute_program(r, i, s, "pause")
        status = s["output"]

        map[x_ ":" y_ ":" "element"] = status
        map[x_ ":" y_ ":" "n"] = current

        if      (status == WALL)   { continue }
        else if (status == TARGET) { return current }
        else if (status == EMPTY)  {
            result = search(r, map, best, current + 1, s["pointer"], x_, y_)
            if (result < best) best = result
        }
    }

    return best
}

END {
    # start the robot from an empty square at the (0, 0) coordinate
    map[0 ":" 0 ":" "element"] = EMPTY
    map[0 ":" 0 ":" "steps"] = 0

    steps = search(program, map, "INF", 1, 0, 0, 0)
    print "Part 1:", steps
    draw_map(map)
}
