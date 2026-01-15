def read_program(file):
    with open(file, "r") as f:
        return [int(x) for x in f.readline().rstrip().split(",")]

def execute_program(prog):
    for i in range(0, len(prog), 4):
        opcode = prog[i]

        if opcode == 99:
            break
        else:
            addr1, addr2, target = prog[(i + 1):(i + 4)]
            match opcode:
                case 1:
                    prog[target] = prog[addr1] + prog[addr2]
                case 2:
                    prog[target] = prog[addr1] * prog[addr2]
                case _:
                    raise ValueError(f"Invalid opcode {opcode}")
    return prog

#==================================================
# part 1
#

example_a = execute_program(read_program("data/example_02a.txt"))
example_b = execute_program(read_program("data/example_02b.txt"))
example_c = execute_program(read_program("data/example_02c.txt"))
example_d = execute_program(read_program("data/example_02d.txt"))
example_e = execute_program(read_program("data/example_02e.txt"))

assert example_a == [3500,9,10,70,2,3,11,0,99,30,40,50]
assert example_b == [2,0,0,0,99]
assert example_c == [2,3,0,6,99]
assert example_d == [2,4,4,5,99,9801]
assert example_e == [30,1,1,4,2,5,6,0,99]

prog = read_program("data/full_02.txt")
prog[1], prog[2] = 12, 2
result = execute_program(prog)[0]

assert result == 3224742

print(f"Day 2, part 1 full result: {result}")

print("----------")

#==================================================
# part 2
#

orig_mem = read_program("data/full_02.txt")

result = None

for noun in range(100):
    if result: break

    for verb in range(100):
        mem = orig_mem.copy()
        mem[1], mem[2] = noun, verb
        mem = execute_program(mem)
        if mem[0] == 19690720:
            result = 100 * noun + verb
            break

assert result == 7960

print(f"Day 2, part 2 full result: {result}")

print("==========")
