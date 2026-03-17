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
    print "Part 2:"

    for (row = 0; row < H; row++) {
        for (col = 0; col < W; col++) {
            for (layer = 0; layer < L; layer++) {
                # skip transparent pixels
                if (pixels[layer, row, col] == 2) continue
                # print white pixels
                printf("%s", pixels[layer, row, col] == 1 ? "#" : " ")
                break
            }
        }
        print ""
    }
}
