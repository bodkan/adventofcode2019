#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

function test_program(which, program, p, i, ___, inputs, copy) {
    inputs[0] = p
    inputs[1] = i
    copy_program(program, copy)
    return execute_program(copy, inputs)
}

END {
    split("4,3,2,1,0", phases, ",")

    max_signal = "-INF"

    in_a = 0
    for (a in phases) {
        in_b = test_program("A", program, phases[a], in_a)

        for (b in phases) {
            if (b == a) continue

            in_c = test_program("B", program, phases[b], in_b)

            for (c in phases) {
                if (c == a || c == b) continue

                in_d = test_program("C", program, phases[c], in_c)

                for (d in phases) {
                    if (d == a || d == b || d == c) continue

                    in_e = test_program("D", program, phases[d], in_d)

                    for (e in phases) {
                        if (e == a || e == b || e == c || e == d) continue

                        signal = test_program("E", program, phases[e], in_e)

                        if (signal > max_signal) {
                            max_signal = signal
                        }
                    }
                }
            }
        }
    }
    print "Part 1:", max_signal
}
