# generate a symbol lookup table for the ASCII computer instructions
BEGIN {
    # function name symbols
    SYMBOL["A"] = 65
    SYMBOL["B"] = 66
    SYMBOL["C"] = 67

    # move command symbols
    SYMBOL["R"] = 82
    SYMBOL["L"] = 76
    for (i = 0; i <= 9; i++) SYMBOL[i ""] = 48 + i

    # delimiter symbols
    SYMBOL[","]       = 44
    SYMBOL["NEWLINE"] = 10

    # visual elements
    SYMBOL["scaffold"] = 35   # '#'
    SYMBOL["empty"]    = 46   # '.'
    SYMBOL["gone"]     = 88   # 'X'
    SYMBOL["up"]       = 94   # '^'
    SYMBOL["down"]     = 118  # 'v'
    SYMBOL["left"]     = 60   # '<'
    SYMBOL["right"]    = 62   # '>'

    # control elements
    SYMBOL["y"] = 121 # yes
    SYMBOL["n"] = 110 # no
}

