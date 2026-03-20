#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    MOVE["north"] = 1
    MOVE["south"] = 2
    MOVE["west"]  = 3
    MOVE["east"]  = 4

    STATUS["wall"]   = 0
    STATUS["empty"]  = 1
    STATUS["target"] = 2

    CHAR[STATUS["wall"]]   = "#"
    CHAR[STATUS["empty"]]  = "."
    CHAR[STATUS["target"]] = "o"
}

function draw_map(map, i, j, ___, xy, x, y, dim) {
    # get the dimensions of the "game screen" array for printing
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
            if (x == i && y ==j) {
                char = "R"
            } else if ((x  ":" y) in map) {
                char = map[x ":" y]
            } else {
                char = " "
            }
            printf("%s", char)
        }
        print ""
    }
    print ""
}

function search(robot, map, steps, pointer, x, y, ___, dir, r, s, i, x_, y_) {
    printf("===\nCurrent coordinate: %d,%d\n", x, y)

    for (dir in MOVE) {
        printf("\nExploring direction: %s\n", dir)

        if      (dir == "north") { x_ = x;     y_ = y + 1 }
        else if (dir == "south") { x_ = x;     y_ = y - 1 }
        else if (dir == "west")  { x_ = x - 1; y_ = y }
        else if (dir == "east")  { x_ = x + 1; y_ = y }
        else { print "Invalid direction", dir; exit -1 }

        if ((x_ ":" y_) in map) {
            printf("Already visited %d,%d!\n", x_, y_)
            continue
        }

        # initialize robot's program for a new attempt
        delete r; delete s; delete i
        copy_program(robot, r)
        s["pointer"] = pointer
        i[0] = MOVE[dir]

        execute_program(r, i, s, "pause")

        map[x_ ":" y_] = CHAR[s["output"]]

        printf("New coordinate %d,%d containing %s (%d)\n",
           x_, y_, CHAR[s["output"]], s["output"])

        draw_map(map, x, y)

        if      (s["output"] == STATUS["wall"])   { print "Hit a wall!"; continue }
        else if (s["output"] == STATUS["target"]) { print "Found target!"; return steps }
        else if (s["output"] == STATUS["empty"]) {
            print "No target yet, moving on..."
            result = search(r, map, steps + 1, s["pointer"], x_, y_)
            if (result != "backtrack") {
                return result
            }
        } else {
            print "Invalid status", s["output"]
            exit -1
        }
    }

    return "backtrack"
}

END {
#   inputs[0] = MOVE["north"]
#   execute_program(program, inputs, status, "pause")
#   print status["output"]
#   print status["halted"]
    map[0 ":" 0] = "."
    result = search(program, map, 0, 0, 0, 0)
    print "Part 1:", result
}
