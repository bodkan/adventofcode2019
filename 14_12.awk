#!/usr/bin/env awk -f

# My solution to this puzzle is implemented as a string-based
# term-rewriting algorithm, starting from a term "1FUEL" and then
# substituting and simplifying for terms until only the "terminal"
# terms are present.

BEGIN { FS = "=>" }

# Compute how much ORE is needed to produce a given amount of a given
# element (FUEL in the puzzle description)
function compute_ore(element, amount,
                     ___,
                     solution, e, i, ratio, factor, leftovers, reactant, needed, added) {
    solution[element] = amount

    for (;;) {
        # replace every element in the current solution with necessary reactants
        for (e in solution) {
            # ORE will remain in the solution until the very end
            if (e == "ORE") continue

            # find the i-th reaction which produces the current element
            for (i = 0; i < NR; i++) if (e == products[i, "element"]) break

            # compute how many times does the reaction need to be run to
            # produce the required amount of the current element
            ratio = solution[e] / products[i, "amount"]
            factor = (ratio == int(ratio)) ? ratio : int(ratio) + 1

            # add potential leftover products for the current product...
            leftovers[e] += factor * products[i, "amount"] - solution[e]
            # ... and remove the substituted amount from the solution because
            # it will be replaced below
            delete solution[e]

            # go over each reactant for this product and add it to the solution
            for (j = 0; j < reactants[i, "length"]; j++) {
                reactant = reactants[i, j, "element"]
                # compute how much of the reactant is needed to get the product,
                # taking into account reactant leftovers available
                needed = factor * reactants[i, j, "amount"]
                added = needed - leftovers[reactant]
                if (added > 0) {
                    solution[reactant] += added
                    if (needed > added) {
                        leftovers[reactant] -= (needed - added)
                    }
                }
            }
        }

        if (length(solution) == 1 && ("ORE" in solution)) break
    }

    return solution["ORE"]
}

# Split a "<number>{<name>}" element of a reaction into a "tuple"
function split_parts(str, parts) {
    match(str, "^[0-9]+")
    # amount of an element
    parts["amount"] = substr(str, 1, RLENGTH)
    # name of that element
    parts["element"] = substr(str, RLENGTH + 1)
}

# Remove all spaces and store reactants (left sides of each substitution)
# and products (right sides) in two arrays, each preceded by their
# stoichiometric numbers
{
    gsub(" ", "")

    # get all reactants ...
    split($1, tokens, ",")
    reactants[NR - 1, "length"] = length(tokens)
    for (i = 1; i <= length(tokens); i++) {
        split_parts(tokens[i], pair)
        reactants[NR - 1, i - 1, "amount"] = pair["amount"]
        reactants[NR - 1, i - 1, "element"] = pair["element"]
    }

    # ... and their products
    split_parts($2, pair)
    products[NR - 1, "amount"] = pair["amount"]
    products[NR - 1, "element"] = pair["element"]
}

END {
    ##############################
    # Part 1
    #
    print "Part 1:", compute_ore("FUEL", 1)

    ##############################
    # Part 2
    #
    # (binary search with unknown upper bound)
    #

    # first determine the fuel upper bound
    max = 1
    while (compute_ore("FUEL", max) < 1000000000000) {
        max *= 2
    }

    # then determine the exact maximum fuel possible using a standard
    # binary search algorithm
    min = 1
    while (min <= max) {
        mid = (min + max) / 2

        ore = compute_ore("FUEL", mid)

        if (ore > 1000000000000) {
            max = mid - 1
        } else {
            min = mid + 1
        }
    }

    print "Part 2:", sprintf("%d", min)
}
