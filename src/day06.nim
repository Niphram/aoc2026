import std/intsets
import std/math
import std/sequtils
import std/strutils
import std/tables
import std/parseutils
import std/strscans

type LightObject = object
  neighbors: seq[string]

proc part1*(input: string): int =
  var lights = initTable[string, LightObject]()

  for line in input.strip().splitLines:
    let s = line.split('-', 1)
    let id = s[0]
    let others = s[1].split(',')

    if lights.hasKey(id):
      for o in others:
        lights[id].neighbors.addUnique(o)
    else:
      lights[id] = LightObject(neighbors: others)

    for o in others:
      if lights.hasKey(o):
        lights[o].neighbors.addUnique(id)
      else:
        lights[o] = LightObject(neighbors: @[id])

  var cornerId: string
  for (id, light) in lights.pairs:
    if light.neighbors.len() == 2:
      cornerId = id
      lights.del(id)
      break

  var diagonal = @[cornerId]
  var checks = @[cornerId]

  while true:
    var candidates = newSeq[string]()
    for (id, light) in lights.pairs:
      if checks.allIt(light.neighbors.contains(it)):
        candidates.addUnique(id)
    for c in candidates:
      lights.del(c)
      diagonal.add(c)
    if candidates.len() == 0:
      break
    checks = candidates

  result = diagonal[diagonal.len() div 2].parseInt()

# Part 2 was a "print some data and manually evaluate it"-kind-of-day
# Hopefully I'll get around to write an actual solution
proc part2*(input: string): int =
  var lights = initTable[string, LightObject]()

  for line in input.strip().splitLines:
    let s = line.split('-', 1)
    let id = s[0]
    let others = s[1].split(',')

    if lights.hasKey(id):
      for o in others:
        lights[id].neighbors.addUnique(o)
    else:
      lights[id] = LightObject(neighbors: others)

    for o in others:
      if lights.hasKey(o):
        lights[o].neighbors.addUnique(id)
      else:
        lights[o] = LightObject(neighbors: @[id])

  echo lights.len()

  var cornerIds = newSeq[string]()
  for (id, light) in lights.pairs:
    if light.neighbors.len() == 2:
      cornerIds.add(id)

  echo cornerIds
  let cornerId = cornerIds[1]
  lights.del(cornerIds[1])

  var diagonal = @[cornerId]
  var checks = @[cornerId]

  var diagIdx = 0

  while true:
    diagIdx += 1
    var candidates = newSeq[string]()
    for (id, light) in lights.pairs:
      if checks.anyIt(light.neighbors.contains(it)):
        candidates.addUnique(id)
    for c in candidates:
      if ["1291", "1", "2", "3", "2026"].contains(c):
        echo c, " is at diag ", diagIdx
      lights.del(c)
      diagonal.add(c)
    if candidates.len() == 0:
      break
    checks = candidates

  result = diagonal[diagonal.len() div 2].parseInt()

when isMainModule:
  let input = readFile "./inputs/day06.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
