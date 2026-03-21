#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    copy_program(program, program1)
    execute_program(program1, 1, state)
    print "Part 1:", state["output"]

    copy_program(program, program2)
    execute_program(program2, 2, state)
    print "Part 2:", state["output"]
}
