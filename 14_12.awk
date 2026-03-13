#! /usr/bin/awk -f

# My solution to this puzzle is implemented as a string-based
# term-rewriting algorithm, starting from a term "1FUEL" and then
# substituting and simplifying for terms until only the "terminal"
# terms are present.

BEGIN { FS = "=>" }


# Split a "<number>{<name>}" element of a reaction into a "tuple"
function split_parts(str, parts) {
    match(str, "^[0-9]+")
    # amount of an element
    parts["amount"] = substr(str, 1, RLENGTH)
    # name of that element
    parts["element"] = substr(str, RLENGTH + 1)
}

# remove all spaces and store reactants (left sides of each substitution)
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
    current["FUEL"] = 1

    #for (step = 0; step < 5; step++) {
    while (!("ORE" in current)) {
        print "====="
        print "Secondary reactions:"
        for (i = 0; i < NR; i++) {
            if (reactants[i, 0, "element"] == "ORE") continue
            for (j = 0; j < reactants[i, "length"]; j++) {
                printf("%d%s ", reactants[i, j, "amount"], reactants[i, j, "element"])
            }
            printf("=> %d%s\n", products[i, "amount"], products[i, "element"])
        }
        print ""

        print "Primary reactions:"
        for (i = 0; i < NR; i++) {
            if (reactants[i, 0, "element"] != "ORE") continue
            for (j = 0; j < reactants[i, "length"]; j++) {
                printf("%d%s ", reactants[i, j, "amount"], reactants[i, j, "element"])
            }
            printf("=> %d%s\n", products[i, "amount"], products[i, "element"])
        }
        print ""

        print "Current elements:"
        for (e in current) {
            printf("%d%s ", current[e], e)
        }
        print "\n"
        print "Leftover elements:"
        for (e in leftovers) {
            if (leftovers[e]) printf("%s%s ", leftovers[e], e)
        }
        print ""

        # loop over every element in the current solution
        for (e in current) {
            # find the i-th reaction which produces this element
            for (i = 0; i < NR; i++) if (e == products[i, "element"]) break

            # compute how many times does the reaction need to be run to
            # produce the required amount of that element
            ratio = (current[e] - leftovers[e]) / products[i, "amount"]
            factor = (ratio == int(ratio)) ? ratio : int(ratio) + 1
            printf("\nProducing %d%s (%fx => %dx):\n",
                   (current[e] - leftovers[e]), e, ratio, factor)
            if (leftovers[e] > 0)
                printf("  [Utilizing %d%s from leftovers]\n", leftovers[e], e)

            # go over each reactant for this product and add it to the future
            # solution in the required amount
            for (j = 0; j < reactants[i, "length"]; j++) {
                elem = reactants[i, j, "element"]
                # skip the primary reactions until the very end of the process
                if (elem == "ORE" && !final) {
                    print "  Don't produce from ORE just yet!"
                    finished[e] = 1
                } else {
                    amount = factor * reactants[i, j, "amount"]
                    future[elem] += amount
                    printf("  Adding %d%s to the solution...\n", amount, elem)
                }
            }

            if (!finished[e]) {
                discounted = current[e] - leftovers[e]
                leftovers[e] = leftovers[e] - (current[e] - discounted)
                original = factor * products[i, "amount"]
                if (discounted < original) {
                    leftovers[e] += original - discounted
                    printf("  [Storing %d%s as leftovers above required %d]\n",
                           original - discounted, e, original)
                }
            }
        }

        if (length(future) == 0) {
            final = 1
            continue
        }

        for (e in future) if (e in current || e in finished) future[e] += current[e]

        print ""
        print "Finished elements:"
        for (e in finished) {
            printf("%s ", e)
        }

        print "\n"
        print "Future elements:"
        for (e in future) {
            printf("%d%s ", future[e], e)
        }

        print "\n"
        print "Leftover elements:"
        for (e in leftovers) {
            if (leftovers[e]) printf("%s%s ", leftovers[e], e)
        }
        print ""

        delete current
        for (i in future) current[i] = future[i]
        delete future

        if (final) break
    }

    print "Part 1:", current["ORE"]
}
