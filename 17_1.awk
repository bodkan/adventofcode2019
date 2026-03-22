#!/usr/bin/env awk -f intcode.awk -f 17_utils.awk -f

BEGIN {
    read_program(program)
}

END {
    map_ship(program, map)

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
