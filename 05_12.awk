#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

END {
    copy_program(program, p)
    print "Part 1:", execute_program(p, 1)

    copy_program(program, p)
    print "Part 2:", execute_program(p, 5)
}
