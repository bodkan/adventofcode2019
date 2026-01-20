from collections import namedtuple
from enum import Enum


Arg = namedtuple("Arg", "mode value")


class Mode(Enum):
    ADDRESS = "0"
    VALUE = "1"


class OpCode(Enum):
    ADD  = 1
    MULT = 2
    INP  = 3
    OUTP = 4
    JMPT = 5
    JMPF = 6
    LT   = 7
    EQ   = 8
    HALT = 99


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


def read_program(file):
    with open(file, "r") as f:
        return [int(x) for x in f.readline().rstrip().split(",")]


def parse_instruction(prog, index, debug):
    current = prog[index]

    opcode = OpCode(current % 100)
    arity = ARITY[opcode]

    if debug: print(f"pointer: {index}")
    if debug: print(f"{prog[index : (index + 1 + arity)]}")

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
                args.append(Arg(mode, prog[index + i + 1]))

        case _:
            raise ValueError(f"Invalid opcode {opcode}")

    if debug: print(f"{opcode} ({opcode.value})\nargs: {args}")

    return index + 1 + arity, opcode, args


def get_arg(arg, prog):
    mode, value = arg
    if mode == Mode.VALUE:
        return value
    else:
        return prog[value]


def run_program(prog, inp=[], debug=False):
    outputs = []

    if debug: print(f"starting program: {prog}\n---")

    pointer = 0
    while True:
        pointer, opcode, args = parse_instruction(prog, pointer, debug)

        if opcode == OpCode.HALT:
            break
        else:
            match opcode:
                case OpCode.ADD:
                    prog[args[2].value] = get_arg(args[0], prog) + get_arg(args[1], prog)

                case OpCode.MULT:
                    prog[args[2].value] = get_arg(args[0], prog) * get_arg(args[1], prog)

                case OpCode.INP:
                    prog[args[0].value] = inp[0]

                case OpCode.OUTP:
                    out = get_arg(args[0], prog)
                    if (debug): print(f"=> {out}")
                    outputs.append(out)

                case OpCode.JMPT:
                    if get_arg(args[0], prog) != 0:
                        pointer = get_arg(args[1], prog)

                case OpCode.JMPF:
                    if get_arg(args[0], prog) == 0:
                        pointer = get_arg(args[1], prog)

                case OpCode.LT:
                    prog[args[2].value] = int(get_arg(args[0], prog) < get_arg(args[1], prog))

                case OpCode.EQ:
                    prog[args[2].value] = int(get_arg(args[0], prog) == get_arg(args[1], prog))

                case _:
                    raise ValueError(f"Invalid opcode {opcode}")

        if debug: print(f"program after: {prog}")
        if debug: print("===")

    return outputs[-1]
