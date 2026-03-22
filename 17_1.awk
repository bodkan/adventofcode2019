#!/usr/bin/env awk -f intcode.awk -f 17_utils.awk -f

BEGIN {
    read_program(program)
}

function map_ship(program, state, map, draw, ___, i, j) {
    i = 0; j = 0

    while (!state["halted"]) {
        execute_program(program, _, state, "pause")
        status = state["output"]

        if (draw == "draw") printf("%c", status)

        if (status == SYM["/"]) {
            i = 0; j+= 1
        } else if (status == SYM["scaffold"] \
                   || status == SYM["empty"] \
                   || status == SYM["gone"]  \
                   || status == SYM["up"]    \
                   || status == SYM["down"]  \
                   || status == SYM["left"]  \
                   || status == SYM["right"] ) {
            map[i ":" j] = sprintf("%c", state["output"])
            i += 1
        }
    }
}

END {
    map_ship(program, _, map)

    crossings = 0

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
}
