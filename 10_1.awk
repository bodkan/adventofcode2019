#! /usr/bin/awk -f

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

# Count asteroids visible unobstructed from a given asteroid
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

function compute_angle(x, y) {
    deg = -(atan2(y, x) - PI / 2) * 180 / PI
    angle = (deg >= 0) ? deg : 360 - abs(deg)
    #printf("%.1f\t%.1f\t%f\t%f\n", x, y, deg, angle)
    return angle
}

function collect_angles() {
    compute_angle(0, 1)
    compute_angle(0.5, 0.5)
    compute_angle(1, 0)
    compute_angle(0.5, -0.5)
    compute_angle(0, -1)
    compute_angle(-0.5, -0.5)
    compute_angle(-1, 0)
    compute_angle(-0.5, 0.5)
}

function scan_targets(map, x, y, angles, distances, ___, i, j) {
    if (DEBUG) printf("Angles and distances to asteroids around (%d,%d):\n", x, y)

    for (i = 0; i < NF; i++) {
        for (j = 0; j < NR; j++) {
            if (i == x && j == y) continue
            if (map[i, j] == "#") {
                dx = i - x
                dy = y - j
                coord = i "," j
                angles[coord] = compute_angle(dx, dy)
                distances[coord] = sqrt(dx * dx + dy * dy)
                printf("(%s)\t%d\t%d\t%f\t%f\n", coord, dx, dy, angles[coord], distances[coord])
            }
        }
    }
}

function find_target(angles, distances, target, ___, i, min_angle, min_distance, min_i) {
    min_angle = "INF"
    min_distance = "INF"

    if (DEBUG) {
        printf("Remaining targets: %d\n", length(angles))
        printf("Looking for target at angle > %.3f\n", target["angle"])
    }

    # first find the next angle of an asteroid in the clockwise direction
    min_angle = "INF"
    for (i in angles) {
        if (angles[i] > target["angle"] && angles[i] <= min_angle) {
            min_angle = angles[i]
        }
    }

    # if no such angle has been found, reset the loop
    if (min_angle == "INF") {
        target["angle"] = -1
        for (i in angles) {
            if (angles[i] > target["angle"] && angles[i] < min_angle && distances[i] < min_distance) {
                min_angle = angles[i]
            }
        }
    }

    # find the closest asteroid at that distance
    min_distance = "INF"
    for (i in angles) {
        if (angles[i] == min_angle && distances[i] < min_distance) {
            min_distance = distances[i]
            target_i = i
        }
    }

    if (DEBUG) printf("Next to vaporize: (%s) (angle %f at %f distance)\n",
                      target_i, min_angle, min_distance)

    # delete that asteroid
    delete angles[target_i]
    delete distances[target_i]

    target["coord"] = target_i
    target["angle"] = min_angle
}

function vaporize(angles, distances, N, final, ___, n) {
    target["angle"] = -1
    n = 0
    while (length(angles) > 0) {
        n++
        if (DEBUG) printf("Vaporizing #%d...\n", n)
        find_target(angles, distances, target)
        if (n == N) break
    }

    split(target["coord"], final, ",")
}

{
    for (i = 0; i < NF; i++) {
        map[i, NR - 1] = $(i + 1)
    }
}

END {
    print_map(map)
    count_all(map, counts)
    find_optimal(counts, result)
    print "Part 1:", result["maximum"], result["i"], result["j"]

    scan_targets(map, result["i"], result["j"], angles, distances)
    #scan_targets(map, 1, 0 angles, distances)
    vaporize(angles, distances, 200, final)
    print "Part 2:", final[1] * 100 + final[2]
}
