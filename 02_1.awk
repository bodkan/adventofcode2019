#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = $0
}

END {
    program[1] = 12
    program[2] = 2
    execute_program(program)
    print "Part 1:", program[0]
}
