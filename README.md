# 🎄 Advent of Code 2019 🎄

I've been reading about the epic Intcode virtual machine puzzles featured in
AoC 2019 for years, and finally decided to give it a go. This time making it a
bit <s>easier for myself and writing everything in Python</s> more challenging
for myself and writing everything in [POSIX
_awk_](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/awk.html)
(which I have never really used before, believe it or not!).

Also, unlike my two previous participations
([2021](https://github.com/bodkan/adventofcode2021) and
[2025](https://github.com/bodkan/adventofcode2025), both in R), I'm working on
the 2019 AoC edition much more casually, a few years down the line, instead of
rushing through things "in real time". In this day and age, I have zero
leetcode aspirations.

### Solutions

- [Day 1](https://adventofcode.com/2019/day/1) - [part 1](01_1.awk), [part 2](01_2.awk)
- [Day 2](https://adventofcode.com/2019/day/2) - [part 1](02_1.awk), [part 2](02_2.awk)
([`intcode.awk`](intcode.awk))
- [Day 3](https://adventofcode.com/2019/day/3) - [parts 1 and 2](03_12.awk)
- [Day 4](https://adventofcode.com/2019/day/4) - [parts 1 and 2](04_12.awk)
- [Day 5](https://adventofcode.com/2019/day/5) - [parts 1 and 2](05_12.awk)
([`intcode.awk`](intcode.awk))
- [Day 6](https://adventofcode.com/2019/day/6) - [part 1](06_1.awk), [part 2](06_2.awk)
- [Day 7](https://adventofcode.com/2019/day/7) - [part 1](07_1.awk), [part 2](07_2.awk)
([`intcode.awk`](intcode.awk))
- [Day 8](https://adventofcode.com/2019/day/8) - [part 1](08_1.awk), [part 2](08_2.awk)
- [Day 9](https://adventofcode.com/2019/day/9) - [parts 1 and 2](09_12.awk)
([`intcode.awk`](intcode.awk))
- [Day 10](https://adventofcode.com/2019/day/10) - [parts 1 and 2](10_12.awk)
- [Day 11](https://adventofcode.com/2019/day/11) - [parts 1 and 2](11_12.awk)
([`intcode.awk`](intcode.awk))
- [Day 12](https://adventofcode.com/2019/day/12) - [parts 1 and 2](12_12.awk)
- [Day 13](https://adventofcode.com/2019/day/13) - [part 1](13_1.awk), [part 2](13_2.awk)
([`intcode.awk`](intcode.awk))
- [Day 14](https://adventofcode.com/2019/day/14) - [parts 1 and 2](14_12.awk)
- [Day 15](https://adventofcode.com/2019/day/15) - [parts 1 and 2](15_12.awk)
([`intcode.awk`](intcode.awk))
- [Day 16](https://adventofcode.com/2019/day/16) - [parts 1 and 2](16_12.awk)
- [Day 17](https://adventofcode.com/2019/day/17) - [part 1](17_1.awk), [part 2](17_2.awk),
[`17_lib.awk`](17_lib.awk) ([`intcode.awk`](intcode.awk))

### How to

To be able to run all the code (particularly, to be able to fetch puzzle inputs
automatically), you should put a file `SESSION` containing your session cookie
ID in the root of this project. On macOS, you can get it by logging to
adventofcode.com in Safari, and then going to `Develop` `->` `Web Inspector`
`->` `Storage` `->` `Cookies` and copy pasting the `Value` content into the
`SESSION` file. The process in other browsers will be similar.

Alternatively, just place the input file for a given day in the `data/`
directory with a name such as `01.txt` (i.e., the advent day number followed by
suffix `.txt`).
