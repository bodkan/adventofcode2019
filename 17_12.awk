#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    # generate a symbol table for the ASCII computer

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

END {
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

    for (coord in map) {
        split(coord, xy, ":"); x = xy[1]; y = xy[2]
        if ( \
                                          map[x ":" y]         == "#" && \
            ((x - 1 ":" y)     in map) && map[x - 1 ":" y]     == "#" && \
            ((x + 1 ":" y)     in map) && map[x + 1 ":" y]     == "#" && \
            ((x     ":" y - 1) in map) && map[x     ":" y - 1] == "#" && \
            ((x     ":" y + 1) in map) && map[x     ":" y + 1] == "#" \
        ) crossings += x * y
    }

    print "Part 1:", crossings

    draw_map(map)
}
