
import std/strutils
import std/tables
import std/sequtils
import std/math

proc parseInput(input: string): seq[int] =
    var counts: CountTable[int]
    for line in splitLines(strip input):
        let parsed = parseInt(line)
        counts.inc(parsed)

    counts.sort()
    result = toSeq(counts.keys)

proc part1*(input: string): int =
    let parsed = parseInput input
    return parsed[0..2].prod()

proc part2*(input: string): int =
    let parsed = parseInput input
    return parsed[^3..^1].prod()

when isMainModule:
    let input = readFile "./inputs/day01.txt"

    echo "Results"
    echo "Part 1 = ", part1(input)
    echo "Part 2 = ", part2(input)

