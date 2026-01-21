from dataclasses import dataclass
from enum import Enum


class Mode(Enum):
    """Two modes of argument values"""
    ADDRESS = "0"
    VALUE = "1"


@dataclass
class Argument:
    """A "type" indicating the mode and value of a single argument"""
    mode: Mode
    value: int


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


def read_program(file):
    """ Read an IntCode program as a plain list of integer values"""
    with open(file, "r") as f:
        return [int(x) for x in f.readline().rstrip().split(",")]


def parse_instruction(prg, pointer, debug):
    """Parse out the next instruction in the IntCode program, starting from
    the given pointer. Return tuple of (next_pointer, OpCode, Arguments).
    """
    current = prg[pointer]

    opcode = OpCode(current % 100)
    arity = ARITY[opcode]

    if debug: print(f"program pointer: {pointer}")
    if debug: print(f"current chunk: {prg[pointer : (pointer + 1 + arity)]}")

    if opcode == OpCode.HALT:
        args = []
        modes = []
    else:
        modes = current // 100

        if modes:
            modes = [Mode(m) for m in str(modes)]
        else:
            modes = []

        # missing modes are automatically assumed to be in ADDRESS mode
        if len(modes) < arity:
            modes = [Mode.ADDRESS] * (arity - (len(modes))) + modes

        # opcodes for 'assignment' instructions will have the mode of the
        # final argument as VALUE regardless (so that the assignment operation
        # works with the generic get() function)
        if opcode in (OpCode.ADD, OpCode.MULT, OpCode.INP, OpCode.LT, OpCode.EQ):
            modes[0] = Mode.VALUE

        # get values of arguments given their modes
        args = []
        for i, mode in enumerate(reversed(modes)):
            args.append(Argument(mode, prg[pointer + i + 1]))

    if debug: print(f"{opcode} ({opcode.value})\nargs: {args}")

    return pointer + 1 + arity, opcode, args


def get(arg, prg):
    """Extract the value of the given argument from the IntCode program"""
    if arg.mode == Mode.VALUE:
        return arg.value
    else:
        return prg[arg.value]


def run_program(program, input=None, debug=False):
    """Run the given IntCode program"""
    # because IntCode modifies itself during runtime, first make the copy
    # of the original program in the local scope
    prg = program[:]
    if debug: print(f"program: {prg}")

    output = None
    pointer = 0

    while True:
        pointer, opcode, args = parse_instruction(prg, pointer, debug)

        if opcode == OpCode.HALT:
            break
        else:
            match opcode:
                case OpCode.ADD:
                    prg[get(args[2], prg)] = get(args[0], prg) + get(args[1], prg)

                case OpCode.MULT:
                    prg[get(args[2], prg)] = get(args[0], prg) * get(args[1], prg)

                case OpCode.INP:
                    prg[get(args[0], prg)] = input

                case OpCode.OUTP:
                    output = get(args[0], prg)
                    if (debug): print(f"=> {output}")

                case OpCode.JMPT:
                    if get(args[0], prg) != 0:
                        pointer = get(args[1], prg)

                case OpCode.JMPF:
                    if get(args[0], prg) == 0:
                        pointer = get(args[1], prg)

                case OpCode.LT:
                    prg[get(args[2], prg)] = int(get(args[0], prg) < get(args[1], prg))

                case OpCode.EQ:
                    prg[get(args[2], prg)] = int(get(args[0], prg) == get(args[1], prg))

                case _:
                    raise ValueError(f"Invalid opcode {opcode}")

        if debug: print("===")

    return output
