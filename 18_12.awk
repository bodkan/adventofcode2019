#!/usr/bin/env awk -f intcode.awk -f

BEGIN {
    FS = ""
}

{
    for (i = 1; i <= NF; i++) {
        map[i - 1, NR - 1] = $i
        if ($i == "@") {
            startx = i - 1
            starty = NR - 1
        }
    }
}

function draw_map(map, ___, coord, xy, dimx, dimy, x, y) {
    # get the dimensions of the map explored during recursive search
    for (coord in map) {
        split(coord, xy, SUBSEP)
        if (xy[1] >= dimx) dimx = xy[1]
        if (xy[2] >= dimy) dimy = xy[2]
    }

    for (y = 0; y <= dimy; y++) {
        for (x = 0; x <= dimx; x++) {
            printf("%s", map[x, y])
        }
        print ""
    }
}

END {
    draw_map(map)
}
