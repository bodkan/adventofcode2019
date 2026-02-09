BEGIN {
    RS = ","

    read_program("data/02_example_a.txt", prog)
    print_program(prog)
    execute_program(prog)
    read_program("data/02_example_b.txt", prog)
    print_program(prog)

#    print "\n==="
#    execute_program(prog)
#
#    for (i = 0; i < length(prog); i++) {
#        printf("%d ", prog[i])
#    }
#    print ""
}

function read_program(file, prog) {
    delete prog
    i = 0
    while ((getline < file) > 0) {
        prog[i++] = $0
    }
    close(file)
}

function print_program(prog, ___, i) {
    for (i = 0; i < length(prog); i++) {
        printf("%d ", prog[i])
    }
    print ""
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
