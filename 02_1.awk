#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    program[1] = 12
    program[2] = 2
    execute_program(program)
    print "Part 1:", program[0]
}
