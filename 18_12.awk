#!/usr/bin/env awk -f

BEGIN {
    FS = ""
    CURRENT = "@"
    EMPTY = "."
    WALL  = "#"
}

{
    for (i = 1; i <= NF; i++) {
        map[i - 1 "," NR - 1] = $i
        # record doors and keys
        if ($i != CURRENT && $i != EMPTY && $i != WALL) {
            if ($i == toupper($i)) {
                DOORS[$i]
            } else {
                KEYS[$i]
            }
        }
    }
}

function draw_map(map, collected, ___, elem, dimx, dimy, x, y, i) {
    print "==========\nCurrent map:\n"

    printf("  "); for (x = 0; x < NF; x++) printf("%d", x % 10); print ""
    for (y = 0; y < NR; y++) {
        printf("%d ", y % 10)
        for (x = 0; x < NF; x++) {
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

# Find coordinates of the given symbol on the map
function find_symbol(map, symbol, xy, ___, x, y) {
    delete xy
    for (y = 0; y < NR; y++) {
        for (x = 0; x < NF; x++) {
            if (map[x "," y] == symbol) {
                xy["x"] = x
                xy["y"] = y
                break
            }
            if (length(xy) > 0) break
        }
    }
}

# Find all paths from the given (x,y) coordinate to all keys
function find_reachable(map, x, y, pairs, paths,
                        ___,
                        queue, coord, start, stop, i, j, n, visited, steps) {
    if (DEBUG >= 2) {
        printf("Finding reachable from (%d,%d) %c\n", x, y, map[x "," y])
    }

    # initialize the queue with the starting location
    queue[0, "x"] = x
    queue[0, "y"] = y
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

        if (!(symbol in KEYS) || i == 0) continue

        steps = queue[i, "steps"]
        ncollected = queue[i, "ncollected"]
        nrequired = queue[i, "nrequired"]

        n = int(paths["count"])
        paths[n, "x"] = x
        paths[n, "y"] = y
        paths[n, "symbol"] = symbol
        paths[n, "ncollected"] = ncollected
        paths[n, "nrequired"] = nrequired

        from = map[queue[0, "x"] "," queue[0, "y"]]
        pairs[from, symbol, "index"] = n

        if (DEBUG >= 2) printf("#%d (%d,%d)\t%c\t%5d steps", n, x, y, symbol, steps)

        if (ncollected > 0) {
            if (DEBUG >= 2) printf("\tcollected ")
            for (j = 0; j < ncollected; j++) {
                if (DEBUG >= 2) printf("%c ", queue[i, "collected", j])
                paths[n, "collected", j] = queue[i, "collected", j]
            }
        }

        if (nrequired > 0) {
            if (DEBUG >= 2) printf("\trequired ")
            for (j = 0; j < nrequired; j++) {
                if (DEBUG >= 2) printf("%c ", queue[i, "required", j])
                paths[n, "required", j] = queue[i, "required", j]
            }
        }

        print ""

        paths["count"]++
        pairs["count"]++
    }
}

function find_paths(map, pairs, paths, ___, k, xy) {
    # find paths to all keys from the origin
    find_symbol(map, "@", xy)
    find_reachable(map, xy["x"], xy["y"], pairs, paths)

    # them find paths between all keys
    for (k in KEYS) {
        find_symbol(map, k, xy)
        find_reachable(map, xy["x"], xy["y"], pairs, paths)
    }
}

#function collect_keys(map, x, y, pairs, paths, steps,
#                      ___,
#                      keys, i, nextx, nexty, nextsteps, best, result) {
#    if (DEBUG >= 1) draw_map(map, collected, remaining)
#
#    if (length(collected) == length(KEYS)) {
#        print "=========="
#        print "Found all keys in", steps, "steps!"
#        print "=========="
#        return steps
#    }
#
#    best = "INF"
#
#    for (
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

    find_paths(map, pairs, paths)

    from = "@"
    print "From", from
    for (k in KEYS) print k, pairs[from, k, "index"]
    print ""

    from = "a"
    print "From", from
    for (k in KEYS) print k, pairs[from, k, "index"]
    print ""

    from = "f"
    print "From", from
    for (k in KEYS) print k, pairs[from, k, "index"]
    print ""
 
    # example a
#
#    if (DEBUG) draw_map(map)
#    start["x"] = 1
#    start["y"] = 1
#    find_reachable(map, start, destinations)

    # example b

#     result = find_shortest(map, START["x"], START["y"], collected, 0)
#     print "Part 1:", result
}
