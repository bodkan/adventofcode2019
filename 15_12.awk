#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    # read the IntCode VM program for the robot
    read_program(program)

    MOVE["NORTH"] = 1
    MOVE["SOUTH"] = 2
    MOVE["WEST"] = 3
    MOVE["EAST"] = 4

    STATUS["WALL"]   = 0
    STATUS["EMPTY"]  = 1
    STATUS["TARGET"] = 2
    STATUS["OXYGEN"] = -1

    ELEMENT[WALL]   = "#"
    ELEMENT[EMPTY]  = "."
    ELEMENT[TARGET] = "T"
    ELEMENT[OXYGEN] = "O"
}

# Recursively explore the map using the robot until the oxygen system is found
function search(robot, map, best, current, pointer, x, y, ___, dir, r, s, i, x_, y_) {
    for (dir in MOVE) {
        # compute the next coordinate to potentially move to ...
        if      (dir == "NORTH") { x_ = x;     y_ = y + 1 }
        else if (dir == "SOUTH") { x_ = x;     y_ = y - 1 }
        else if (dir == "WEST")  { x_ = x - 1; y_ = y }
        else if (dir == "EAST")  { x_ = x + 1; y_ = y }

        # ... but only move to that coordinate if it hasn't been already reached
        if ((x_ ":" y_ ":" "n") in map && map[x_ ":" y_ ":" "n"] <= current) continue

        # initialize the robot's program and IntCode VM state for the next step
        delete r; delete s; delete i
        copy_program(robot, r)
        s["pointer"] = pointer
        i[0] = MOVE[dir]

        execute_program(r, i, s, "pause")
        status = s["output"]

        map[x_ ":" y_ ":" "element"] = status
        map[x_ ":" y_ ":" "n"] = current

        if      (status == STATUS["WALL"])   { continue }
        else if (status == STATUS["TARGET"]) { return current }
        else if (status == STATUS["EMPTY"])  {
            result = search(r, map, best, current + 1, s["pointer"], x_, y_)
            if (result < best) best = result
        }
    }

    return best
}

# Starting from the oxygen tank, fill the entire space with oxygen
function flood_fill(map,
                    ___,
                    minutes,
                    queue, updated,
                    coord, xy, x, y, north, south, west, east) {

    # first detemine the location of the oxygen tank
    for (coord in map) {
        if (coord ~ /element/ && map[coord] == STATUS["TARGET"]) {
            queue[coord] = coord
            map[coord] = STATUS["OXYGEN"]
            break
        }
    }

    # then fill the spaces of the map with oxygen using a flood-fill algorithm,
    # utilizing a queue for each successive "layer" of the flood fill
    for (;;) {
        for (coord in queue) {
            # fill the current space with oxygen
            map[coord] = STATUS["OXYGEN"]

            # extract the coordinates of the current space
            split(coord, xy, ":"); x = xy[1]; y = xy[2]

            # add neighboring spaces to the queue ...
            north = x     ":" y + 1 ":" "element"
            south = x     ":" y - 1 ":" "element"
            west  = x - 1 ":" y     ":" "element"
            east  = x + 1 ":" y     ":" "element"

            # ... but only if they are empty
            if (map[north] == STATUS["EMPTY"]) update[north] = north
            if (map[south] == STATUS["EMPTY"]) update[south] = south
            if (map[west]  == STATUS["EMPTY"]) update[west]  = west
            if (map[east]  == STATUS["EMPTY"]) update[east]  = east
        }

        # update queue with the next round of spaces to explore
        delete queue; for (coord in update) queue[coord] = coord; delete update

        if (length(queue) == 0) break
        minutes++

    }

    return minutes
}

# Drawing helper function
function draw_map(map, i, j, ___, coord, dim, xy, x, y, char) {
    # get the dimensions of the map explored during recursive search
    for (coord in map) {
        if (coord ~ /element/) {
            split(coord, xy, ":")
            if (xy[1] <= dim["x1"]) dim["x1"] = xy[1]
            if (xy[1] >= dim["x2"]) dim["x2"] = xy[1]
            if (xy[2] <= dim["y1"]) dim["y1"] = xy[2]
            if (xy[2] >= dim["y2"]) dim["y2"] = xy[2]
        }
    }

    print ""
    for (y = dim["y2"]; y >= dim["y1"]; y--) {
        for (x = dim["x1"]; x <= dim["x2"]; x++) {
            if (i != "" && j != "" && x == i && y == j) {
                char = "R"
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

END {
    # start the robot from an empty square at the (0, 0) coordinate
    map[0 ":" 0 ":" "element"] = EMPTY
    map[0 ":" 0 ":" "steps"] = 0

    # explore the entire map, searching for the oxygen system
    steps = search(program, map, "INF", 1, 0, 0, 0)
    print "Part 1:", steps

    # time how long does it take to fill the whole map with oxygen
    minutes = flood_fill(map)
    print "Part 2:", minutes
}
