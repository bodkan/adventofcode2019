import math

def read_masses(path):
    with open(path, "r") as f:
        return [int(line.strip()) for line in f.readlines()]

def compute_fuel(masses):
    return [math.floor(m / 3) - 2 for m in masses]

#==================================================
# part 1
#

example_mass1 = read_masses("data/example_01.txt")
example_fuel1 = compute_fuel(example_mass1)
example_result1 = sum(example_fuel1)

assert example_result1 == 34241

print(f"Day 1, part 1 example result: {example_result1}")

full_mass1 = read_masses("data/full_01.txt")
full_fuel1 = compute_fuel(full_mass1)
full_result1 = sum(full_fuel1)

assert full_result1 == 3216868

print(f"Day 1, part 2 full result: {full_result1}")

print("----------")

#==================================================
# part 2
#

from collections import deque

def compute_all(fuel):
    """Compute fuel needed for fuel needed for fuel needed for fuel..."""
    total = sum(fuel)

    # put initial fuel values into a queue...
    queue = deque(fuel)
    while queue:
        # ... then compute the fuel required for the current fuel amount...
        f = queue.popleft()
        f_ = math.floor(f  / 3) - 2

        # ... and add that fuel to the queue and the total fuel amount
        if f_ > 0:
            queue.append(f_)
            total += f_


    return total

example_result2 = compute_all(example_fuel1)

assert example_result2 == 51316

print(f"Day 1, part 2 example result: {example_result2}")

full_result2 = compute_all(full_fuel1)

assert full_result2 == 4822435

print(f"Day 1, part 2 full result: {full_result2}")

print("==========")
