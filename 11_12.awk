#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    # map a 0/1 numeric output of the robot's IntCode program to
    # where it should turn given its current direction
    TURN["up",    0] = "left"
    TURN["left",  0] = "down"
    TURN["down",  0] = "right"
    TURN["right", 0] = "up"

    TURN["up",    1] = "right"
    TURN["right", 1] = "down"
    TURN["down",  1] = "left"
    TURN["left",  1] = "up"
}

function paint_hull(initial, hull, start, ___, x, y, dir, inputs, state, coord, xy) {
    # copy initial program memory and reset the painted hull
    copy_program(initial, program)
    delete hull

    x = 0
    y = 0
    hull[x "," y] = start
    dir = "up"

    for (;;) {
        # keep running the program until it produces a color to be painted
        while (!("output" in state) && !state["halted"]) {
            # the input is the color underneath the robot
            execute_program(program, hull[x "," y], state, "pause")
        }
        if (state["halted"]) break

        # paint the hull underneath
        hull[x "," y] = state["output"]
        delete state["output"]

        # keep running the program until it produces a direction to turn to
        while (!("output" in state) && !state["halted"]) {
            # the input is the color underneath the robot
            execute_program(program, hull[x "," y], state, "pause")
        }
        if (state["halted"] == 1) break

        # turn in the new direction and make a step
        dir = TURN[dir, state["output"]]
        delete state["output"]

        if      (dir == "up")    y += 1
        else if (dir == "right") x += 1
        else if (dir == "down")  y -= 1
        else if (dir == "left")  x -= 1

        # each (yet unpainted) spot on the hull is black by default
        if (!((x "," y) in hull)) hull[x "," y] = 0
    }
}

function print_code(hull) {
    # get the final dimensions of the whole array for printing
    for (coord in hull) {
        split(coord, xy, ",")
        if (xy[1] <= x1) x1 = xy[1]
        if (xy[1] >= x2) x2 = xy[1]
        if (xy[2] <= y1) y1 = xy[2]
        if (xy[2] >= y2) y2 = xy[2]
    }

    for (y = y2; y >= y1; y--) {
        for (x = x1; x <= x2; x++) {
            printf("%s", (hull[x "," y] == 1) ? "#" : " ")
        }
        print ""
    }
}

END {
    paint_hull(program, hull, 0)
    print "Part 1:", length(hull)

    paint_hull(program, hull, 1)
    print "Part 2:"
    print_code(hull)
}
