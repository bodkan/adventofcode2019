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
    count = 0

    while (1) {
        execute_program(program, _, state, "pause")
        if (state["halted"]) break
        x = state["output"]

        execute_program(program, _, state, "pause")
        if (state["halted"]) break
        y = state["output"]

        execute_program(program, _, state, "pause")
        if (state["halted"]) break
        tile = state["output"]

        count += tile == TILE["block"]
    }

    print "Part 1:", count
}
