#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    read_program(program)

    TURN["up",    0] = "left"
    TURN["left",  0] = "down"
    TURN["down",  0] = "right"
    TURN["right", 0] = "up"

    TURN["up",    1] = "right"
    TURN["right", 1] = "down"
    TURN["down",  1] = "left"
    TURN["left",  1] = "up"
}

function paint_hull(initial, hull, start, dim, ___, x, y, dir, inputs, state) {
    # copy initial program memory and reset the painted hull
    copy_program(original, program)
    delete hull

    x = 0
    y = 0
    hull[x "," y] = start
    dir = "up"

    for (;;) {
        print "Current direction is", dir

        delete state["output"]
        while (!("output" in state) && state["halted"] != 1) {
            print "STEP 1"
            inputs[0] = hull[x "," y]
            execute_program(program, inputs, state, "pause")
        }

        hull[x "," y] = state["output"]
        printf("Painted (%d,%d) with %d\n", x, y, hull[x "," y])

        if (state["halted"] == 1) break

        delete state["output"]
        while (!("output" in state) && state["halted"] != 1) {
            print "STEP 2"
            delete state["output"]
            inputs[0] = hull[x "," y]
            execute_program(program, inputs, state, "pause")
        }

        dir = TURN[dir, state["output"]]
        if      (dir == "up")    y += 1
        else if (dir == "right") x += 1
        else if (dir == "down")  y -= 1
        else if (dir == "left")  x -= 1
        printf("Turned to %s (%d) and moved to (%d,%d)\n", dir, state["output"], x, y)

        if (state["halted"] == 1) break

        print "==="
    }
}

END {
    paint_hull(program, hull, 0)
    print "Part 1:", length(hull)
}
