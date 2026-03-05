#! /usr/bin/awk -f

# My solution to this puzzle is implemented as a string-based
# term-rewriting algorithm, starting from a term "1FUEL" and then
# substituting and simplifying for terms until only the "terminal"
# terms are present.

BEGIN { FS = "=>" }

function filter(array, str, ___, i) {
    for (i = 0; i < length(array); i++) {
        if (array[i] ~ str) {
            return i
        }
    }
    return -1
}

function split_parts(str, parts) {
    match(str, "^[0-9]+")
    parts[0] = substr(str, 1, RLENGTH)
    parts[1] = substr(str, RLENGTH + 1)
}

function detect_elements(str, present) {
}

function substitute(reaction, x, reactants, products, ___, i, new) {
    # get the reactants to be substituted for x in the current reaction
    x_sub = reactants[filter(products, x)]

    # start building a new reaction string...
    new = ""
    for (;;) {
        # ... by iteratively rewriting an instance of the term x ...
        i = index(reaction, x)

        # ... (if there is one) ...
        if (i == 0) break

        # ... with its corresponding reactants ...
        new = new substr(reaction, 1, i - 1) "(" x_sub ")"

        # ... then continue doing the same in the rest of the reaction
        reaction = substr(reaction, i + length(x), length(reaction))
    }

    # append the remainder of the reaction string which didn't have any c
    new = new reaction

    return new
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
    print ""

    reaction = "1{FUEL}"
    print "===\nStarting reaction:\n" reaction

    x = "{FUEL}"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction

    x = "{E}"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction

    x = "{D}"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction

    x = "{C}"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction
}
