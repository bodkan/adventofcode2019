BEGIN {
    OPCODE["ADD"]  = 1 
    OPCODE["MULT"] = 2 
    OPCODE["INP"]  = 3 
    OPCODE["OUTP"] = 4 
    OPCODE["JMPT"] = 5 
    OPCODE["JMPF"] = 6 
    OPCODE["LT"]   = 7 
    OPCODE["EQ"]   = 8 
    OPCODE["HALT"] = 99
    
    ARITY[OPCODE["ADD"]]  = 3
    ARITY[OPCODE["MULT"]] = 3
    ARITY[OPCODE["INP"]]  = 1
    ARITY[OPCODE["OUTP"]] = 1
    ARITY[OPCODE["JMPT"]] = 2
    ARITY[OPCODE["JMPF"]] = 2
    ARITY[OPCODE["LT"]]   = 3
    ARITY[OPCODE["EQ"]]   = 3
    ARITY[OPCODE["HALT"]] = 0

    MODE["ADDR"] = 0
    MODE["VAL"] = 1

}

# Parse the next instruction and its operands starting from the given pointer
# to the current state of the program memory. Return the new pointer and the
# opcode in the 'parsed' array, argument values in the 'args' array, and the
# memory/value modes of the arguments in the 'modes' array.
function parse_instruction(pointer, program, parsed, args, modes,
                           ___, value, opcode, arity, i, modes_number, modes_parts, n) {
    # memory modes / opcode value
    value = program[pointer]

    # opcode is in the last two bits
    opcode = value % 100
    arity = ARITY[opcode]

    if (DEBUG) {
        print "Parsing next instruction block:\n"
        printf("- program pointer: %d\n", pointer)
        printf("- memory block:")
        for (i = pointer; i < pointer + 1 + arity; i++) {
            printf(" %d", program[i])
        }
        print ""
    }

    if (opcode == OPCODE["HALT"]) {
        args[0] = "NONE"
        modes[0] = "NONE"
    } else {
        # modes are in the bits before the last two (opcode) bits
        modes_number = int(value / 100)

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
            # first shift modes already given
            n = length(modes)
            for (i = n - 1; i >= 0; i--) {
                modes[(arity - n) + i] = modes[i]
                delete modes[i]
            }

            # then prepend a required number of ADDR modes
            n = length(modes)
            for (i = 0; i < arity - n; i++) {
                modes[i] = MODE["ADDR"]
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
            modes[0] = MODE["VAL"]
        }

        # get values of arguments given their modes, then reverse the
        # order of the modes as originally specified
        n = length(modes)
        for (i = 0; i < n; i++) {
            args[i] = program[pointer + i + 1]
            if (i < n / 2) {
                tmp = modes[i]
                modes[i] = modes[n - i - 1]
                modes[n - i - 1] = tmp
            }
        }
    }

    parsed["pointer"] = pointer + 1 + arity
    parsed["opcode"] = opcode

    if (DEBUG) {
        print "\nParsed instruction data:"
        printf("- opcode: %d\n", parsed["opcode"])
        printf("- arguments: ")
        for (i = 0; i < length(args); i++) {
            printf("(value %d, mode %d) ", args[i], modes[i])
        }
        printf("\n- updated pointer: %d\n", parsed["pointer"])
    }
}

# Extract the value of the i-th argument in the program memory depending
# on its memory mode 
function get(i, args, modes, program) {
    if (modes[i] == MODE["VAL"]) {
        return args[i]
    } else if (modes[i] == MODE["ADDR"]) {
        return program[args[i]]
    } else {
        printf("Invalid memory mode '%d'!", modes[i])
        exit
    }
}

# Execute the program stored in the provided memory block
function execute_program(program, inputs, state, suspend,
                         ___, opcode, parsed, args, modes, i) {

    # later IntCode VM iterations are supposed to suspend after INP or OUTP,
    # but allow running older puzzles unmodified
    if (suspend == "") suspend = 1

    # if the VM instance wasn't suspended, initialize the program counter
    if (!("pointer" in state)) state["pointer"] = 0

    i = 0

    if (DEBUG) {
        print "\nInitial pointer value:", state["pointer"]
        print "\nInitial number of inputs:", length(inputs)
        print "\nInitial state of memory:"
        print_program(program)
        print "====="
    }

    for (;;) {
        parse_instruction(state["pointer"], program, parsed, args, modes)
        state["pointer"] = parsed["pointer"]
        opcode = parsed["opcode"]
        
        if (opcode == OPCODE["HALT"]) {

            state["halted"] = 1
            return

        } else {

            if (opcode == OPCODE["ADD"]) {

                program[get(2, args, modes, program)] =  \
                          get(0, args, modes, program) + \
                          get(1, args, modes, program)

            } else if (opcode == OPCODE["MULT"]) {

                program[get(2, args, modes, program)] =  \
                          get(0, args, modes, program) * \
                          get(1, args, modes, program)

            } else if (opcode == OPCODE["INP"]) {

                if (i == length(inputs)) {
                    delete inputs
                    # allow not suspending to avoid older IntCode puzzles to run
                    if (suspend) return
                }
                program[get(0, args, modes, program)] = inputs[i++]

            } else if (opcode == OPCODE["OUTP"]) {

                state["output"] = get(0, args, modes, program)
                delete inputs
                # allow not suspending to avoid older IntCode puzzles to run
                if (suspend) return

            } else if (opcode == OPCODE["JMPT"]) {

                if (get(0, args, modes, program) != 0) {
                    state["pointer"] = get(1, args, modes, program)
                }

            } else if (opcode == OPCODE["JMPF"]) {

                if (get(0, args, modes, program) == 0) {
                    state["pointer"] = get(1, args, modes, program)
                }

            } else if (opcode == OPCODE["LT"]) {

                program[get(2, args, modes, program)] =      \
                          int(get(0, args, modes, program) < \
                              get(1, args, modes, program))

            } else if (opcode == OPCODE["EQ"]) {

                program[get(2, args, modes, program)] =       \
                          int(get(0, args, modes, program) == \
                              get(1, args, modes, program))

            } else {
                print "Invalid opcode: ", opcode
                exit
            }
        }

        delete parsed; delete args; delete modes

        if (DEBUG) {
            print "\nCurrent state of memory:"
            print_program(program)
            print "====="
        }

    }

    if (DEBUG) {
        print "\nFinal state of memory:"
        print_program(program)
    }
}

function copy_program(program, copy, ___, i) {
    for (i = 0; i < length(program); i++) {
        copy[i] = program[i]
    }
}

function print_program(program, ___, i) {
    if (length(program) == 0) {
        print "Given array does not have any items!"
        return
    }

    for (i = 0; i < length(program); i++) {
        printf("%d ", program[i])
    }
    print ""
}
