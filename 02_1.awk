#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = $0
}

END {
    prog[1] = 12
    prog[2] = 2
    execute_program(prog)
    print "Part 1:", prog[0]
}
