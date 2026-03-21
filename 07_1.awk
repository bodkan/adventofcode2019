#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    read_program(program)
}

function run_amplifier(program, phase, value, state, ___, copy) {
    copy_program(program, copy)

    # reset data from previous runs
    delete state

    execute_program(copy, phase, state, "pause")
    execute_program(copy, value, state, "pause")
}

END {
    split("4,3,2,1,0", phases, ",")

    for (a in phases) {
    for (b in phases) { if (a == b) continue
    for (c in phases) { if (a == c || b == c) continue
    for (d in phases) { if (a == d || b == d || c == d) continue
    for (e in phases) { if (a == e || b == e || c == e || d == e) continue

    run_amplifier(program, phases[a], 0,                 state_a)
    run_amplifier(program, phases[b], state_a["output"], state_b)
    run_amplifier(program, phases[c], state_b["output"], state_c)
    run_amplifier(program, phases[d], state_c["output"], state_d)
    run_amplifier(program, phases[e], state_d["output"], state_e)

    if (state_e["output"] > maximum) {
        maximum = state_e["output"]
    }

    }}}}}

    print "Part 1:", maximum
}
