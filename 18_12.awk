#!/usr/bin/env awk -f

BEGIN {
    FS = ""

    # all possible symbols which can be encountered on a map
    CURRENT = "@"
    EMPTY = "."
    WALL  = "#"
    split("ABCDEFGHJIKLMNOPQRSTUVWXYZ", arr, ""); for (i in arr) DOORS[arr[i]]
    split("abcdefghjiklmnopqrstuvwxyz", arr, ""); for (i in arr) KEYS[arr[i]]
}

{
    for (i = 1; i <= NF; i++) {
        map[i - 1 "," NR - 1] = $i
        # mark the start location
        if ($i == CURRENT) {
            START["x"] = i - 1
            START["y"] = NR - 1
        }
        if ($i in KEYS) TOTAL++
    }
}

function copy_map(orig, copy) {
    for (i in orig) {
        copy[i] = orig[i]
    }
}

function draw_map(map, collected, ___, elem, xy, dimx, dimy, x, y, i) {
    print "==========\nCurrent map:\n"

    # first get the dimensions of the map...
    for (elem in map) {
        split(elem, xy, ",")
        if (xy[1] >= dimx) dimx = xy[1]
        if (xy[2] >= dimy) dimy = xy[2]
    }

    # ... and then print the map
    printf("  "); for (x = 0; x <= dimx; x++) printf("%d", x % 10); print ""
    for (y = 0; y <= dimy; y++) {
        printf("%d ", y % 10)
        for (x = 0; x <= dimx; x++) {
            printf("%s", map[x "," y])
        }
        print ""
    }

    print ""
}

# Add the space at the given coordinated to the queue
# if it hasn't been visited yet
function queue_next(x, y, map, visited, queue, i, ___, xy, n, j) {
    xy = x "," y

    if (map[xy] == WALL) return

    if (DEBUG >= 3) {
        printf("  Location %s has %c, already visited: %s\n", xy, map[xy], (xy in visited) ? "YES" : "NO")
    }

    if (xy in visited) {
        return
    } else {
        n = queue["n"]
        queue[n, "x"] = x
        queue[n, "y"] = y
        queue[n, "steps"] = queue[i, "steps"] + 1

        queue[n, "ncollected"] = queue[i, "ncollected"]
        for (j = 0; j < queue[i, "ncollected"]; j++) {
            queue[n, "collected", j] = queue[i, "collected", j]
        }

        queue[n, "nrequired"] = queue[i, "nrequired"]
        for (j = 0; j < queue[i, "nrequired"]; j++) {
            queue[n, "required", j] = queue[i, "required", j]
        }

        queue["n"]++
    }
}

