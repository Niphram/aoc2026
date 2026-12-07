import std/strutils
import std/tables
import std/sequtils
import std/math
import std/strformat

import lib/linalg
import lib/geom

proc parseInput(input: string): System[Point[float64]] =
  proc parsePoint(input: string): Point[float64] =
    let parts = input.split(",")
    result = (x: parts[0].parseFloat(), y: parts[1].parseFloat())

  for line in input.strip().splitLines:
    let parts = toSeq(line.splitWhitespace)
    let label = parts[0]

    assert parts[1] == "is"

    if parts[2] == "at":
      result.addEquation(parts[3].parsePoint(), [(label, 1.0)])
    elif parts[3] == "from":
      let anchor = parts[4]
      result.addEquation(parts[2].parsePoint(), [(label, 1.0), (anchor, -1.0)])
    elif parts[2] == "between":
      result.addEquation(
        (x: 0.0, y: 0.0), [(label, 2.0), (parts[3], -1.0), (parts[5], -1.0)]
      )

proc part1*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let pos = res["SHOVEL"].value
  return fmt"{int(pos.x)},{int(pos.y)}"

proc part2*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let pos: Point[system.float64] = res["X"].value
  return fmt"{int(pos.x)},{int(pos.y)}"

when isMainModule:
  let input = readFile "./inputs/day07.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
