from itertools import groupby


DAY = 4


#==================================================
# part 1
#

def is_monotonic(pairs):
    return all(a <= b for a, b in pairs)

def has_double(pairs):
    return any(a == b for a, b in pairs)
    
start, stop = 136760, 595730

counter = 0
for number in range(start, stop + 1):
    digits = [int(i) for i in list(str(number))]
    pairs = list(zip(digits[:-1], digits[1:]))

    if is_monotonic(pairs) and has_double(pairs):
        counter += 1

full_result1 = counter

assert full_result1 == 1873

print(f"Day {DAY}, part 2 full result = {full_result1}")


#==================================================
# part 2
#


def has_valid_double(pairs):
    groups = [(k, len(list(v))) for k, v in groupby(pairs)]
    valid_pairs = [a == b and n == 1 for (a, b), n in groups]
    return any(valid_pairs)

counter = 0
for number in range(start, stop + 1):
    digits = [int(i) for i in list(str(number))]
    pairs = list(zip(digits[:-1], digits[1:]))

    if is_monotonic(pairs) and has_valid_double(pairs):
        counter += 1

full_result2 = counter

assert full_result2 == 1264

print(f"Day {DAY}, part 2 result = {full_result2}")
