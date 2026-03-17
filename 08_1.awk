#!/usr/bin/env awk -f

BEGIN {
    FS = ""
}

# read the single list of numbers, breaking them into L "layers"
# of "images", each size of W * H "pixels" 
{
    L = NF / (W * H)

    for (i = 1; i <= NF; i++) {
        layer = int((i - 1) / (W * H))

        size = (i - 1) % (W * H)
        row = int(size / W)
        col = size % W

        pixels[layer, row, col] = $i
    }
}

END {
    min_0 = "INF"

    for (layer = 0; layer < L; layer++) {
        for (row = 0; row < H; row++) {
            for (col = 0; col < W; col++) {
                counter[pixels[layer, row, col]] += 1
            }
        }

        # record the number of 1 and 2 digits if this layer has less 0 digits
        if (counter[0] <= min_0) {
            min_0 = counter[0]; min_1 = counter[1]; min_2 = counter[2]
        }

        # reset the counters for the next layer
        delete counter
    }

    print "Part 1:", min_1 * min_2
}
