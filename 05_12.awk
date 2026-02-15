#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = $0
}

END {
    execute_program(prog, 1)
}
