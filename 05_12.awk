#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    # reset initial state due to changes to IntCode VM introduced in day 7
    copy_program(program, p); inputs[0] = 1; delete state
    execute_program(p, inputs, state)
    print "Part 1:", state["output"]

    # reset initial state due to changes to IntCode VM introduced in day 7
    copy_program(program, p); inputs[0] = 5; delete state
    execute_program(p, inputs, state)
    print "Part 2:", state["output"]
}
