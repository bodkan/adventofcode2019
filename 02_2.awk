#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

END {
    # make a copy of the program memory
    copy_program(program, original)

    for (noun = 0; noun < 100; noun++) {
        for (verb = 0; verb < 100; verb++) {
            # reset the program memory to its original state
            copy_program(original, p)

            p[1] = noun
            p[2] = verb
            execute_program(p)
            result = p[0]

            if (result == 19690720) {
                print "Part 2:", 100 * noun + verb
                exit
            }
        }
    }
}
