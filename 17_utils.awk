# generate a symbol lookup table for the ASCII computer
BEGIN {
    NULL = ""

    # function name symbols
    SYM["A"]        = 65
    SYM["B"]        = 66
    SYM["C"]        = 67

    # move command symbols
    SYM["R"]        = 82
    SYM["L"]        = 76
    for (i = 0; i <= 9; i++) SYM[i ""] = 48 + i

    # delimiter symbols
    SYM[","]        = 44
    SYM["/"]        = 10  # newline

    # visual elements
    SYM["scaffold"] = 35  # '#'
    SYM["empty"]    = 46  # '.'
    SYM["gone"]     = 88  # 'X'
    SYM["up"]       = 94  # '^'
    SYM["down"]     = 118 # 'v'
    SYM["left"]     = 60  # '<'
    SYM["right"]    = 62  # '>'

    # control elements
    SYM["y"]        = 121 # yes
    SYM["n"]        = 110 # no

    SYM[NULL]       = ""
}

function draw_map(map, ___, coord, xy, dimx, dimy, x, y) {
    # get the dimensions of the map explored during recursive search
    for (coord in map) {
        split(coord, xy, ":")
        if (xy[1] >= dimx) dimx = xy[1]
        if (xy[2] >= dimy) dimy = xy[2]
    }

    for (y = 0; y <= dimy; y++) {
        for (x = 0; x <= dimx; x++) {
            printf("%s", map[x ":" y])
        }
        print ""
    }
}
