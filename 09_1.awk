#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

END {
    inputs[0] = 1
    execute_program(program, inputs, state, 0)
    print "Part 1:", state["output"]
}
