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
    CHAR[TILE["paddle"]] = "_"
    CHAR[TILE["ball"]]   = "o"
}

function print_screen(screen, ___, xy, x, y, dim) {
    # get the final dimensions of the whole array for printing
    for (coord in screen) {
        split(coord, xy, ":")
        if (xy[1] <= dim["x1"]) dim["x1"] = xy[1]
        if (xy[1] >= dim["x2"]) dim["x2"] = xy[1]
        if (xy[2] <= dim["y1"]) dim["y1"] = xy[2]
        if (xy[2] >= dim["y2"]) dim["y2"] = xy[2]
    }

    print ""
    for (y = dim["y1"]; y <= dim["y2"]; y++) {
        for (x = dim["x1"]; x <= dim["x2"]; x++) {
            if ((x ":" y) in screen)
                printf("%s", CHAR[screen[x ":" y]])
            else
                printf("%s", "x")
        }
        print ""
    }
    print ""
}

END {
    # insert quarters into the IntCode slot machine!

    while (1) {
        execute_program(program, _, state, "pause")
        x = state["output"]
        if (state["halted"] == 1) break

        execute_program(program, _, state, "pause")
        y = state["output"]
        if (state["halted"] == 1) break

        execute_program(program, _, state, "pause")
        tile = state["output"]
        if (state["halted"] == 1) break

        screen[x ":" y] = tile
    }
    print_screen(screen)
}
