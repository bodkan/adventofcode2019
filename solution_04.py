from itertools import groupby


DAY = 4


#==================================================
# part 1
#

def is_monotonic(digits):
    return all(pair[0] <= pair[1] for pair in zip(digits[:-1], digits[1:]))

def has_double(digits):
    return any(pair[0] == pair[1] for pair in zip(digits[:-1], digits[1:]))
    
start, stop = 136760, 595730

counter = 0
for number in range(start, stop + 1):
    digits = [int(i) for i in list(str(number))]

    if is_monotonic(digits) and has_double(digits):
        counter += 1

full_result1 = counter

assert full_result1 == 1873

print(f"Day {DAY}, part 2 full result = {full_result1}")


#==================================================
# part 2
#


def has_valid_double(digits):
    consecutive_pairs = [(k, len(list(v))) for k, v in groupby(zip(digits[:-1], digits[1:]))]
    valid_pairs = [pair[0] == pair[1] and n == 1 for pair, n in consecutive_pairs]
    return any(valid_pairs)

counter = 0
for number in range(start, stop + 1):
    digits = [int(i) for i in list(str(number))]

    if is_monotonic(digits) and has_valid_double(digits):
        counter += 1

full_result2 = counter

assert full_result2 == 1264

print(f"Day {DAY}, part 2 result = {full_result2}")
