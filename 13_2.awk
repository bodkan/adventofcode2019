#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    # mapping of IntCode output values to symbolic names of tiles
    TILE["empty"] = 0
    TILE["wall"] = 1
    TILE["block"] = 2
    TILE["paddle"] = 3
    TILE["ball"] = 4

    # mapping of tile names to characters to be drawn
    CHAR[TILE["empty"]]  = " "
    CHAR[TILE["wall"]]   = "█"
    CHAR[TILE["block"]]  = "#"
    CHAR[TILE["paddle"]] = "‾"
    CHAR[TILE["ball"]]   = "o"
}

function draw_screen(screen, ___, xy, x, y, dim) {
    # get the dimensions of the "game screen" array for printing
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
    printf("\nScore: %d\n\n", score)
}

END {
    # insert quarters into the IntCode slot machine!
    program[0] = 2

    # current score (and, when non-negative, a signal to start rendering)
    score = -1

    while (1) {
        # step through the program to compute the x value ...
        execute_program(program, inputs, state, "pause")
        if (state["halted"] == 1) break
        x = state["output"]

        # ... then the y value ...
        execute_program(program, inputs, state, "pause")
        if (state["halted"] == 1) break
        y = state["output"]

        # ... and then the tile value
        execute_program(program, inputs, state, "pause")
        if (state["halted"] == 1) break

        # get the game score if it has been produced
        if (x == -1 && y == 0) {
            score = state["output"]
        } else { # otherwise print the screen
            tile = state["output"]
            screen[x ":" y] = tile
        }

        # get the current coordinate of the ball and the paddle...
        if (tile == TILE["ball"])   { bx = x; by = y }
        if (tile == TILE["paddle"]) { px = x; py = y }
        # ... and make sure the paddle is always right below the ball
        if      (bx < px) inputs[0] = -1
        else if (bx > px) inputs[0] = 1
        else              inputs[0] = 0

        # if the game has started already, draw the screen
        if (score >= 0 && DEBUG) {
            draw_screen(screen, score)
        }
    }

    print "Part 2:", score
}
