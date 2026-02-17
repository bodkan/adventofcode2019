#! /usr/bin/awk -f intcode.awk -f

BEGIN {
    RS = ","
}

{
    program[NR - 1] = int($1)
}

function reset_amplifiers(program, pa, pb, pc, pd, pe, sa, sb, sc, sd, se) {
    copy_program(program, pa)
    copy_program(program, pb)
    copy_program(program, pc)
    copy_program(program, pd)
    copy_program(program, pe)

    delete sa; delete sb; delete sc; delete sd; delete se
}

function test_amplifier(program, phase, value, state, ___, inputs, copy) {
    inputs[0] = phase; inputs[1] = int(value)
    execute_program(program, inputs, state)
}

END {
    split("9,8,7,6,5", phases, ",")

    for (a in phases) {
    for (b in phases) { if (a == b) continue
    for (c in phases) { if (a == c || b == c) continue
    for (d in phases) { if (a == d || b == d || c == d) continue
    for (e in phases) { if (a == e || b == e || c == e || d == e) continue

    reset_amplifiers(program,
                     program_a, program_b, program_c, program_d, program_e,
                     state_a, state_b, state_c, state_d, state_e)

    #a = 1; b = 2; c = 3; d = 4; e = 5
    print "Testing:", phases[a], phases[b], phases[c], phases[d], phases[e]
    while (state_e["halted"] != 1) {
        test_amplifier(program_a, phases[a], state_e["output"], state_a)
        test_amplifier(program_b, phases[b], state_a["output"], state_b)
        test_amplifier(program_c, phases[c], state_b["output"], state_c)
        test_amplifier(program_d, phases[d], state_c["output"], state_d)
        test_amplifier(program_e, phases[e], state_d["output"], state_e)
    }

    print "Final signal:", state_e["output"] "!"
    if (state_e["output"] > maximum) {
        maximum = state_e["output"]
    }

    }}}}}

    print "Part 2:", maximum
}
