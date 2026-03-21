#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

function reset_amplifiers() {
    copy_program(program, program_a)
    copy_program(program, program_b)
    copy_program(program, program_c)
    copy_program(program, program_d)
    copy_program(program, program_e)
}

function reset_states() {
    delete state_a
    delete state_b
    delete state_c
    delete state_d
    delete state_e

    inputs_a[0] = phases[a]
    inputs_b[0] = phases[b]
    inputs_c[0] = phases[c]
    inputs_d[0] = phases[d]
    inputs_e[0] = phases[e]
}

function run_amplifier(program, inputs, signal, state, execution, ___, i) {
    inputs[length(inputs)] = int(signal)
    for (i = 0; i < length(inputs); i++) {
        execute_program(program, inputs[i], state, execution, "pause")
    }
    delete inputs
}

END {
    split("9,8,7,6,5", phases, ",")

    for (a in phases) {
    for (b in phases) { if (a == b) continue
    for (c in phases) { if (a == c || b == c) continue
    for (d in phases) { if (a == d || b == d || c == d) continue
    for (e in phases) { if (a == e || b == e || c == e || d == e) continue

    reset_amplifiers()
    reset_states()

    while (state_e["halted"] != 1) {
        run_amplifier(program_a, inputs_a, state_e["output"], state_a, "pause")
        run_amplifier(program_b, inputs_b, state_a["output"], state_b, "pause")
        run_amplifier(program_c, inputs_c, state_b["output"], state_c, "pause")
        run_amplifier(program_d, inputs_d, state_c["output"], state_d, "pause")
        run_amplifier(program_e, inputs_e, state_d["output"], state_e, "pause")
    }

    if (state_e["output"] > maximum) {
        maximum = state_e["output"]
    }

    }}}}}

    print "Part 2:", maximum
}
