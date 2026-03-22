# generate a symbol lookup table for the ASCII computer
BEGIN {
    # function name symbols
    SYM["A"]        = 65
    SYM["B"]        = 66
    SYM["C"]        = 67

    # code delimiter symbol
    SYM[","]        = 44

    # numbers 0-9
    for (i = 0; i <= 9; i++) SYM[i] = 48 + i

    # visual elements
    SYM["line"]     = 10  # newline
    SYM["scaffold"] = 35  # '#'
    SYM["empty"]    = 46  # '.'

    # control elements
    SYM["y"]        = 121 # yes
    SYM["n"]        = 110 # no
}

function map_ship(program, map, ___, i, j, state) {
    i = 0; j = 0

    while (!state["halted"]) {
        execute_program(program, _, state, "pause")

        if (state["output"] == SYM["line"]) {
            i = 0; j+= 1
        } else {
            map[i ":" j] = sprintf("%c", state["output"])
            i += 1
        }
    }
}

function draw_map(map, ___, coord, xy, dimx, dimy, x, y) {
    # get the dimensions of the map explored during recursive search
    for (coord in map) {
        split(coord, xy, ":")
        if (xy[1] >= dimx) dimx = xy[1]
        if (xy[2] >= dimy) dimy = xy[2]
    }

    for (y = 0; y <= dimy; y++) {
        for (x = 0; x <= dimx; x++) {
            printf("%s", map[x ":" y])
        }
        print ""
    }
}
