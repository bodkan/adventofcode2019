#!/usr/bin/env awk -f

BEGIN {
    FS = ""
    # TODO: Set the array separator to ',' to keep printing sensible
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

function draw_map(map, i, j, keys, ___, x, y, l) {
    printf("  "); for (x = 0; x < NF; x++) printf("%d", x % 10); print ""
    for (y = 0; y < NR; y++) {
        printf("%d ", y % 10)
        for (x = 0; x < NF; x++) {
            printf("%s", (i == x && j == y) ? CURRENT : map[x "," y])
        }
        print ""
    }

    printf("Collected keys: ")
    for (k in collected) printf("%c ", k)
    print "\n"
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
        paths[n, "steps"] = steps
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

        if (DEBUG >= 2) print ""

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

function collect_keys(map, from_x, from_y, pairs, paths, collected, steps, results,
                      ___,
                      i, k, n, to_x, to_y, to_steps, ncollected, nrequired, symbol, recent) {
    if (DEBUG >= 1) draw_map(map, from_x, from_y, collected)

    if (length(collected) == length(KEYS)) {
        if (DEBUG) {
            print "Found all keys in", steps, "steps!\n===================="
        }
        results[length(results)] = steps
        return
    }

    for (k in KEYS) {
        if (map[from_x "," from_y] == k) continue

        # get index in the paths multiarray
        n = pairs[map[from_x "," from_y], k, "index"]

        to_x = paths[n, "x"]
        to_y = paths[n, "y"]

        if (map[to_x "," to_y] == EMPTY) continue

        to_steps = steps + paths[n, "steps"]
        ncollected = paths[n, "ncollected"]
        nrequired = paths[n, "nrequired"]

        can_unlock = 1
        for (i = 0; i < paths[n, "nrequired"]; i++) {
            if (!(paths[n, "required", i] in collected)) {
                can_unlock = 0
                break
            }
        }
        if (!can_unlock) continue

        if (DEBUG >= 1) {
            printf("  Jumping from (%d,%d) [%c] to (%d,%d) [%c] with %d+%d=%d steps (has %d keys)\n\n",
                   from_x, from_y, map[from_x "," from_y],
                   to_x, to_y, map[to_x "," to_y],
                   steps, paths[n, "steps"], to_steps, length(collected))
        }

        # modify the current state before another recursion
        for (i = 0; i < ncollected; i++) {
            symbol = paths[n, "collected", i]
            if (!(symbol in collected)) {
                # mark keys collected along the way to the target key
                collected[symbol]
                n = int(recent["count"])
                recent[n, "symbol"] = symbol
                # remove them from the map if just passing through
                if (symbol != map[to_x "," to_y]) {
                    find_symbol(map, symbol, xy)
                    map[xy["x"] "," xy["y"]] = EMPTY
                    recent[n, "x"] = xy["x"]
                    recent[n, "y"] = xy["y"]
                    recent[n, "passing"] = 1
                }

                recent["count"]++
            }
        }
        symbol = map[from_x "," from_y]
        map[from_x "," from_y] = EMPTY

        collect_keys(map, to_x, to_y, pairs, paths, collected, to_steps, results)

        # restore the state prior to the recursion
        map[from_x "," from_y] = symbol
        for (i = 0; i < recent["count"]; i++) {
            delete collected[recent[i, "symbol"]]
            if (recent[i, "passing"]) {
                map[recent[i, "x"] "," recent[i, "y"]] = recent[i, "symbol"]
            }
        }
        delete recent
    }
}

END {
    find_paths(map, pairs, paths)

#    from = "@"
#    print "From", from
#    for (k in KEYS) print k, pairs[from, k, "index"]
#    print ""
#
#    from = "a"
#    print "From", from
#    for (k in KEYS) print k, pairs[from, k, "index"]
#    print ""
#
#    from = "f"
#    print "From", from
#    for (k in KEYS) print k, pairs[from, k, "index"]
#    print ""
 
     find_symbol(map, "@", start)
     collect_keys(map, start["x"], start["y"], pairs, paths, collected, 0, results)
     min = "INF"
     for (i in results) if (results[i] < min) min = results[i]
     print "Part 1:", min
}
