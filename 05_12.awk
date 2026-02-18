#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

END {
    # reset initial state due to changes to IntCode VM introduced in day 7
    copy_program(program, p); inputs[0] = 1; delete state
    execute_program(p, inputs, state, 0)
    print "Part 1:", state["output"]

    # reset initial state due to changes to IntCode VM introduced in day 7
    copy_program(program, p); inputs[0] = 5; delete state
    execute_program(p, inputs, state, 0)
    print "Part 2:", state["output"]
}
