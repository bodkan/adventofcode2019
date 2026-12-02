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
        if ($i in KEYS) TOTAL += 1
        if ($i in DOORS) remaining[$i]
    }
}

function copy_map(orig, copy) {
    for (i in orig) {
        copy[i] = orig[i]
    }
}

function draw_map(map, collected, ___, elem, xy, dimx, dimy, x, y, i) {
    print "Current map:"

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

    printf("Collected keys (%d): ", length(collected))
    for (i in collected) printf("%s ", i)
    print ""

#    #  ... as well as all doors and keys present
#    printf("Doors: ")
#    for (i in DOORS) printf("%s ", i)
#    printf("\nKeys: ")
#    for (i in KEYS) printf("%s ", i)
}

function is_visitable(xy, map, visited, collected, ___, i) {
    # a location is visitable if:
    #   1. it hasn't been visited yet
    #   2. it's empty or it contains a key
    #   3. it's a door and we already have a key
    not_visited = !(xy in visited)
    empty_or_key = map[xy] == EMPTY || map[xy] in KEYS
    unlockable_door = map[xy] in DOORS && tolower(map[xy]) in collected

    return not_visited && (empty_or_key || unlockable_door)
}

function queue_next(x, y, map, visited, update, steps, collected) {
    c = x "," y
    if (DEBUG >= 2 && map[c] != WALL) {
        printf("\nlocation %s has %c, visited: %s",
               c,
               map[c],
               (c in visited) ? "YES" : "NO")
    }
    if (is_visitable(c, map, visited, collected)) {
        if (DEBUG >= 2) printf(" (will visit)")
        update[c] = steps + 1
    } else if (map[c] in DOORS) {
        if (DEBUG >= 2) printf(" (not visitable)")
    }
}

function find_reachable(map, x, y, items, collected,
                        ___,
                        queue, update, coord, steps, c, n) {
    # initialize the queue with the starting location (at zero steps)
    queue[x "," y] = 0
    delete visited

    for (;;) {
        for (coord in queue) {
            # get a location from the queue
            split(coord, xy, ",")
            x = xy[1]
            y = xy[2]
            steps = queue[coord]
            # mark it as visited
            visited[x "," y] = 1

            if (DEBUG >= 2) printf("\n-----\nProcessing (%s,%s) at steps %d...", x, y, steps)

            if (map[x "," y] in DOORS || map[x "," y] in KEYS) {
                n = int(items["n"])
                items[n, "steps"] = steps
                items[n, "x"] = x
                items[n, "y"] = y
                items[n, "symbol"] = map[x "," y]
                items[n, "type"] = map[x "," y] in DOORS ? "door" : "key"
                if (DEBUG >= 2) {
                    printf("\nThere's a %s here (%d: %s)!\n",
                           items[n, "type"], n, items[n, "symbol"])
                }
                items["n"] = n + 1
                continue
            } else {
                queue_next(x,     y - 1, map, visited, update, steps, collected)
                queue_next(x,     y + 1, map, visited, update, steps, collected)
                queue_next(x - 1, y,     map, visited, update, steps, collected)
                queue_next(x + 1, y,     map, visited, update, steps, collected)
            }
        }

        # update the queue with new items
        delete queue
        for (c in update) queue[c] = update[c]
        delete update

        if (length(queue) == 0) {
            if (DEBUG >= 2) print "-----\nQueue is empty!\n-----"
            break
        }
    }
}

function find_shortest(map, x, y, collected, remaining, steps,
                       ___,
                       items, i, nextx, nexty, nextsteps, best, result) {
    if (DEBUG) draw_map(map, collected, remaining)

    if (length(collected) == TOTAL) {
        print "=========="
        print "Found all keys in", steps, "steps!"
        print "=========="
        return steps
    }

    # find all keys and doors reachable from the current location
    find_reachable(map, x, y, items, collected)

    best = "INF"

    for (i = 0; i < items["n"]; i++) {
        nextx = items[i, "x"]
        nexty = items[i, "y"]
        nextsteps = steps + items[i, "steps"]

        # modify the current state before delving in recursion
        map[nextx "," nexty] = CURRENT
        map[x "," y] = EMPTY
        if (items[i, "type"] == "key") {
            collected[items[i, "symbol"]]
        } else {
            delete remaining[items[i, "symbol"]]
        }

        result = find_shortest(map, nextx, nexty, collected, remaining, nextsteps)
        if (result < best) {
            best = result
        }

        # restore the state prior to the recursion
        if (items[i, "type"] == "key") {
            delete collected[items[i, "symbol"]]
        } else {
            remaining[items[i, "symbol"]]
        }
        map[nextx "," nexty] = items[i, "symbol"]
        map[x "," y] = CURRENT
    }

    return best
}

END {
#    if (DEBUG) draw_map(map)

#    find_reachable(map, START["x"], START["y"], keys, doors, collected)
     result = find_shortest(map, START["x"], START["y"], collected, remaining, 0)
     print "Part 1:", result

#    print "====="
#    printf("Keys (%d total): ", keys["n"])
#    for (i = 0; i < keys["n"]; i++) printf("%s(%d) ", map[keys[i, "x"] "," keys[i, "y"]], keys[i, "steps"])
#    print ""
#    printf("Doors (%d total): ", doors["n"])
#    for (i = 0; i < doors["n"]; i++) printf("%s(%d) ", map[doors[i, "x"] "," doors[i, "y"]], doors[i, "steps"])
#    print ""
}
