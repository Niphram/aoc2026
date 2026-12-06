import std/math
import std/sequtils
import std/strutils
import std/tables
import std/strformat

import lib/graph
import lib/geom

proc parseInput(input: string): Graph[int] =
  for line in input.strip().splitLines:
    let s = line.split('-', 1)
    let id = s[0].parseInt()
    let others = s[1].split(',')

    for o in others:
      result.addConnection(id, o.parseInt())

proc largestVal(t: Table[int, int]): int =
  result = low(int)
  for val in t.values:
    if val > result:
      result = val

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

#[
1. determine corners (nodes with exactly 2 neighbors)
2. calculate distances to all nodes from one corner
3. choose adjacend corner (closest other corner)
4. also calculate distances from that second corner

Now we have two points on the same axis and with a known distance.
Using the calculated distance maps we can calculate the relative positions of all other nodes in our coordinate system

5. Calculate relative positions of the known lights (1, 2, 3) and the target light
6. Calculate the relative offset between light 1->2 and 1->3 (both the actual known offset and in our coordinate system)
7. Reflect locations across the x=y line, if the offsets are not parallel
   - This will rotate the offset to be parallel with the actual offset
8. Reflect locations across the x and y axis if necessary

Now all points should be correctly aligned to the target coordinate system, just shifted by some offset

9. Calculate that offset and apply it to the target
]#

proc part2*(input: string, knownLocations: Table[int, PointI], target: int): string =
  var lights = input.parseInput()

  # find corners (lights with 2 neighbors)
  var corners = newSeq[int]()
  for (l, c) in lights.pairs:
    if c.len() == 2:
      corners.add(l)

  # Just to be safe, there should be 4 corners
  assert corners.len() == 4

  # choose one corner as the base
  let corner1 = corners[0]
  # choose closest corner as the bottom-right (positive X)
  let d1 = lights.bfs(corner1)
  let corner2 = corners[1 ..^ 1].min(
    proc(a, b: int): int =
      d1[a] - d1[b]
  )

  # use corner distances to calculate field size
  let fieldSize = d1.largestVal() div 2

  # Calculate distances from second corner
  let d2 = lights.bfs(corner2)

  # relative positions according to the coordinate system defined by corner1 and corner2
  var relativePositions = initTable[int, PointI]()
  var trackedLocations = toSeq(knownLocations.keys)
  trackedLocations.add(target)
  for k in trackedLocations:
    let x = (d1[k] - d2[k] + fieldSize) div 2
    let y = d1[k] - x
    relativePositions[k] = (x: x, y: y)

  let trackedLights = toSeq(knownLocations.keys)
  let a = trackedLights[0]

  var knownA = addr knownLocations[a]
  var relA = addr relativePositions[a]

  # use relative positions between known targets
  for b in trackedLights[1 ..^ 1]:
    let relTarget = (knownA[] - knownLocations[b])
    var relB = addr relativePositions[b]

    # if vectors are not parallel, swap x and y
    if abs(relTarget) != abs(relA[] - relB[]):
      for p in relativePositions.mvalues:
        p.swap()

    # if x is inverted, flip all x positions
    if relTarget.x != (relA[] - relB[]).x:
      for p in relativePositions.mvalues:
        p.flipX()

    # if y is inverted, flip all y positions
    if relTarget.y != (relA[] - relB[]).y:
      for p in relativePositions.mvalues:
        p.flipY()

    # relative positions should now match
    assert relTarget == relA[] - relB[]

  # add offset to relative position of the target
  let targetPos = relativePositions[target] + knownA[] - relA[]

  result = fmt"{targetPos.x},{targetPos.y}"

when isMainModule:
  let input = readFile "./inputs/day06.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ",
    part2(
      input, {1: (x: 47, y: 30), 2: (x: 29, y: 59), 3: (x: 56, y: 35)}.toTable(), 2026
    )
