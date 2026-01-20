from aoc import intcode, util

DAY = 5


# ==================================================
# part 1
#

# prog = intcode.read_program(util.make_path(DAY, "example"))
# intcode.run_program(prog)
# example_result1 = ...

# assert example_result1 == ...

# print(f"Day {DAY}, part 1 example result: {example_result1}")

prog = intcode.read_program(util.make_path(DAY, "full"))
full_result1 = intcode.run_program(prog, inp=[1], debug=False)

assert sum(full_result1[:-1]) == 0
assert full_result1[-1] == 13933662

print(f"Day {DAY}, part 2 full result: {full_result1[-1]}")


# ==================================================
# part 2
#

example_result2 = ...

# assert example_result2 == ...

print(f"Day {DAY}, part 2 example result: {example_result2}")

full_result2 = ...

# assert full_result2 == ...

print(f"Day {DAY}, part 2 full result: {full_result2}")
