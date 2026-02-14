BEGIN {
    HALT = 99
    ADD  =  1
    MULT =  2
}

function execute_program(prog, ___, i, opcode, arg1, arg2, target) {
    for (i = 0; i < length(prog); i += 4) {
        opcode = prog[i]

        if (opcode == HALT) {
            break
        } else {
            arg1 = prog[i + 1]
            arg2 = prog[i + 2]
            target = prog[i + 3]

            if (opcode == ADD) {
                prog[target] = prog[arg1] + prog[arg2]
            } else if (opcode == MULT) {
                prog[target] = prog[arg1] * prog[arg2]
            } else {
                print "Invalid opcode: ", opcode
                exit
            }
        }
    }
}

function copy_program(prog, copy) {
    for (i = 0; i < length(prog); i++) {
        copy[i] = prog[i]
    }
}

function print_program(prog, ___, i) {
    for (i = 0; i < length(prog); i++) {
        printf("%d ", prog[i])
    }
    print ""
}