function find_reachable(map, origin, reachable,
                        ___,
                        queue, start, stop, i, j, n, visited, x, y, steps) {
    if (DEBUG >= 2) {
        printf("Finding reachable from (%d,%d) %c\n", origin["x"], origin["y"], map[origin["x"] "," origin["y"]])
    }

    # initialize the queue with the starting location
    queue[0, "x"] = origin["x"]
    queue[0, "y"] = origin["y"]
    queue[0, "steps"] = 0
    queue[0, "ncollected"] = 0
    queue[0, "nrequired"] = 0
    queue["n"] = 1

    # start and stop indices within the growing queue
    start = 0; stop = 1

    for (;;) {
        if (start == queue["n"]) {
            if (DEBUG >= 3) print "-----\nQueue is completely processed!\n-----"
            break
        }

        for (i = start; i < stop; i++) {
            # get a location from the queue
            x = queue[i, "x"]
            y = queue[i, "y"]
            steps = queue[i, "steps"]
            # mark it as visited
            visited[x "," y] = 1

            if (DEBUG >= 3) {
                printf("-----\nProcessing (%s,%s) at steps %d with %d keys...\n",
                       x, y, steps, queue[i, "ncollected"])
            }

            # if a key was found, add it to destinations and mark it for follow-up steps
            if (map[x "," y] in KEYS) {
                n = int(queue[i, "ncollected"])
                queue[i, "collected", n] = map[x "," y]
                queue[i, "ncollected"]++
                if (DEBUG >= 3) printf("  Collected a key here (#%d: %c)!\n", n, queue[i, "collected", n])
            }
            # if a door was encountered, mark its corresponding key for follow-up steps
            if (map[x "," y] in DOORS) {
                n = int(queue[i, "nrequired"])
                queue[i, "required", n] = tolower(map[x "," y])
                queue[i, "nrequired"]++
                if (DEBUG >= 3) printf("  A key required here (#%d: %c)!\n", n, queue[i, "required", n])
            }

            queue_next(x,     y - 1, map, visited, queue, i)
            queue_next(x,     y + 1, map, visited, queue, i)
            queue_next(x - 1, y,     map, visited, queue, i)
            queue_next(x + 1, y,     map, visited, queue, i)
        }

        start = stop; stop = queue["n"]
    }

    for (i = 0; i < queue["n"]; i++) {
        x = queue[i, "x"]
        y = queue[i, "y"]
        symbol = map[x "," y]

        if (!(symbol in KEYS)) continue

        steps = queue[i, "steps"]
        ncollected = queue[i, "ncollected"]
        nrequired = queue[i, "nrequired"]

        n = reachable["n"]
        reachable[n, "x"] = x
        reachable[n, "y"] = y
        reachable[n, "symbol"] = symbol
        reachable[n, "ncollected"] = ncollected
        reachable[n, "nrequired"] = nrequired

        if (DEBUG >= 2) printf("(%d,%d)\t%c\t%5d steps", x, y, symbol, steps)

        if (ncollected > 0) {
            if (DEBUG >= 2) printf("\tcollected ")
            for (j = 0; j < ncollected; j++) {
                if (DEBUG >= 2) printf("%c ", queue[i, "collected", j])
                reachable[n, "collected", j] = queue[i, "collected", j]
            }
        }

        if (nrequired > 0) {
            if (DEBUG >= 2) printf("\trequired ")
            for (j = 0; j < nrequired; j++) {
                if (DEBUG >= 2) printf("%c ", queue[i, "required", j])
                reachable[n, "required", j] = queue[i, "required", j]
            }
        }

        print ""

        reachable["n"]++
    }
}

#function find_shortest(map, x, y, collected, steps,
#                       ___,
#                       keys, i, nextx, nexty, nextsteps, best, result) {
#    if (DEBUG) draw_map(map, collected, remaining)
#
#    if (length(collected) == TOTAL) {
#        print "=========="
#        print "Found all keys in", steps, "steps!"
#        print "=========="
#        return steps
#    }
#
#    # find all keys reachable from the current location
#    find_reachable(map, x, y, keys, collected)
#
#    best = "INF"
#
#    for (i = 0; i < keys["n"]; i++) {
#        nextx = keys[i, "x"]
#        nexty = keys[i, "y"]
#        nextsteps = steps + keys[i, "steps"]
#
#        # modify the current state before delving in recursion
#        map[nextx "," nexty] = CURRENT
#        map[x "," y] = EMPTY
#        collected[keys[i, "symbol"]]
#
#        result = find_shortest(map, nextx, nexty, collected, nextsteps)
#        if (result < best) {
#            best = result
#        }
#
#        # restore the state prior to the recursion
#        delete collected[keys[i, "symbol"]]
#        map[nextx "," nexty] = keys[i, "symbol"]
#        map[x "," y] = CURRENT
#    }
#
#    return best
#}

END {
    if (DEBUG) draw_map(map)

    start["x"] = START["x"]
    start["y"] = START["y"]
    find_reachable(map, start)
 
    # example a
#
#    if (DEBUG) draw_map(map)
#    start["x"] = 1
#    start["y"] = 1
#    find_reachable(map, start, destinations)

    # example b

    if (DEBUG) draw_map(map)
    start["x"] = 5
    start["y"] = 1
    find_reachable(map, start)

    if (DEBUG) draw_map(map)
    start["x"] = 11
    start["y"] = 1
    find_reachable(map, start)

#     result = find_shortest(map, START["x"], START["y"], collected, 0)
#     print "Part 1:", result
#
#    print "====="
#    printf("Keys (%d total): ", keys["n"])
#    for (i = 0; i < keys["n"]; i++) printf("%s(%d) ", map[keys[i, "x"] "," keys[i, "y"]], keys[i, "steps"])
#    print ""
#    printf("Doors (%d total): ", doors["n"])
#    for (i = 0; i < doors["n"]; i++) printf("%s(%d) ", map[doors[i, "x"] "," doors[i, "y"]], doors[i, "steps"])
#    print ""
}
