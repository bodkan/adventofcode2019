#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

function test_program(program, p, i, ___, inputs, copy) {
    copy_program(program, copy)
    inputs[0] = p; inputs[1] = i
    return execute_program(copy, inputs)
}

END {
    split("4,3,2,1,0", phases, ",")

    max_signal = "-INF"

    for (a in phases) {
    for (b in phases) { if (a == b) continue
    for (c in phases) { if (a == c || b == c) continue
    for (d in phases) { if (a == d || b == d || c == d) continue
    for (e in phases) { if (a == e || b == e || c == e || d == e) continue

    out_a = test_program(program, phases[a], 0)
    out_b = test_program(program, phases[b], out_a)
    out_c = test_program(program, phases[c], out_b)
    out_d = test_program(program, phases[d], out_c)
    final = test_program(program, phases[e], out_d)

    if (final > maximum) {
        maximum = final
    }

    }}}}}

    print "Part 1:", maximum
}
