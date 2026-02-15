#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = $0
}

END {
    if (DEBUG) print "Debugging mode on!"
    print_program(prog)
    #execute_program(prog, 1)
}
