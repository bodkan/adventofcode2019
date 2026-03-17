#!/usr/bin/env awk -f

BEGIN {
    FS = ""

    PI = atan2(0, -1)
}

function abs(x) {
    return x < 0 ? -x : x
}

function print_map(map, ___, i, j) {
    # print column numbers first
    printf("  ")
    for (i = 0; i < NF; i++) printf("%d", i % 10)
    printf("\n +")
    for (i = 0; i < NF; i++) printf("-", i % 10)
    print ""

    for (j = 0; j < NR; j++) {
        # print the current row number
        printf("%d|", j)

        # then print the contents of that row
        for (i = 0; i < NF; i++) {
            printf("%s", map[i, j])
        }

        print ""
    }
}

# Find the maximum number of visible asteroids across all candidates
# (Part 1 solution)
function find_optimal(counts, result, ___, i, j) {
    for (i = 0; i < NF; i++) {
        for (j = 0; j < NR; j++) {
            if (counts[i, j] > result["maximum"]) {
                result["maximum"] = counts[i, j]
                result["i"] = i
                result["j"] = j
            }
        }
    }
}

# Count asteroids reachable from all possible candidate asteroids
function count_all(map, counts, ___, i, j) {
    for (i = 0; i < NF; i++) {
        for (j = 0; j < NR; j++) {
            if (map[i, j] == "#") {
                counts[i, j] = count_one(map, i, j)
            }
        }
    }
}

# Count asteroids visible from the asteroid at (x, y)
function count_one(map, x, y, ___, i, j, angles, alpha) {
    for (i = 0; i < NF; i++) {
        for (j = 0; j < NR; j++) {
            if (x == i && y == j) continue
            if (map[i, j] == "#") {
                alpha = atan2(y - j, x - i)
                angles[alpha] += 1
            }
        }
    }
    return length(angles)
}

# Convert cartesian coordinates to 360 degree angle (assuming that
# the "up" direction representes 0 degree angle)
function compute_angle(x, y) {
    deg = -(atan2(y, x) - PI / 2) * 180 / PI
    angle = (deg >= 0) ? deg : 360 - abs(deg)
    return angle
}

# Compute angles and distances of asteroids relative to asteroid at (x, y)
function scan_targets(map, x, y, angles, distances, ___, i, j) {
    for (i = 0; i < NF; i++) {
        for (j = 0; j < NR; j++) {
            if (i == x && j == y) continue
            if (map[i, j] == "#") {
                dx = i - x
                dy = y - j
                angles[i "," j] = compute_angle(dx, dy)
                distances[i "," j] = sqrt(dx * dx + dy * dy)
            }
        }
    }
}

# Find the closest asteroid at the next angle
function find_target(angles, distances, target, ___, i, min_angle, min_dist, min_i) {
    min_angle = "INF"
    min_dist = "INF"

    # first find the next angle of an asteroid in the clockwise direction
    for (i in angles) {
        if (angles[i] > target["angle"] && angles[i] <= min_angle) {
            min_angle = angles[i]
        }
    }

    # if no such angle has been found, reset the loop back to 0 degree angle
    if (min_angle == "INF") {
        target["angle"] = -1
        for (i in angles) {
            if (angles[i] > target["angle"] && angles[i] <= min_angle) {
                min_angle = angles[i]
            }
        }
    }

    # find the closest asteroid at that distance
    for (i in angles) {
        if (angles[i] == min_angle && distances[i] < min_dist) {
            min_dist = distances[i]
            min_i = i
        }
    }

    # delete the chosen target asteroid
    delete angles[min_i]
    delete distances[min_i]

    target["coord"] = min_i
    target["angle"] = min_angle
}

# Vaporize asteroids in a circular loop, returning the coordinates of
# the N-th asteroid (Part 2 solution)
function vaporize(angles, distances, N, final, ___, n) {
    target["angle"] = -1

    for (;;) {
        find_target(angles, distances, target)
        if (++n == N) break
    }

    # split the hashmap key string back to the original coordinates
    split(target["coord"], final, ",")
}

# Read each line of the asteroid map
{
    for (i = 0; i < NF; i++) {
        map[i, NR - 1] = $(i + 1)
    }
}

END {
    count_all(map, counts)
    find_optimal(counts, result)
    print "Part 1:", result["maximum"]

    scan_targets(map, result["i"], result["j"], angles, distances)
    vaporize(angles, distances, 200, final)
    print "Part 2:", final[1] * 100 + final[2]
}
