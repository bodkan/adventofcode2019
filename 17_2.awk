#!/usr/bin/env awk -f intcode.awk -f 17_utils.awk -f

BEGIN {
    read_program(program)
    program[0] = 2
}

function compile_code(str, code, ___, i, j, k) {
    # remove all white space first
    gsub("\n", "", str)
    gsub(" *", "", str)

    # tokenize the code string
    split(str, tokens, ",")

    # compile the code string into an array of ASCII codes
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

    # store metadata for the ASCII array
    code["LENGTH"] = length(code)
    code["CURRENT"] = 0
}

END {
    compile_code("  \
                 A,A,B,C,C,A,C,B,C,B, \
                 /, \
                 L,4,L,4,L,6,R,10,L,6, \
                 /, \
                 L,6,6,L,6,R,10,L,6, \
                 /, \
                 R,8,R,10,L,6, \
                 /, \
                 n, \
                 /", code)
    #for (i = code["CURRENT"]; i < code["LENGTH"]; i++) printf("%d\t", code[i])
    #print ""

    while (state["halted"] != 1) {
        if (state["output"]) printf("%c", state["output"])
        execute_program(program, code[code["CURRENT"]], state, "pause")
        code["CURRENT"] += state["consumed"]
    }
    print ""

    print "Part 2:", state["output"]
}

# H: 4 6 8 10 12
# V: 4 6 8 10 12

# L,4,L,4,L,6,R,10,L,6,L,4,L,4,L,6,R,10,L6,L,12,L,6,R,10,L,6,R,8,R,10,L,6,R,8,R,10,L,6,L,4,L,4,L,6,R,10,L,6,R,8,R,10,L,6,L,12,L,6,R,10,L,6,R,8,R,10,L,6,L,12,L,6,R,10,L,6

# L,4,L,4,L,6,R,10,L,6,L,4,L,4,L,6,R,10,L,6,L,6,6,L,6,R,10,L,6,R,8,R,10,L,6,R,8,R,10,L,6,L,4,L,4,L,6,R,10,L,6,R,8,R,10,L,6,L,6,6,L,6,R,10,L,6,R,8,R,10,L,6,L,6,6,L,6,R,10,L,6

# aaaaaaaaaaaaaaaaaaaa,aaaaaaaaaaaaaaaaaaaa,bbbbbbbbbbbbbbbbbb,cccccccccccc,cccccccccccc,aaaaaaaaaaaaaaaaaaaa,cccccccccccc,bbbbbbbbbbbbbbbbbb,cccccccccccc,bbbbbbbbbbbbbbbbbb
