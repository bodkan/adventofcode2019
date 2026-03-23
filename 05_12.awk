#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    # reset initial state due to changes to Intcode VM introduced in day 7
    copy_program(program, p); delete state
    execute_program(p, 1, state)
    print "Part 1:", state["output"]

    # reset initial state due to changes to Intcode VM introduced in day 7
    copy_program(program, p); delete state
    execute_program(p, 5, state)
    print "Part 2:", state["output"]
}
