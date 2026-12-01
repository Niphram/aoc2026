
import std/strutils
import std/tables
import std/sequtils
import std/math

# CountTable to count values
var
  counts = initCountTable[system.int]()

# Read file and parse to integers
for line in lines "./inputs/day01.txt":
  let parsed = parseInt(line)
  counts.inc(parsed)

# Sort table and transform to sequence
counts.sort()
let values = toSeq(counts.keys)

# Calculate product of first three and last three values
let part1 = values[0..2].prod()
let part2 = values[^3..^1].prod()

echo "Results"
echo "Part 1 = ", part1
echo "Part 2 = ", part2

