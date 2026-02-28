#! /usr/bin/awk -f

function abs(x) {
    return x < 0 ? -x : x
}

# Extract N number from a given "[x|y|z]=N" string
function extract_value(str) {
    return int(substr(str, index(str, "=") + 1))
}

function print_values(px, vx, ___, i) {
    for (i = 1; i <= NR; i++) {
        printf("p=<x=%3d, y=%3d, z=%3d>, v=<x=%3d, y=%3d, z=%3d>\n",
               px[i], py[i], pz[i], vx[i], vy[i], vz[i])
    }
}

function update_velocity(px, vx, ___, i, j) {
    for (i = 1; i <= NR - 1; i++) {
        for (j = i + 1; j <= NR; j++) {
            # update x
            if      (px[i] < px[j]) { vx[i]++; vx[j]-- }
            else if (px[i] > px[j]) { vx[i]--; vx[j]++ }
            # update y
            if      (py[i] < py[j]) { vy[i]++; vy[j]-- }
            else if (py[i] > py[j]) { vy[i]--; vy[j]++ }
            # update z
            if      (pz[i] < pz[j]) { vz[i]++; vz[j]-- }
            else if (pz[i] > pz[j]) { vz[i]--; vz[j]++ }
        }
    }
}

function update_position(px, vx, ___, i) {
    for (i = 1; i <= NR; i++) {
        px[i] += vx[i]
        py[i] += vy[i]
        pz[i] += vz[i]
    }
}

function compute_energy(px, vx) {
    for (i = 1; i <= NR; i++) {
        pot[i] = abs(px[i]) + abs(py[i]) + abs(pz[i])
        kin[i] = abs(vx[i]) + abs(vy[i]) + abs(vz[i])
        tot[i] = pot[i] * kin[i]
        printf("pot: %d\tkin: %d\ttot: %d\n", pot[i], kin[i], tot[i])
        total += tot[i]
    }
    printf("Sum of total energy: %d\n", total)
}

{
    # set initial position of an NR-th moon
    split($0, axes, ", ")
    px[NR] = extract_value(axes[1])
    py[NR] = extract_value(axes[2])
    pz[NR] = extract_value(axes[3])

    # and its initial velocity
    vx[NR] = 0
    vy[NR] = 0
    vz[NR] = 0
}

END {
    print "Step 0:"
    print_values(px, vx)

    for (step = 1; step <= 1000; step++) {
        print "Step", step ":"
        update_velocity(px, vx)
        update_position(px, vx)
        print_values(px, vx)
    }
    compute_energy(px, vx)
}
