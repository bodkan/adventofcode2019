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
    parts[0] = substr(str, 1, RLENGTH)
    # name of that element
    parts[1] = substr(str, RLENGTH + 1)
}

# Substitute element x in a given reaction for the reactants that can produce
# it and return a new reaction string
function substitute(reaction, x, reactants, products,
                    ___,
                    i, j, parts, p_amount, r_orig, r_amount, n, ratio_sub) {
    # find the product corresponding to the element being substituted
    for (i in products) {
        if (products[i] ~ x) {
            # extract the amount of that element as a product
            split_parts(products[i], parts)
            p_amount = int(parts[0])

            # then continue substituting for that element as long as it is present
            while (1) {
                match(reaction, "[0-9]+" x)

                # (but only if there is any unsubstituted yet)
                if (RLENGTH < 0) break

                r_orig = substr(reaction, RSTART, RLENGTH)
                match(r_orig, "[0-9]+")
                r_amount = int(substr(r_orig, RSTART, RLENGTH))

                if (r_amount <= p_amount) {
                    n = 1
                } else {
                    ratio = r_amount / p_amount
                    n = (ratio == int(ratio)) ? ratio : int(ratio) + 1
                }

                # replace the original term with the substitution
                j = index(reaction, r_orig)
                reaction =                                                 \
                    substr(reaction, 1, j - 1)                             \
                    n "(" reactants[i] ")"                                                  \
                    substr(reaction, j + length(r_orig), length(reaction))
            }
        }
    }

    return reaction
}

# Detect all multipliers of all elements in a given reaction
function detect_multipliers(reaction, multipliers, ___, i) {
    for (;;) {
        match(reaction, "[0-9]+\\(")

        if (RLENGTH == -1) break

        prefix = substr(reaction, RSTART, RLENGTH - 1)
        gsub("\\(", "", prefix)
        multipliers[length(multipliers)] = prefix

        reaction = substr(reaction, RSTART + RLENGTH)
    }

#   for (i = 0; i < length(multipliers); i++) {
#       print multipliers[i]
#   }
}

# Detect the innermost parenthesized subterm in a given reaction
function detect_subterm(reaction, subterm, ___, i, opening, closing) {
    for (i = 1; i <= length(reaction); i++) {
        if (substr(reaction, i, 1) == "(") {
            opening[length(opening)] = i
#           print "Opening at", i
        }
    }
    for (i = opening[length(opening) - 1]; i <= length(reaction); i++) {
        if (substr(reaction, i, 1) == ")") {
            closing = i
#           print "Closing at", i
            break
        }
    }
    subterm["index"] = length(opening) - 1
    subterm["start"] = opening[subterm["index"]] + 1
    subterm["length"] = closing - subterm["start"]
}

# Multiply elements in all subterms in a given reaction by those subterms'
# multipliers
function multiply(reaction,
                 ___,
                 i, pair, multipliers, mult, subterm,
                 replace_what, replace_with, replace_from, replace_to) {
    while (1) {
        print "Finding next multiplication target:"
        print reaction

        # detect the next number : subterm pair to be multiplied through
        detect_multipliers(reaction, multipliers)
        if (!length(multipliers)) break
        detect_subterm(reaction, pair)

        # get those two elements
        mult = multipliers[pair["index"]]
        subterm = substr(reaction, pair["start"], pair["length"])

        # get the substring to be replaced by multiplication
        replace_what = mult "(" subterm ")"
        replace_from = index(reaction, replace_what)
        replace_to = replace_from + length(replace_what)

        # build the new multiplication subterm
        replace_with = ""
        split(subterm, elements, "+")
        for (i = 1; i <= length(elements); i++) {
            split_parts(elements[i], pair)
            if (i > 1) replace_with = replace_with "+"
            replace_with = replace_with sprintf("%d%s", mult * pair[0], pair[1])
        }

        # update the equation string
        reaction =                                         \
            substr(reaction, 1, replace_from - 1)          \
            replace_with                                   \
            substr(reaction, replace_to, length(reaction))

        delete multipliers
        delete pair
    }

    return reaction
}

# Aggregate multiple instances into element counts into a single atomic
# term for each such element
function simplify(reaction, ___, i, parts) {
    split(reaction, elements, "+")
    for(i in elements) {
        split_parts(elements[i], parts)
        counts[parts[1]] += parts[0]
    }
    simplified = ""
    for (i in counts) {
        if (length(simplified) > 0) simplified = simplified "+"
        simplified = simplified counts[i] i
    }
    return simplified
}

function finalize(amounts, reactants, products, ___, i, j, r_parts, p_parts, ratio, ore, total) {
    for (i in amounts) {
        for (j = 0; j < length(products); j++) {
            if (products[j] ~ i) {
                split_parts(reactants[j], r_parts)
                split_parts(products[j], p_parts)
                print i, amounts[i], r_parts[0], r_parts[1], p_parts[0], p_parts[1]
                break
            }
        }
        ratio = amounts[i] / p_parts[0]
        ore = r_parts[0] * ((ratio == int(ratio)) ? ratio : int(ratio) + 1)
        total += ore
    }
    return total
}

# remove all spaces and store reactants (left sides of each substitution)
# and products (right sides) in two arrays, each preceded by their
# stoichiometric numbers
{
    gsub(" ", "", $0)

    # get all reactants ...

    split($1, rs, ",")
    for (i = 1; i <= length(rs); i++) {
        split_parts(rs[i], r)
        append = r[0] "{" r[1] "}"
        if (i > 1) append = "+" append
        reactants[NR - 1] = reactants[NR - 1] append
    }

    # ... and their products
    split_parts($2, p)
    products[NR - 1] = p[0] "{" p[1] "}"

    # record the names of each element featuring as a product, except those
    # that are produced directly by the ORE element
    if (reactants[NR - 1] ~ /^[0-9]+{ORE}$/) {
        primary["{" p[1] "}"]
    } else {
        secondary["{" p[1] "}"]
    }
}

END {
    print "All reactions:"
    for (i = 0; i < NR; i++) {
        printf("%s => %s\n", reactants[i], products[i])
    }
    print ""

    print "All primary elements:"
    for (i in primary) {
        print i
    }
    print ""

    print "All secondary elements:"
    for (i in secondary) {
        print i
    }

    reaction = "1{FUEL}"
    print "==="
    print "Starting reaction:\n" reaction
    print "==="

    while (1) {
        prev_reaction = reaction
        for (x in secondary) {
            reaction = substitute(reaction, x, reactants, products)
            if (prev_reaction != reaction) {
                print "After substitution iteration:"
                print reaction
            }
        }
        if (prev_reaction == reaction) break
    }

    reaction = multiply(reaction)
    print "===\nAfter multiplication:"
    print reaction

    print "===\nAfter simplification:"
    simplify(reaction, simplified)
    for (i in simplified) {
        print i ":", simplified[i]
    }
    print "===\nAfter finalization:"
    total = finalize(simplified, reactants, products)
    print "===\nPart 1:", total
}
