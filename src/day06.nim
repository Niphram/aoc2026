import std/intsets
import std/math
import std/sequtils
import std/strutils
import std/tables
import std/intsets
import std/strformat

import lib/graph

proc parseInput(input: string): Graph[int] =
  for line in input.strip().splitLines:
    let s = line.split('-', 1)
    let id = s[0].parseInt()
    let others = s[1].split(',')

    for o in others:
      result.addConnection(id, o.parseInt())

proc pop(s: var IntSet): int =
  for v in s:
    s.excl(v)
    return v

proc smallest(t: Table[int, int]): int =
  var minVal = high(int)
  for (key, val) in t.pairs:
    if val < minVal:
      minVal = val
      result = key

proc part1*(input: string): int =
  var lights = input.parseInput()

  # Find a corner (light that has 2 connections)
  var corner: int
  for (light, connections) in lights.pairs:
    if connections.len() == 2:
      corner = light
      break

  var diagonal = newSeq[int]()
  var checks = @[corner]

  # Walk along the diagonal
  while checks.len() > 0:
    diagonal = diagonal.concat(checks)

    var nextChecks = newSeq[int]()

    for (light, connections) in lights.pairs:
      if checks.allIt(connections.contains(it)):
        nextChecks.add(light)
        for c in checks:
          lights.delConnection(light, c)

    checks = nextChecks

  # return the median element of the diagonal
  result = diagonal[diagonal.len() div 2]

proc part2*(
    input: string, knownLocations: Table[int, (int, int)], target: int
): string =
  var lights = input.parseInput()

  let fieldSize = int(sqrt(float32(lights.len())))

  proc findDistances(lights: Graph[int], start: int, others: IntSet): Table[int, int] =
    var seen = initIntSet()
    var checks = [start].toIntSet()
    var dis = 0
    while checks.len() > 0:
      var nextChecks = IntSet()
      for c in checks:
        if seen.containsOrIncl(c):
          continue
        if others.contains(c):
          result[c] = dis
        nextChecks = nextChecks + lights[c].toIntSet()

      checks = nextChecks
      inc(dis)

  var corners = newSeq[int]()
  for (l, c) in lights.pairs:
    if c.len() == 2:
      corners.add(l)

  # Just to be safe
  assert corners.len() == 4

  # choose one corner as the base
  let corner1 = corners[0]
  # choose closest corner as the bottom-right (positive X)
  let cornerDistances =
    lights.findDistances(corner1, corners[1 .. high(corners)].toIntSet())
  let corner2 = cornerDistances.smallest()

  var targetLocations = [target].toIntSet()
  for t in knownLocations.keys:
    targetLocations.incl(t)

  let d1 = lights.findDistances(corner1, targetLocations)
  let d2 = lights.findDistances(corner2, targetLocations)

  var relativePositions = initTable[int, (int, int)]()
  for k in targetLocations:
    let x = (d1[k] - d2[k] + fieldSize - 1) div 2
    let y = d1[k] - x
    relativePositions[k] = (x, y)

  func sub(a, b: (int, int)): (int, int) =
    return (a[0] - b[0], a[1] - b[1])

  let testNodes = toSeq(knownLocations.keys)

  let a = testNodes[0]
  for b in testNodes[1 ..^ 1]:
    let relTarget = knownLocations[a].sub(knownLocations[b])

    if abs(relTarget[0]) != abs(relativePositions[a].sub(relativePositions[b])[0]):
      for p in relativePositions.mvalues:
        let t = p[0]
        p[0] = p[1]
        p[1] = t

    if relTarget[0] != relativePositions[a].sub(relativePositions[b])[0]:
      for p in relativePositions.mvalues:
        p[0] = -p[0]

    if relTarget[1] != relativePositions[a].sub(relativePositions[b])[1]:
      for p in relativePositions.mvalues:
        p[1] = -p[1]

  let offset = (
    knownLocations[a][0] - relativePositions[a][0],
    knownLocations[a][1] - relativePositions[a][1],
  )

  let targetPos =
    (relativePositions[target][0] + offset[0], relativePositions[target][1] + offset[1])

  result = fmt"{targetPos[0]},{targetPos[1]}"

when isMainModule:
  let input = readFile "./inputs/day06.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ",
    part2(input, {1: (47, 30), 2: (29, 59), 3: (56, 35)}.toTable(), 2026)
