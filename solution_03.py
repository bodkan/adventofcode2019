from collections import namedtuple
import math

from aoc import util


DAY = 3


Point = namedtuple("Point", "x y")


def read_wires(path):
    with open(path, "r") as f:
        text = f.readlines()

        wire1 = [(token[0], int(token[1:])) for token in text[0].strip().split(",")]
        wire2 = [(token[0], int(token[1:])) for token in text[1].strip().split(",")]

        return wire1, wire2


def compose_segments(wire):
    segments = []

    start = Point(x=0, y=0) 
    for dir, n in wire:
        match dir:
            case "R": end = start.x + n, start.y
            case "L": end = start.x - n, start.y
            case "U": end = start.x,     start.y + n
            case "D": end = start.x,     start.y - n

        end = Point(*end)
        segments.append((start, end))

        start = end

    return segments


def sort_segments(segments):
    horiz, vert = [], []

    for start, end in segments:
        if start.x == end.x:
            s, e = (start, end) if start.y < end.y else (end, start)
            vert.append((Point(*s), Point(*e)))
        elif start[1] == end[1]:
            s, e = (start, end) if start.x < end.x else (end, start)
            horiz.append((Point(*s), Point(*e)))
        else:
            raise ValueError("Only horizontal or vertical segments are valid")

    horiz = sorted(horiz, key=lambda p: p[0].y)
    vert = sorted(vert, key=lambda p: p[0].x)

    return horiz, vert


def find_cross(horiz, vert):
    crosses = []

    for h in horiz:
        for v in vert:
            if h[0].x <= v[0].x and v[0].x <= h[1].x and v[0].y <= h[0].y and h[0].y <= v[1].y:
                p = Point(x=v[0].x, y=h[0].y)
                if p.x != 0 and p.y != 0:
                    crosses.append(p)

    return crosses


def find_solution(path):
    wires = read_wires(path)

    segments1 = compose_segments(wires[0])
    segments2 = compose_segments(wires[1])

    horiz1, vert1 = sort_segments(segments1)
    horiz2, vert2 = sort_segments(segments2)

    cross1 = find_cross(horiz1, vert2)
    cross2 = find_cross(horiz2, vert1)

    dist = [abs(c.x) + abs(c.y) for c in cross1 + cross2]

    return min(dist)


#==================================================
# part 1
#

example_a = find_solution(util.make_path(DAY, "example", suffix="a"))
assert example_a == 6

example_b = find_solution(util.make_path(DAY, "example", suffix="b"))
assert example_b == 159

example_c = find_solution(util.make_path(DAY, "example", suffix="c"))
assert example_c == 135

full_result1 = find_solution(util.make_path(DAY, "full"))

#assert full_result1 == ...

print(f"Day 1, part 2 full result: {full_result1}")

print("----------")

#==================================================
# part 2
#

example_result2 = ...

assert example_result2 == ...

print(f"Day 1, part 2 example result: {example_result2}")

full_result2 = ...

assert full_result2 == ...

print(f"Day 1, part 2 full result: {full_result2}")

print("==========")
