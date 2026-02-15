BEGIN {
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

function parse_instruction(pointer, prog, parsed, args, modes,
                           ___, value, opcode, arity, i, modes_number, modes_parts, n) {
    delete parsed; delete args; delete modes

    value = prog[pointer]

    opcode = value % 100
    arity = ARITY[opcode]

    if (DEBUG) {
        print "=====\nParsing next instruction block...\n"
        printf("- program pointer: %d\n", pointer)
        printf("- memory block:")
        for (i = pointer; i < pointer + 1 + arity; i++) {
            printf(" %d", prog[i])
        }
        print ""
    }

    if (opcode == OPCODE["HALT"]) {
        args[0] = "NONE"
        modes[0] = "NONE"
    } else {
        modes_number = int(value / 100)

        if (DEBUG) {
            print "\nProcessing mode bits\n"
            printf("- mode number: %d\n\n", modes_number)
        }

        # if given, split the modes number into an array of individual bits
        if (modes_number) {
            split(modes_number, modes_parts, "")
            for (i in modes_parts) {
                modes[i - 1] = modes_parts[i]
            }
        }

        # missing modes are automatically assumed to be in ADDR mode so
        # prepend them in front of modes already in the instruction
        if (length(modes) < arity) {
            if (DEBUG) printf("Total of %d mode bit(s) missing\n", arity - length(modes))

            # first shift modes already given
            if (DEBUG) {
                printf("\nBefore shifting mode bits: ")
                for (i in modes) printf("%d:%d ", i, modes[i]); print ""
            }

            n = length(modes)
            for (i = n - 1; i >= 0; i--) {
                modes[(arity - n) + i] = modes[i]
                delete modes[i]
            }

            if (DEBUG) {
                printf("After shifting mode bits: ")
                for (i in modes) printf("%d:%d ", i, modes[i]); print ""
            }

            if (DEBUG) {
                printf("\nBefore prepending mode bits: ")
                for (i in modes) printf("%d:%d ", i, modes[i]); print ""
            }

            # then prepend a required number of ADDR modes
            n = length(modes)
            for (i = 0; i < arity - n; i++) {
                if (DEBUG) print "Prepending ADDR at index", i
                modes[i] = MODE["ADDR"]
            }
            if (DEBUG) {
                printf("After prepending mode bits: ")
                for (i in modes) printf("%d:%d ", i, modes[i]); print ""
            }
        }

        # opcodes for 'assignment' instructions will have the mode of the
        # final argument as VAL 
        if (opcode == OPCODE["ADD"]        \
               || opcode == OPCODE["ADD"]  \
               || opcode == OPCODE["MULT"] \
               || opcode == OPCODE["INP"]  \
               || opcode == OPCODE["LT"]   \
               || opcode == OPCODE["EQ"]) {
            if (DEBUG) {
                printf("\nBefore setting target argument mode: ")
                print_array(modes)
            }
            modes[0] = MODE["VAL"]
            if (DEBUG) {
                printf("After setting target argument mode: ")
                print_array(modes)
            }
        }

        # get values of arguments given their modes, storing both pieces of
        # information in a reversed order
        n = length(modes)
        if (DEBUG) {
            printf("Modes before reversal: ")
            print_array(modes)
        }
        for (i = 0; i < n; i++) {
            args[i] = prog[pointer + i + 1]
            if (i < n / 2) {
                tmp = modes[i]
                modes[i] = modes[n - i - 1]
                modes[n - i - 1] = tmp
            }
        }
        if (DEBUG) {
            printf("Modes after reversal: ")
            print_array(modes)
        }
    }

    parsed["pointer"] = pointer + 1 + arity
    parsed["opcode"] = opcode

    if (DEBUG) {
        print "\nFinal parsed data:"
        printf("- opcode: %d\n", parsed["opcode"])
        printf("- arguments: ")
        for (i = 0; i < length(args); i++) {
            printf("(value %d, mode %d) ", args[i], modes[i])
        }
        printf("\n- new pointer: %d\n", parsed["pointer"])
    }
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

    if (DEBUG) {
        print "Program input:", input
        print "====="
    }

    output = "NONE"
    pointer = 0

    while (1) {
        if (DEBUG) {
            print "Memory before running the next instruction:"
            print_array(prog)
        }

        parse_instruction(pointer, prog, parsed, args, modes)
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
                if (DEBUG) printf("=> %s\n", output)

            } else if (opcode == OPCODE["JMPT"]) {

                if (get(0, args, modes, prog) != 0) pointer = get(1, args, modes, prog)

            } else if (opcode == OPCODE["JMPF"]) {

                if (get(0, args, modes, prog) == 0) pointer = get(1, args, modes, prog)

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

        if (DEBUG) {
            print "Memory after running the last instruction:"
            print_array(prog)
        }
    }

        if (DEBUG) {
            print "=====\nMemory after program terminated:"
            print_array(prog)
        }

    return output
}

function copy_program(prog, copy) {
    for (i = 0; i < length(prog); i++) {
        copy[i] = prog[i]
    }
}

function print_array(arr, ___, i) {
    if (length(arr) == 0) {
        print "Given array does not have any items!"
        return
    }

    for (i = 0; i < length(arr); i++) {
        printf("%d ", arr[i])
    }
    print ""
}
