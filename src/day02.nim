
import std/strutils
import std/tables
import std/math

const order = ['r', 'o', 'y', 'g', 'b', 'v']

proc part1*(input: string): int =
  var lastIdx = 0
  for i, c in input:
    let pos = order.find(c)
    if pos <= lastIdx:
      result += pos - lastIdx + order.len()
    else:
      result += pos - lastIdx
    lastIdx = pos

proc part2*(input: string): int =
  result = 1
  var counts = input.toCountTable()
  var pos = 0
  while counts.len() > 0:
    result -= 1
    let instructions = counts[order[pos]]
    counts.del(order[pos])
    pos = (pos + order.len() - 1) mod order.len()
    result += (instructions * order.len())

when isMainModule:
  var input = readFile("./inputs/day02.txt").strip()

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)

