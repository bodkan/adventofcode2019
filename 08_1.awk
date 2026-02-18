#! /usr/bin/awk -f

BEGIN {
    FS = ""
}

{
    L = NF / (W * H)
    for (i = 1; i <= NF; i++) {
        layer = int((i - 1) / (W * H))
        n = (i - 1) % (W * H)

        col = n % W
        row = int(n / W)
        pixels[layer, row, col] = $i
    }
}

END {
    min_0 = "INF"

    for (n = 0; n < L; n++) {
        if (DEBUG) printf("Layer %d:\n", n)
        for (r = 0; r < H; r++) {
            for (c = 0; c < W; c++) {
                counter[pixels[n, r, c]] += 1
                if (DEBUG) printf("%d", x)
            }
            if (DEBUG) print ""
        }
        if (DEBUG) print ""

        if (counter[0] <= min_0) {
            min_0 = counter[0]; min_1 = counter[1]; min_2 = counter[2]
        }
        delete counter
    }

    print "Part 1:", min_1 * min_2
}
