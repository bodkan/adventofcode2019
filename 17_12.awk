#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    NL = 10
    SCAFFOLD = 35
    EMPTY = 46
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

        if (state["output"] == NL) {
            i = 0; j+= 1
        } else {
            map[i ":" j] = sprintf("%c", state["output"])
            i += 1
        }
    }

    for (coord in map) {
        split(coord, xy, ":"); x = xy[1]; y = xy[2]
        cross = ( \
                                          map[x ":" y]         == "#" && \
            ((x - 1 ":" y)     in map) && map[x - 1 ":" y]     == "#" && \
            ((x + 1 ":" y)     in map) && map[x + 1 ":" y]     == "#" && \
            ((x     ":" y - 1) in map) && map[x     ":" y - 1] == "#" && \
            ((x     ":" y + 1) in map) && map[x     ":" y + 1] == "#" \
        )
        if (cross) {
            map[x ":" y] = "O"
            sum += x * y
        }
    }

    draw_map(map)

    print "Part 1:", sum
}
