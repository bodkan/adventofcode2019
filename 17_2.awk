#!/usr/bin/env awk -f intcode.awk -f 17_utils.awk -f

BEGIN {
    read_program(program)
    program[0] = 2
}

function compile_code(str, code, ___, i, j, k) {
    split(str, tokens, ",")
    j = 0
    for (i = 1; i <= length(tokens); i++) {
        split(tokens[i], chars, "")
        for (k = 1; k <= length(chars); k++) {
            code[j++] = SYM[chars[k]]
            if (tokens[i] != "/" && i + 1 < length(tokens) && tokens[i + 1] != "/") {
                code[j++] = SYM[","]
            }
        }
    }
    code["LENGTH"] = length(code)
    code["CURRENT"] = 0
}

END {
    compile_code("A,B,C,/,L,4,/,L,4,/,L,6,R,/,n,/", code)
    #for (i = code["CURRENT"]; i < code["LENGTH"]; i++) printf("%d\t", code[i])
    #print ""

    while (state["halted"] != 1) {
        if (state["output"]) printf("%c", state["output"])
        execute_program(program, code[code["CURRENT"]], state, "pause")
        code["CURRENT"] += state["consumed"]
    }

    print "Part 2:", state["output"]
}
