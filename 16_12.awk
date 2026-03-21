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
        init_signal[i] = int($(i))

        # compose the corresponding pattern array
        compose_pattern(i, patterns)
    }
}

END {
#   for (i = 1; i <= NF; i++) {
#       for (j = 1; j <= NF; j++) {
#           printf("%2d ", patterns[i, j])
#       }
#       print ""
#   }

    ####################
    # part 1
    #

    # initialize the signal array
    for (i = 1; i <= NF; i++) signal[i] = init_signal[i]

    # compute the signal after 100 phases of the FFT
    for (phase = 1; phase <= 100; phase++) {
        # compute the new signal for the next step
        for (i = 1; i <= NF; i++) {
            updated[i] = 0

            for (j = i; j <= NF; j++) {
                updated[i] += patterns[i, j] * signal[j]
            }

            # truncate the current signal value to the last digit
            digit = updated[i] % 10
            new[i] = (digit < 0) ? -digit : digit
        }
        for (i = 1; i <= NF; i++) signal[i] = new[i]
    }

    printf("Part 1: ")
    for (i = 1; i <= 8; i++) printf("%d", signal[i])
    print ""

    ####################
    # part 2
    #

    # initialize the signal array copied 10000 times
    for (copy = 0; copy < 10000; copy++) {
        for (i = 1; i <= NF; i++) {
            signal[copy * NF + i] = init_signal[i]
        }
    }

    # extract the message offset
    for (i = 1; i <= 7; i++) offset += init_signal[i] * 10 ^ (7 - i)

    # compute the signal after 100 phases of the FFT, but only for offset digits
    for (phase = 1; phase <= 100; phase++) {
        # compute the new signal for the next step
        for (i = length(signal); i >= offset; i--) {
            updated[i] = signal[i] + updated[i + 1]

            # truncate the current signal value to the last digit
            digit = updated[i] % 10
            new[i] = (digit < 0) ? -digit : digit
        }
        # replace the signal array with the new signal values
        for (i = length(signal); i >= offset; i--) signal[i] = new[i]
    }

    printf("Part 2: ")
    for (i = 1; i <= 8; i++) printf("%d", signal[offset + i])
    print ""
}
