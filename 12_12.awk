#! /usr/bin/awk -f

function abs(x) {
    return x < 0 ? -x : x
}

function print_values(px, py, pz, vx, vy, vz, ___, i) {
    for (i = 1; i <= NR; i++) {
        printf("p=<x=%3d, y=%3d, z=%3d>, v=<x=%3d, y=%3d, z=%3d>\n",
               px[i], py[i], pz[i], vx[i], vy[i], vz[i])
    }
}

function copy_array(orig, new) {
    for (i in orig) {
        new[i] = orig[i]
    }
}

function update_velocity(p, v, ___, i, j) {
    for (i = 1; i <= NR - 1; i++) {
        for (j = i + 1; j <= NR; j++) {
            if      (p[i] < p[j]) { v[i]++; v[j]-- }
            else if (p[i] > p[j]) { v[i]--; v[j]++ }
        }
    }
}

function update_position(p, v, ___, i) {
    for (i = 1; i <= NR; i++) {
        p[i] += v[i]
    }
}

function compute_energy(px, py, pz, vx, vy, vz, ___, i, pot, kin, tot, total) {
    for (i = 1; i <= NR; i++) {
        pot[i] = abs(px[i]) + abs(py[i]) + abs(pz[i])
        kin[i] = abs(vx[i]) + abs(vy[i]) + abs(vz[i])
        tot[i] = pot[i] * kin[i]
        total += tot[i]
    }
    return total
}

function extract_value(str) {
    return int(substr(str, index(str, "=") + 1))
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

function hash(p, ___, i, h) {
    for (i = 1; i <= NR; i++) {
        h = h sprintf("#%d", p[i])
    }
    return h
}

END {
    # Part 1
    copy_array(px, init_px); copy_array(py, init_py); copy_array(pz, init_pz)
    copy_array(vx, init_vx); copy_array(vy, init_vy); copy_array(vz, init_vz)

    for (step = 1; step <= 1000; step++) {
        update_velocity(px, vx); update_velocity(py, vy); update_velocity(pz, vz)
        update_position(px, vx); update_position(py, vy); update_position(pz, vz)
    }
    print "Part 1:", compute_energy(px, py, pz, vx, vy, vz)

    # Part 2
    copy_array(init_px, px); copy_array(init_py, py); copy_array(init_pz, pz)
    copy_array(init_vx, vx); copy_array(init_vy, vy); copy_array(init_vz, vz)

    print "Initial state:"
    print_values(px, py, pz, vx, vy, vz)
    steps = 0
    while (1) {
        update_velocity(px, vx); update_velocity(py, vy); update_velocity(pz, vz)
        update_position(px, vx); update_position(py, vy); update_position(pz, vz)
        steps += 1
        if (steps == 2772) break
    }
    print "After", steps, "steps:"
    print_values(px, py, pz, vx, vy, vz)
}
