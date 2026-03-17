#!/usr/bin/env awk -f

BEGIN {
    FS = ")"
}

{
    orbits[$2] = $1
    planets[$2]
}

# Recursively collect the orbits needed to traverse from the current
# planet to the centre (counting how many times those orbits were
# already travelled)
function find_center(planet, jumps, orbits, ___, p) {
    for (p in orbits) {
        if (p == planet) {
            other = orbits[planet]
            jumps[other "-" planet] += 1

            if (other == "COM") {
                return
            } else {
                find_center(other, jumps, orbits)
            }
        }
    }
}

END {
    # find orbital jumps needed to get from YOU to the center
    find_center("YOU", paths, orbits)

    # find orbital jumps needed to get from SAN to the center
    find_center("SAN", paths, orbits)

    # delete jumps from YOU and SAN to their closest planets, and discard
    # those orbits which were traversed twice -- this leaves a path travelled
    # between YOU and SAN directly
    for (x in paths) {
        if (x ~ /YOU/ || x ~ /SAN/ || paths[x] > 1) {
            delete paths[x]
        }
    }

    print "Part 2:", length(paths)
}
