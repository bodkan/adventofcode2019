#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    read_program(program)

    TILE["empty"] = 0
    TILE["wall"] = 1
    TILE["block"] = 2
    TILE["paddle"] = 3
    TILE["ball"] = 4

    CHAR[TILE["empty"]]  = " "
    CHAR[TILE["wall"]]   = "█"
    CHAR[TILE["block"]]  = "#"
    CHAR[TILE["paddle"]] = "‾"
    CHAR[TILE["ball"]]   = "o"
}

function draw_screen(screen, ___, xy, x, y, dim) {
    # get the final dimensions of the whole array for printing
    for (coord in screen) {
        split(coord, xy, ":")
        if (xy[1] <= dim["x1"]) dim["x1"] = xy[1]
        if (xy[1] >= dim["x2"]) dim["x2"] = xy[1]
        if (xy[2] <= dim["y1"]) dim["y1"] = xy[2]
        if (xy[2] >= dim["y2"]) dim["y2"] = xy[2]
    }

    for (y = dim["y1"]; y <= dim["y2"]; y++) {
        for (x = dim["x1"]; x <= dim["x2"]; x++) {
            printf("%s", CHAR[screen[x ":" y]])
        }
        print ""
    }
}

END {
    # insert quarters into the IntCode slot machine!
    program[0] = 2

    # current score (and, when non-negative, a signal to start rendering)
    score = -1

    while (1) {
        inputs[0] = 0
        execute_program(program, inputs, state, "pause")
        x = state["output"]
        if (state["halted"] == 1) break

        inputs[0] = 0
        execute_program(program, inputs, state, "pause")
        y = state["output"]
        if (state["halted"] == 1) break

        inputs[0] = 0
        execute_program(program, inputs, state, "pause")

        if (x == -1 && y == 0) {
            score = state["output"]
        } else {
            tile = state["output"]
            if (state["halted"] == 1) break
            screen[x ":" y] = tile
        }

        if (tile == TILE["ball"])   { ball["x"]   = x; ball["y"]   = y }
        if (tile == TILE["paddle"]) { paddle["x"] = x; paddle["y"] = y }

        if (score >= 0) {
            draw_screen(screen)
            printf("\nScore: %d Ball: (%d, %d) Paddle: (%d, %d)\n",
                   score, ball["x"], ball["y"], paddle["x"], paddle["y"])
        }
    }
}
