from aoc import intcode, util

DAY = 5


# ==================================================
# part 1
#

program = intcode.read_program(util.make_path(DAY, "full"))
full_result1 = intcode.run_program(program, input=1)

assert full_result1 == 13933662

print(f"Day {DAY}, part 2 full result: {full_result1}")


# ==================================================
# part 2
#

# is a given number equal to 8? (position mode)
program = intcode.read_program(util.make_path(DAY, "example", "a"))
assert intcode.run_program(program, input=8) == 1
assert intcode.run_program(program, input=30) == 0
assert intcode.run_program(program, input=3) == 0
assert intcode.run_program(program, input=1) == 0

# is a given number less than 8? (immediate mode)
program = intcode.read_program(util.make_path(DAY, "example", "b"))
assert intcode.run_program(program, input=8) == 0
assert intcode.run_program(program, input=42) == 0
assert intcode.run_program(program, input=7) == 1
assert intcode.run_program(program, input=-1) == 1

# is a given number equal to 8? (position mode)
program = intcode.read_program(util.make_path(DAY, "example", "c"))
assert intcode.run_program(program, input=8) == 1
assert intcode.run_program(program, input=30) == 0
assert intcode.run_program(program, input=3) == 0
assert intcode.run_program(program, input=1) == 0

# is a given number less than 8? (immediate mode)
program = intcode.read_program(util.make_path(DAY, "example", "d"))
assert intcode.run_program(program, input=8) == 0
assert intcode.run_program(program, input=42) == 0
assert intcode.run_program(program, input=7) == 1
assert intcode.run_program(program, input=-1) == 1

# is input zero? (position mode)
program = intcode.read_program(util.make_path(DAY, "example", "e"))
assert intcode.run_program(program, input=0) == 0
assert intcode.run_program(program, input=-100) == 1
assert intcode.run_program(program, input=100) == 1

# is input zero? (immediate mode)
program = intcode.read_program(util.make_path(DAY, "example", "f"))
assert intcode.run_program(program, input=0) == 0
assert intcode.run_program(program, input=-100) == 1
assert intcode.run_program(program, input=100) == 1

# output 999 if the input value is below 8, output 1000 if the input value is
# equal to 8, or output 1001 if the input value is greater than 8
program = intcode.read_program(util.make_path(DAY, "example", "g"))
assert intcode.run_program(program, input=-7) == 999
assert intcode.run_program(program, input=7) == 999
assert intcode.run_program(program, input=8) == 1000
assert intcode.run_program(program, input=8) == 1000
assert intcode.run_program(program, input=9) == 1001
assert intcode.run_program(program, input=90) == 1001

program = intcode.read_program(util.make_path(DAY, "full"))

full_result2 = intcode.run_program(program, input=5)
assert full_result2 == 2369720

print(f"Day {DAY}, part 2 full result: {full_result2}")
