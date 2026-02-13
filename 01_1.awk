#! /usr/bin/awk -f

{
    total += int($0 / 3) - 2
}

END {
    print total
}
