BEGIN {
    DEBUG = 1

    OPCODE["ADD"]  = 1;  ARITY[1]  = 3
    OPCODE["MULT"] = 2;  ARITY[2]  = 3
    OPCODE["INP"]  = 3;  ARITY[3]  = 1
    OPCODE["OUTP"] = 4;  ARITY[4]  = 1
    OPCODE["JMPT"] = 5;  ARITY[5]  = 2
    OPCODE["JMPF"] = 6;  ARITY[6]  = 2
    OPCODE["LT"]   = 7;  ARITY[7]  = 3
    OPCODE["EQ"]   = 8;  ARITY[8]  = 3
    OPCODE["HALT"] = 99; ARITY[99] = 0
    
    MODE["ADDR"] = "0"
    MODE["VAL"] = "1"

}

function parse_instruction(prog, parsed, args, modes,
                           ___, current, opcode, arity, i, modes_nr, modes_arr) {

    current = prog[pointer]

    opcode = current % 100
    arity = ARITY[opcode]

    if (DEBUG) {
        print "=====\nParsing the next instruction block:"
        printf("program pointer: %d\n", pointer)
        printf("current memory block:")
        for (i = pointer; i < pointer + 1 + arity; i++) {
            printf(" %d", prog[i])
        }
    }

    if (opcode == OPCODE["HALT"]) {
        args = "NONE"
        modes = "NONE"
    } else {
        modes_nr = int(current / 100)

        # if given, split the modes number into an array of individual bits
        if (modes_nr) {
            split(modes_nr, modes_arr, "")
            for (i in modes_arr) {
                modes[i - 1] = modes_arr[i]
            }
        }

        # missing modes are automatically assumed to be in ADDR mode so
        # prepend them in front of modes already in the instruction
        if (length(modes) < length(arity)) {

            # first shift modes already given
            for (i in modes) {
                modes[i + arity] = modes[i]
                delete modes[i]
            }

            # then prepend a required number of ADDR modes
            for (i = 0; i < arity - length(modes); i++) {
                modes[i] = MODES["ADDR"]
            }
        }

        # opcodes for 'assignment' instructions will have the mode of the
        # final argument as VAL no matter what the mode actually is
        # works with the generic get() function)
        if (opcode == OPCODE["ADD"]        \
               || opcode == OPCODE["ADD"]  \
               || opcode == OPCODE["MULT"] \
               || opcode == OPCODE["INP"]  \
               || opcode == OPCODE["LT"]   \
               || opcode == OPCODE["EQ"]) {
            modes[0] = MODE["VAL"]
        }

        # get values of arguments given their modes
        for (i = length(modes) - 1; i = 0; i--) {
            args[i] = prog[pointer + i + 1]
        }
    }

    if (DEBUG) {
        printf("parsed opcode: %d\n  arguments:\n")
        for (i = 0; i < length(args); i++) {
            printf("    value %d\n    mode %d\n", args[i], modes[i])
        }
    }

    parsed["pointer"] = pointer
    parsed["opcode"] = opcode
}

function get(i, args, modes, prog) {
    if (modes[i] == MODE["VAL"]) {
        return args[i]
    } else {
        return prog[args[i]]
    }
}

function execute_program(prog, input,
                         ___, output, pointer, opcode, parsed, args, modes, i) {

    output = "NONE"
    pointer = 0

    while (1) {

        parse_instruction(prog, parsed, args, modes)
        pointer = parsed["pointer"]
        opcode = parsed["opcode"]
        
        if (opcode == OPCODE["HALT"]) {

            break

        } else {

            if (opcode == OPCODE["ADD"]) {

                prog[get(2, args, modes, prog)] = \
                    get(0, args, modes, prog) + get(1, args, modes, prog)

            } else if (opcode == OPCODE["MULT"]) {

                prog[get(2, args, modes, prog)] = \
                    get(0, args, modes, prog) * get(1, args, modes, prog)

            } else if (opcode == OPCODE["INP"]) {

                prog[get(0, args, modes, prog)] = input

            } else if (opcode == OPCODE["OUTP"]) {

                output = get(0, args, modes, prog)
                if (DEBUG) printf("=> %s", output)

            } else if (opcode == OPCODE["JMPT"]) {

                if (get(0, args, modes, prog) != 0) pointer = get(1, args, modes, prog)

            } else if (opcode == OPCODE["JMPF"]) {

                if (get(0, args, modes, prg) == 0) pointer = get(1, args, modes, prog)

            } else if (opcode == OPCODE["LT"]) {

                prog[get(2, args, modes, prog)] = \
                    int(get(0, args, modes, prog) < get(1, args, modes, prog))

            } else if (opcode == OPCODE["EQ"]) {

                prog[get(2, args, modes, prog)] = \
                    int(get(0, args, modes, prog) == get(1, args, modes, prog))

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

