#!/usr/bin/env awk -f

BEGIN {
    FS = ""
    split("0,1,0,-1", BASE, ",")
}

function compose_pattern(n, patterns, ___, i, j, counter) {
    for (;;) {
        for (i = 1; i <= length(BASE); i++) {
            for (j = 1; j <= n; j++) {
                patterns[n, counter++] = BASE[i]
                if (counter > NF) {
                    delete patterns[n, 0]
                    return
                }
            }
        }
    }
}

{
    for (i = 1; i <= NF; i++) {
        # parse the signal array values
        signal[i] = int($(i))

        # compose the corresponding pattern array
        compose_pattern(i, patterns)
    }
}

END {
    for (i = 1; i <= NF; i++) {
        printf("%2d ", signal[i])
    }
    print "\n==="
    for (i = 1; i <= NF; i++) {
        for (j = 1; j <= NF; j++) {
            printf("%2d ", patterns[i, j])
        }
        print ""
    }
    print "==="
    for (phase = 1; phase <= 100; phase++) {
        for (i = 1; i <= NF; i++) {
            updated[i] = 0
            for (j = 1; j <= NF; j++) {
                updated[i] += patterns[i, j] * signal[j]
            }
            split(updated[i], chars, "")
            updated[i] = int(chars[length(chars)])
        }
        for (i = 1; i <= NF; i++) signal[i] = updated[i]
    }

    printf("Part 1: ")
    for (i = 1; i <= 8; i++) printf("%d", signal[i])
    print ""
}
