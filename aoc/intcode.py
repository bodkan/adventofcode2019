from collections import namedtuple
from enum import Enum


class Mode(Enum):
    """Two modes of argument values"""
    ADDRESS = "0"
    VALUE = "1"


# a "type" indicating the mode and value of a single argument
Argument = namedtuple("Argument", "mode value")


class OpCode(Enum):
    """Mapping of numerical opcodes of instructions to readable names"""
    ADD  = 1
    MULT = 2
    INP  = 3
    OUTP = 4
    JMPT = 5
    JMPF = 6
    LT   = 7
    EQ   = 8
    HALT = 99


# arity of each instruction/opcode
ARITY = {
    OpCode.ADD  : 3,
    OpCode.MULT : 3,
    OpCode.INP  : 1,
    OpCode.OUTP : 1,
    OpCode.JMPT : 2,
    OpCode.JMPF : 2,
    OpCode.LT   : 3,
    OpCode.EQ   : 3,
    OpCode.HALT : 0
}


# Read an IntCode program as a plain list of integer values
def read_program(file):
    with open(file, "r") as f:
        return [int(x) for x in f.readline().rstrip().split(",")]


def parse_instruction(program, pointer, debug):
    """Parse out the next instruction in the IntCode program, starting from
    the given pointer. Return tuple of (next_pointer, OpCode, Arguments).
    """
    current = program[pointer]

    opcode = OpCode(current % 100)
    arity = ARITY[opcode]

    if debug: print(f"pointer: {pointer}")
    if debug: print(f"{program[pointer : (pointer + 1 + arity)]}")

    match opcode:
        case OpCode.HALT:
            args = []
            modes = []

        case OpCode.ADD | OpCode.MULT | OpCode.INP | OpCode.OUTP | OpCode.JMPT | OpCode.JMPF | OpCode.LT | OpCode.EQ:
            modes = current // 100

            # if debug: print(f"numerical modes flag: {modes}")

            # assign modes to arguments with modes specified
            if modes:
                modes = [Mode(m) for m in str(modes)]
            else:
                modes = []

            # if debug: print(f"list modes: {modes}")

            # missing modes are automatically assumed to be in "address mode"
            if len(modes) < arity:
                modes = [Mode.ADDRESS] * (arity - (len(modes))) + modes

            # if debug: print(f"modes after arity matching: {modes}")

            modes = list(reversed(modes))

            # if debug: print(f"modes after reordering: {modes}")

            # get values of arguments (except for the final one) given the modes
            args = []
            for i, mode in enumerate(modes):
                args.append(Argument(mode, program[pointer + i + 1]))

        case _:
            raise ValueError(f"Invalid opcode {opcode}")

    if debug: print(f"{opcode} ({opcode.value})\nargs: {args}")

    return pointer + 1 + arity, opcode, args


def get_value(arg, program):
    """Extract the value of the given argument from the IntCode program,
    depending on its mode (either from its address, or its immediate value
    """
    mode, value = arg
    if mode == Mode.VALUE:
        return value
    else:
        return program[value]


def run_program(program, input=None, debug=False):
    """Run the given IntCode program"""
    # because IntCode modifies itself during runtime, first make the copy
    # of the original program
    program = program[:]

    # if debug: print(f"starting program: {program}\n---")

    output = None
    pointer = 0

    while True:
        pointer, opcode, args = parse_instruction(program, pointer, debug)

        if opcode == OpCode.HALT:
            break
        else:
            match opcode:
                case OpCode.ADD:
                    program[args[2].value] = get_value(args[0], program) + get_value(args[1], program)

                case OpCode.MULT:
                    program[args[2].value] = get_value(args[0], program) * get_value(args[1], program)

                case OpCode.INP:
                    program[args[0].value] = input

                case OpCode.OUTP:
                    output = get_value(args[0], program)
                    if (debug): print(f"=> {output}")

                case OpCode.JMPT:
                    if get_value(args[0], program) != 0:
                        pointer = get_value(args[1], program)

                case OpCode.JMPF:
                    if get_value(args[0], program) == 0:
                        pointer = get_value(args[1], program)

                case OpCode.LT:
                    program[args[2].value] = int(get_value(args[0], program) < get_value(args[1], program))

                case OpCode.EQ:
                    program[args[2].value] = int(get_value(args[0], program) == get_value(args[1], program))

                case _:
                    raise ValueError(f"Invalid opcode {opcode}")

        # if debug: print(f"program after: {program}")
        if debug: print("===")

    return output
