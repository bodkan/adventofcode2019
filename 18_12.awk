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
    print "Current map:\n"

    # first get the dimensions of the map...
    for (elem in map) {
        split(elem, xy, ",")
        if (xy[1] >= dimx) dimx = xy[1]
        if (xy[2] >= dimy) dimy = xy[2]
    }

    # ... and then print the map ...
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

function queue_next(x, y, map, visited, queue, i, ___, xy, n, j) {
    xy = x "," y

    if (map[xy] == WALL) return

    if (DEBUG >= 2) {
        printf("  Location %s has %c, already visited: %s\n", xy, map[xy], (xy in visited) ? "YES" : "NO")
    }

    if (xy in visited) {
        return
    } else {
        n = queue["n"]
        queue[n, "x"] = x
        queue[n, "y"] = y
        queue[n, "steps"] = queue[i, "steps"] + 1
        queue[n, "nkeys"] = queue[i, "nkeys"]
        for (j = 0; j < queue[i, "nkeys"]; j++) {
            queue[n, "keys", j] = queue[i, "keys", j]
        }
        queue["n"]++
    }
}

function find_reachable(map, origin, destinations,
                        ___,
                        queue, counter_start, counter_stop, i, visited,
                        x, y, steps, n, has_key) {
    # initialize the queue with the starting location
    queue[0, "x"] = origin["x"]
    queue[0, "y"] = origin["y"]
    queue[0, "steps"] = 0
    queue[0, "nkeys"] = 0
    queue["n"] = 1
    queue["counter_start"] = 0
    queue["counter_stop"] = 1

    for (;;) {
        if (queue["counter_start"] == queue["n"]) {
            if (DEBUG >= 2) print "-----\nQueue is completely processed!\n-----"
            break
        }

        counter_start = queue["counter_start"]
        counter_stop = queue["counter_stop"]

        for (i = counter_start; i < counter_stop; i++) {
            # get a location from the queue
            x = queue[i, "x"]
            y = queue[i, "y"]
            steps = queue[i, "steps"]
            # mark it as visited
            visited[x "," y] = 1

            if (DEBUG >= 2) {
                printf("-----\nProcessing (%s,%s) at steps %d with %d keys...\n", x, y, steps, queue[i, "nkeys"])
            }

            # if a key was found, add it to destinations and mark it for follow-up steps
            if (map[x "," y] in KEYS) {
                n = int(queue[i, "nkeys"])
                queue[i, "keys", n] = map[x "," y]
                if (DEBUG >= 2) printf("  Collected a key here (#%d: %c)!\n", n, queue[i, "keys", n])
                queue[i, "nkeys"]++
            }

            queue_next(x,     y - 1, map, visited, queue, i)
            queue_next(x,     y + 1, map, visited, queue, i)
            queue_next(x - 1, y,     map, visited, queue, i)
            queue_next(x + 1, y,     map, visited, queue, i)
        }

        queue["counter_start"] = queue["counter_stop"]
        queue["counter_stop"] = queue["n"]
    }

    for (i = 0; i < queue["n"]; i++) {
        printf("(%d,%d)\t%c\t%5d steps\t",
               queue[i, "x"], queue[i, "y"], map[queue[i, "x"] "," queue[i, "y"]], queue[i, "steps"])
        if (queue[i, "nkeys"] > 0) {
            printf("keys ")
            for (n = 0; n < queue[i, "nkeys"]; n++) printf("%c ", queue[i, "keys", n])
        }
        print ""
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
    find_reachable(map, start, destinations)
 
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
    find_reachable(map, start, destinations)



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
