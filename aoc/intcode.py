from collections import namedtuple
from enum import Enum

Arg = namedtuple("Arg", "mode value")


class Mode(Enum):
    ADDRESS = "0"
    VALUE = "1"


class OpCode(Enum):
    ADD = 1
    MULT = 2
    INP = 3
    OUTP = 4
    HALT = 99


ARITY = {
    OpCode.ADD  : 3,
    OpCode.MULT : 3,
    OpCode.INP  : 1,
    OpCode.OUTP : 1,
    OpCode.HALT : 0
}


def read_program(file):
    with open(file, "r") as f:
        return [int(x) for x in f.readline().rstrip().split(",")]


def parse_instruction(prog, index):
    current = prog[index]

    opcode = OpCode(current % 100)
    arity = ARITY[opcode]

    print(f"{prog[index : (index + 1 + arity)]}")

    match opcode:
        case OpCode.HALT:
            args = []
            modes = []

        case OpCode.ADD | OpCode.MULT | OpCode.INP | OpCode.OUTP:
            modes = current // 100
            print(f"numerical modes flag: {modes}")
            # if current == 1001: breakpoint()
            # assign modes to arguments with modes specified
            if modes:
                modes = [Mode(m) for m in str(modes)]
            else:
                modes = []
            print(f"list modes: {modes}")

            # missing modes are automatically assumed to be in "address mode"
            if len(modes) < arity:
                modes = [Mode.ADDRESS] * (arity - (len(modes))) + modes

            print(f"modes after arity matching: {modes}")

            modes = list(reversed(modes))

            print(f"modes after reordering: {modes}")

            # get values of arguments (except for the final one) given the modes
            args = []
            for i, mode in enumerate(modes):
                args.append(Arg(mode, prog[index + i + 1]))

        case _:
            raise ValueError(f"Invalid opcode {opcode}")

    print(f"{opcode} ({opcode.value})\nargs: {args}")
    return index + 1 + arity, opcode, args


def get_arg(arg, prog):
    mode, value = arg
    if mode == Mode.VALUE:
        return value
    else:
        return prog[value]


def run_program(prog, inp=[]):
    index = 0
    while True:
        index, opcode, args = parse_instruction(prog, index)

        if opcode == OpCode.HALT:
            break
        else:
            match opcode:
                case OpCode.ADD:
                    prog[args[2].value] = get_arg(args[0], prog) + get_arg(
                        args[1], prog
                    )

                case OpCode.MULT:
                    prog[args[2].value] = get_arg(args[0], prog) * get_arg(
                        args[1], prog
                    )

                case OpCode.INP:
                    prog[args[0].value] = inp[0]

                case OpCode.OUTP:
                    print(f"=> {get_arg(args[0], prog)}")

                case _:
                    raise ValueError(f"Invalid opcode {opcode}")

        print("===")

    return prog
