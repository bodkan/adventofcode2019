#!/usr/bin/env awk -f

BEGIN {
    FS = ")"
}

{
    orbits[$2] = $1
    planets[$2]
}

# Recursively count the number of orbits of the given planet around the center
function count_orbits(planet, orbits, ___, p) {
    if (planet == "COM") {
        return 0
    }

    for (p in orbits) {
        if (p == planet) {
            return 1 + count_orbits(orbits[p], orbits)
        }
    }
}

END {
    for (p in planets) {
        total += count_orbits(p, orbits)
    }

    print "Part 1:", total
}
