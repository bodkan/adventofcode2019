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

# remove all spaces and store reactants (left sides of each substitution)
# and products (right sides) in two arrays, each preceded by their
# stoichiometric numbers
{
    gsub(" ", "", $0)

    # get all reactants and their products...
    reactants[NR - 1] = $1
    products[NR - 1] = $2
    # ... and record the names of each element featuring as a product
    gsub("[0-9]+", "", $2)
    elements[$2]
}

function substitute(reaction, x, reactants, products, ___, i, new) {
    # get the reactants to be substituted for x in the current reaction
    x_sub = reactants[filter(products, x)]

    new = ""
    for (;;) {
        i = index(reaction, x)
        if (i == 0) break
        new = new substr(reaction, 1, i - 1) "(" x_sub ")"
        reaction = substr(reaction, i + length(x), length(reaction))
    }
    new = new reaction

    return new
}


END {
    print "All reactions:"
    for (i = 0; i < NR; i++) {
        printf("%s => %s\n", reactants[i], products[i])
    }
    print ""

    print "All elements:"
    for (i in elements) {
        print i
    }

    print ""
    reaction = "1FUEL"
    print "===\nStarting reaction:\n" reaction

#   split_parts(reaction, parts)
#   print parts[0]
#   print parts[1]

    x = "FUEL"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction

    x = "A"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction

    x = "E"
    print "After substitution for", x ":"
    reaction = substitute(reaction, x, reactants, products)
    print reaction
}
