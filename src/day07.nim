import std/strutils
import std/tables
import std/sequtils
import std/math
import std/strformat

import lib/linalg

proc parseInput(input: string): System =
  for line in input.strip().splitLines:
    let parts = toSeq(line.splitWhitespace)
    let label = parts[0]

    assert parts[1] == "is"

    if parts[2] == "at":
      let pos = parts[3].split(",")
      result.addEquation(pos[0].parseFloat(), [("x_" & label, 1.0)])
      result.addEquation(pos[1].parseFloat(), [("y_" & label, 1.0)])
    elif parts[3] == "from":
      let anchor = parts[4]
      let pos = parts[2].split(",")
      result.addEquation(
        pos[0].parseFloat(), [("x_" & label, 1.0), ("x_" & anchor, -1.0)]
      )
      result.addEquation(
        pos[1].parseFloat(), [("y_" & label, 1.0), ("y_" & anchor, -1.0)]
      )
    elif parts[2] == "between":
      result.addEquation(
        0.0, [("x_" & label, 2.0), ("x_" & parts[3], -1.0), ("x_" & parts[5], -1.0)]
      )
      result.addEquation(
        0.0, [("y_" & label, 2.0), ("y_" & parts[3], -1.0), ("y_" & parts[5], -1.0)]
      )

proc part1*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let x = int(res["x_SHOVEL"].value)
  let y = int(res["y_SHOVEL"].value)

  return fmt"{x},{y}"

proc part2*(input: string): string =
  var equations = input.parseInput()

  let res = equations.gaussianElimination()

  let x = int(res["x_X"].value)
  let y = int(res["y_X"].value)

  return fmt"{x},{y}"

when isMainModule:
  let input = readFile "./inputs/day07.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
