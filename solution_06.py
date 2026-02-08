from collections import defaultdict, deque
from itertools import chain

from aoc import util


DAY = 6


def read_orbits(file):
    with open(file, "r") as f:
        return [l.strip().split(")") for l in f.readlines()]


#==================================================
# part 1
#

orbits = read_orbits(util.make_path(DAY, "example"))

def traverse(obj, orbits):
    orbiting = [o for _, o in orbits if _ == obj]
    if not orbiting:
        count = 1
    else:
        count = sum(1 + traverse(o, orbits) for o in orbiting)

    print(f"orbits for {obj} = {count}")
    return count

example_result1 = traverse("COM", orbits)


# bodies = set(chain.from_iterable(orbits))
# terminal = bodies - {b for b, _ in orbits}
# counter = defaultdict(int, {x: 0 for x in terminal})
# 
# queue = deque(orbits)
# while queue:
#     x, y = queue.popleft()
# 
#     print(f"processing {(x, y)}...")
#     if y in counter.keys():
#         print(f"found {y} with value {counter[y]}")
#         counter[x] += (counter[y] + 1)
#         print(f"{x} now has value {counter[x]}")
#     else:
#         print(f"f{(x, y)} will be processed later...")
#         queue.append((x, y))


#assert example_result1 == ...

print(f"Day {DAY}, part 1 example result: {example_result1}")

full_result1 = ...

#assert full_result1 == ...

print(f"Day {DAY}, part 2 full result: {full_result1}")


#==================================================
# part 2
#

example_result2 = ...

#assert example_result2 == ...

print(f"Day {DAY}, part 2 example result: {example_result2}")

full_result2 = ...

#assert full_result2 == ...

print(f"Day {DAY}, part 2 full result: {full_result2}")
