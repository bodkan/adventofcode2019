#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)

    TILE["empty"] = 0
    TILE["wall"] = 1
    TILE["block"] = 2
    TILE["paddle"] = 3
    TILE["ball"] = 4
}

END {
    while (state["halted"] != 1) {
        execute_program(program, _, state, "pause")
        x = state["output"]
        execute_program(program, _, state, "pause")
        y = state["output"]
        execute_program(program, _, state, "pause")
        tile = state["output"]

        if (tile == TILE["block"]) {
            count++
        }
    }

    print "Part 1:", count
}
