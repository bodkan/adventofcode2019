#!/usr/bin/env awk -f

BEGIN {
    FS = ""

    # all possible symbols which can be encountered on a map
    ENTRANCE = "@"
    EMPTY = "."
    WALL  = "#"
    split("ABCDEFGHJIKLMNOPQRSTUVWXYZ", arr, ""); for (i in arr) DOORS[arr[i]]
    split("abcdefghjiklmnopqrstuvwxyz", arr, ""); for (i in arr) KEYS[arr[i]]
}

{
    for (i = 1; i <= NF; i++) {
        map[i - 1 "," NR - 1] = $i
        # mark the start location
        if ($i == ENTRANCE) {
            START["x"] = i - 1
            START["y"] = NR - 1
        }
        if ($i in KEYS) TOTAL += 1
    }
}

function copy_map(orig, copy) {
    for (i in orig) {
        copy[i] = orig[i]
    }
}

function draw_map(map, ___, elem, xy, dimx, dimy, x, y, i) {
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

    #  ... as well as all doors and keys present
    printf("Doors: ")
    for (i in DOORS) printf("%s ", i)
    printf("\nKeys: ")
    for (i in KEYS) printf("%s ", i)
}

function is_visitable(xy, map, visited, collected) {
    # a location is visitable if:
    #   1. it hasn't been visited yet
    #   2. it's empty or it contains a key
    #   3. it's a door and we already have a key
    return (                                                     \
        !(xy in visited) &&                                      \
        (                                                        \
            map[xy] == EMPTY ||                                  \
            map[xy] in KEYS ||                                   \
            (map[xy] in DOORS && tolower(map[xy]) in collected)  \
        )                                                        \
    )
}

function queue_next(x, y, map, visited, update, steps, collected) {
    c = x "," y
    if (DEBUG) printf("\nlocation %s has %c, visited: %s", c, map[c], (c in visited) ? "YES" : "NO")
    if (is_visitable(c, map, visited)) {
        if (DEBUG) printf(" (will visit)")
        update[c] = steps + 1
    }
}

function find_reachable(map, x, y, keys, doors, collected,
                        ___,
                        queue, update, item, steps, c, n) {
    # initialize the queue with the starting location (at zero steps)
    queue[x "," y] = 0

    for (;;) {
        for (item in queue) {
            # get a location from the queue
            split(item, xy, ",")
            x = xy[1]
            y = xy[2]
            steps = queue[item]
            # mark it as visited
            visited[x "," y] = 1

            if (DEBUG) printf("\n-----\nProcessing (%s,%s) at steps %d...\n", x, y, steps)

            if (map[x "," y] in DOORS) {
                n = int(doors["n"])
                doors[n, "steps"] = steps
                doors[n, "x"] = x
                doors[n, "y"] = y
                doors["n"] = n + 1
                if (DEBUG) print "There's a door here!"
                continue
            } else if (map[x "," y] in KEYS) {
                n = int(keys["n"])
                keys[n, "steps"] = steps
                keys[n, "x"] = x
                keys[n, "y"] = y
                keys["n"] = n + 1
                if (DEBUG) print "There's a key here!"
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
            if (DEBUG) print "-----\nQueue is empty!"
            break
        }
    }
}

function find_shortest(map, x, y, collected, steps, ___, keys, doors) {
    if (length(collected) == TOTAL)
        return steps

    # find all keys and doors reachable from the current location
    find_reachable(map, x, y, keys, doors)

    shortest = steps

    for (i = 0; i < keys["n"]; i++) {
        path = find_shortest(map, keys[i, "x"], keys[i, "y"], collected, steps + keys[i, "steps"])
    }

}

END {
    if (DEBUG) draw_map(map)

    find_reachable(map, START["x"], START["y"], keys, doors, collected)
#    find_shortest(map, START["x"], START["y"], collected, 0)

    print "====="
    printf("Keys (%d total): ", keys["n"])
    for (i = 0; i < keys["n"]; i++) printf("%s(%d) ", map[keys[i, "x"] "," keys[i, "y"]], keys[i, "steps"])
    print ""
    printf("Doors (%d total): ", doors["n"])
    for (i = 0; i < doors["n"]; i++) printf("%s(%d) ", map[doors[i, "x"] "," doors[i, "y"]], doors[i, "steps"])
    print ""
}
