#!/usr/bin/env awk -f intcode.awk -f 17_utils.awk -f

BEGIN {
    read_program(program)
}

END {
    map_ship(program, map)

    draw_map(map)
}
