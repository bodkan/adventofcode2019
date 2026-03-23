#!/usr/bin/env awk -f intcode.awk -f 17_lib.awk -f

BEGIN {
    read_program(program)
    # set the initial argument of the program to switch to part 2
    program[0] = 2
}

# Compile the code for the ASCII-program given as a string
function compile_code(str, code, ___, i, j, k, tokens, chars) {
    # remove all white space first
    gsub("[[:space:]]*", "", str)

    # tokenize the ASCII code string
    split(str, tokens, ",")

    # compile the code string into an array of ASCII codes
    j = 0
    for (i = 1; i <= length(tokens); i++) {

        # if a given token has multiple characters (such as numbers with
        # multiple digits), add their individual ASCII codes separately
        if (tokens[i] == "NEWLINE") {
            code[j++] = SYMBOL["NEWLINE"]
        } else {
            split(tokens[i], chars, "")
            for (k = 1; k <= length(chars); k++) {
                code[j++] = SYMBOL[chars[k]]
            }
        }

        # for tokens other than new lines (or the very last token), add comma
        if (tokens[i] != "NEWLINE" && tokens[i + 1] != "NEWLINE") {
            code[j++] = SYMBOL[","]
        }
    }

    # store metadata for the ASCII code array
    code["LENGTH"] = length(code)
    code["CURRENT"] = 0
}

END {
    compile_code(         \
    "                     \
    A,A,B,C,C,A,C,B,C,B,  \
    NEWLINE,              \
    L,4,L,4,L,6,R,10,L,6, \
    NEWLINE,              \
    L,12,L,6,R,10,L,6,    \
    NEWLINE,              \
    R,8,R,10,L,6,         \
    NEWLINE,              \
    n,                    \
    NEWLINE               \
    ",
    code)

    # step through the program, givin one ASCII code "instruction" at a time
    while (state["halted"] != 1) {
        execute_program(program, code[code["CURRENT"]], state, "pause")
        code["CURRENT"] += state["consumed"]
    }

    print "Part 2:", state["output"]
}
