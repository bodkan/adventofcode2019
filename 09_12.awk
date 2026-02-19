#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

END {
    copy_program(program, program1); inputs[0] = 1
    execute_program(program1, inputs, state, 0)
    print "Part 1:", state["output"]

    copy_program(program, program2); inputs[0] = 2
    execute_program(program2, inputs, state, 0)
    print "Part 2:", state["output"]
}
