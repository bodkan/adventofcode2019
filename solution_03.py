from collections import namedtuple
import math

from aoc import util


DAY = 3


Point = namedtuple("Point", "x y")
Line = namedtuple("Line", "start end dir")


def read_wires(file):
    with open(file, "r") as f:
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
        segments.append(Line(start=start, end=end, dir=dir))

        start = end

    return segments


def sort_segments(segments):
    horiz, vert = [], []

    for start, end, dir in segments:
        if start.x == end.x:
            s, e = (start, end) if start.y < end.y else (end, start)
            vert.append(Line(start=Point(*s), end=Point(*e), dir=dir))
        elif start.y == end.y:
            s, e = (start, end) if start.x < end.x else (end, start)
            horiz.append(Line(start=Point(*s), end=Point(*e), dir=dir))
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


def find_closest(file):
    wire1, wire2 = read_wires(file)

    segments1 = compose_segments(wire1)
    segments2 = compose_segments(wire2)

    horiz1, vert1 = sort_segments(segments1)
    horiz2, vert2 = sort_segments(segments2)

    cross1 = find_cross(horiz1, vert2)
    cross2 = find_cross(horiz2, vert1)

    dist = [abs(c.x) + abs(c.y) for c in cross1 + cross2]

    return min(dist)


#==================================================
# part 1
#

example_a = find_closest(util.make_path(DAY, "example", suffix="a"))
assert example_a == 6

example_b = find_closest(util.make_path(DAY, "example", suffix="b"))
assert example_b == 159

example_c = find_closest(util.make_path(DAY, "example", suffix="c"))
assert example_c == 135

full_result1 = find_closest(util.make_path(DAY, "full"))

assert full_result1 == 1084

print(f"Day 1, part 1 result = {full_result1}")

print("----------")


#==================================================
# part 2
#

def trace_steps(segments, crosses):
    finished_steps = dict()
    buildup_steps = {c: [] for c in crosses}
    
    for start, end, dir in segments:
        length = abs(start.x - end.x) + abs(start.y - end.y)

        for cross in crosses:
            if cross in finished_steps.keys():
                continue

            match dir:
                case "R" if cross.y == start.y and (start.x <= cross.x and cross.x <= end.x):
                    finished_steps[cross] = buildup_steps[cross] + [length - abs(end.x - cross.x)]
                    del buildup_steps[cross]
                case "L" if cross.y == start.y and (end.x <= cross.x and cross.x <= start.x):
                    finished_steps[cross] = buildup_steps[cross] + [length - abs(end.x - cross.x)]
                    del buildup_steps[cross]
                case "U" if cross.x == start.x and (start.y <= cross.y and cross.y <= end.y):
                    finished_steps[cross] = buildup_steps[cross] + [length - abs(end.y - cross.y)]
                    del buildup_steps[cross]
                case "D" if cross.x == start.x and (end.y <= cross.y and cross.y <= start.y):
                    finished_steps[cross] = buildup_steps[cross] + [length - abs(end.y - cross.y)]
                    del buildup_steps[cross]
                case _:
                    buildup_steps[cross].append(length)

    return finished_steps

def minimize_steps(file):
    wire1, wire2 = read_wires(file)

    segments1 = compose_segments(wire1)
    segments2 = compose_segments(wire2)

    horiz1, vert1 = sort_segments(segments1)
    horiz2, vert2 = sort_segments(segments2)

    crosses = find_cross(horiz1, vert2) + find_cross(horiz2, vert1)

    traces1 = trace_steps(segments1, crosses)
    traces2 = trace_steps(segments2, crosses)

    steps = [sum(traces1[cross]) + sum(traces2[cross]) for cross in crosses]

    return min(steps)

example_a = minimize_steps(util.make_path(DAY, "example", suffix="a"))
assert example_a == 30

example_b = minimize_steps(util.make_path(DAY, "example", suffix="b"))
assert example_b == 610

example_c = minimize_steps(util.make_path(DAY, "example", suffix="c"))
assert example_c == 410

full_result2 = minimize_steps(util.make_path(DAY, "full"))

#assert full_result2 == ...

print(f"Day 1, part 2 result = {full_result2}")

print("==========")
