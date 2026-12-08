import std/strutils
import std/tables
import std/sequtils
import std/math
import std/strformat
import std/rationals

import lib/linalg
import lib/geom

proc parseInput(input: string): System[Point[Rational[int]]] =
  proc parsePoint(input: string): Point[Rational[int]] =
    let parts = input.split(",")
    result = (x: parts[0].parseInt().toRational(), y: parts[1].parseInt().toRational())

  for line in input.strip().splitLines:
    let parts = toSeq(line.splitWhitespace)
    let label = parts[0]

    assert parts[1] == "is"

    if parts[2] == "at":
      result.addEquation(parts[3].parsePoint(), [(label, 1.toRational())])
    elif parts[3] == "from":
      let anchor = parts[4]
      result.addEquation(
        parts[2].parsePoint(), [(label, 1.toRational()), (anchor, -1.toRational())]
      )
    elif parts[2] == "between":
      result.addEquation(
        (x: 0.toRational(), y: 0.toRational()),
        [
          (label, 2.toRational()),
          (parts[3], -1.toRational()),
          (parts[5], -1.toRational()),
        ],
      )

proc part1*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let pos = res["SHOVEL"].value
  return fmt"{pos.x.toInt()},{pos.y.toInt()}"

proc part2*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let pos = res["X"].value
  return fmt"{pos.x.toInt()},{pos.y.toInt()}"

when isMainModule:
  let input = readFile "./inputs/day07.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
