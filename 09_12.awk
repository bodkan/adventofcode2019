#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    copy_program(program, program1); inputs[0] = 1
    execute_program(program1, inputs, state)
    print "Part 1:", state["output"]

    copy_program(program, program2); inputs[0] = 2
    execute_program(program2, inputs, state)
    print "Part 2:", state["output"]
}
