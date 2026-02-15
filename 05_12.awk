#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = $0
}

END {
     output = execute_program(prog, input)
     printf("Input: %d => Output: %d\n", input, output)
}
