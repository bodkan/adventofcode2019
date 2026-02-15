#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = int($1)
}

END {
     print "Part 1:", execute_program(prog, 1)
     print "Part 2:", execute_program(prog, 5)
}
