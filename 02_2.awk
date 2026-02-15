#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    prog[NR - 1] = int($1)
}

END {
    # make a copy of the program memory
    copy_program(prog, orig)

    for (noun = 0; noun < 100; noun++) {
        for (verb = 0; verb < 100; verb++) {
            # reset the program memory to its original state
            copy_program(orig, prog)

            prog[1] = noun
            prog[2] = verb
            execute_program(prog)
            result = prog[0]

            if (result == 19690720) {
                print "Part 2:", 100 * noun + verb
                exit
            }
        }
    }
}
