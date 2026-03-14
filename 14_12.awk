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

    for (step = 1; ; step++) {
        print "====="
        print "Step", step
        print "====="
#       print "Primary reactions:"
#       for (i = 0; i < NR; i++) {
#           if (reactants[i, 0, "element"] != "ORE") continue
#           for (j = 0; j < reactants[i, "length"]; j++) {
#               printf("%d%s ", reactants[i, j, "amount"], reactants[i, j, "element"])
#           }
#           printf("=> %d%s\n", products[i, "amount"], products[i, "element"])
#       }
#       print ""

#       print "Secondary reactions:"
#       for (i = 0; i < NR; i++) {
#           if (reactants[i, 0, "element"] == "ORE") continue
#           for (j = 0; j < reactants[i, "length"]; j++) {
#               printf("%d%s ", reactants[i, j, "amount"], reactants[i, j, "element"])
#           }
#           printf("=> %d%s\n", products[i, "amount"], products[i, "element"])
#       }
#       print ""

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
            if (e == "ORE") {
                future[e] += current[e]
                continue
            }

            # find the i-th reaction which produces this element
            for (i = 0; i < NR; i++) if (e == products[i, "element"]) break

            # compute how many times does the reaction need to be run to
            # produce the required amount of that element
            ratio = current[e] / products[i, "amount"]
            factor = (ratio == int(ratio)) ? ratio : int(ratio) + 1
            printf("\nProducing %d%s (%fx => %dx):\n", current[e], e, ratio, factor)
            printf("  From: ")
            for (j = 0; j < reactants[i, "length"]; j++) {
                printf("%d%s ", reactants[i, j, "amount"], reactants[i, j, "element"])
            }
            printf("=> %d%s\n", products[i, "amount"], products[i, "element"])

            excess = factor * products[i, "amount"] - current[e]
            if (excess > 0) {
                leftovers[e] += excess
                printf("  [Storing %d%s as leftovers from %d]\n",
                       excess, e, excess + current[e])
            }

            # go over each reactant for this product and add it to the future
            # solution in the required amount
            for (j = 0; j < reactants[i, "length"]; j++) {
                elem = reactants[i, j, "element"]
                needed = factor * reactants[i, j, "amount"]
                discounted = needed - leftovers[elem]
                if (discounted > 0) {
                    future[elem] += discounted
                    printf("  Adding %d%s to the solution...\n", discounted, elem)
                    if (needed > discounted) {
                        printf("  [Utilizing %d%s from leftovers below required %d]\n",
                               needed - discounted, elem, needed)
                        leftovers[elem] -= (needed - discounted)
                    }
                }
            }
        }

        print ""
        print "Leftover elements:"
        for (e in leftovers) {
            if (leftovers[e]) printf("%s%s ", leftovers[e], e)
        }
        print ""

        print ""
        print "Future elements:"
        for (e in future) {
            printf("%d%s ", future[e], e)
        }
        print "\n"

        delete current
        for (i in future) current[i] = future[i]
        delete future

        if (length(current) == 1 && ("ORE" in current)) break
    }

    print "Part 1:", current["ORE"]
}
