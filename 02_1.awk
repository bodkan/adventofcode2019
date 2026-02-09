BEGIN {
    RS = ","
}

{
    prog[NR - 1] = $0
}

function execute_program(prog, ___, i) {
    for (i = 0; i < length(prog); i += 4) {
        opcode = prog[i]

        if (opcode == 99) {
            break
        } else {
            addr1 = prog[i + 1]
            addr2 = prog[i + 2]
            target = prog[i + 3]

            switch (opcode) {

                case 1:
                    prog[target] = prog[addr1] + prog[addr2]
                    break

                case 2:
                    prog[target] = prog[addr1] * prog[addr2]
                    break

                default:
                    print "Invalid opcode", opcode
                    exit
            }
        }
    }
}

function print_program(prog, ___, i) {
    for (i = 0; i < length(prog); i++) {
        printf("%d ", prog[i])
    }
    print ""
}

END {
    prog[1] = 12
    prog[2] = 2
    execute_program(prog)
    print prog[0]
}
