#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

END {
    copy_program(program, p)
    inputs[0] = 1
    print "Part 1:", execute_program(p, inputs)

    copy_program(program, p)
    inputs[0] = 5
    print "Part 2:", execute_program(p, inputs)
}
