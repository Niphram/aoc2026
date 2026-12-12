import std/strutils
import std/sequtils
import std/math
import std/sets
import std/heapqueue
import std/tables
import std/sugar

import lib/geom
import lib/grid
import lib/bfs

# State for part 2
type SearchState = object
  positions: seq[Pos]
  iteration: int
  maxDistance: int

proc heuristic(s: SearchState): int =
  s.iteration + s.maxDistance

proc `<`(a, b: SearchState): bool =
  a.heuristic() < b.heuristic()

proc part1*(input: string): int =
  result = 1

  let segments = input.strip().split("\n\n")

  for seg in segments:
    let grid = seg.strip().toGrid('\n')

    # find shelters
    let shelters = collect:
      for pos, s in grid:
        if s == 'S':
          pos

    # do a breadth first search starting at the shelters
    let distances = grid.bfs(shelters, (s) => s != '#')

    # take distances to calculate score
    var minInstructions = 0
    for pos, v in grid:
      if v == '@':
        minInstructions += distances[pos]

    result *= minInstructions

proc part2*(input: string): int =
  result = 1

  let segments = input.strip().split("\n\n")

  for seg in segments:
    let grid = seg.strip().toGrid('\n')

    # start the same as part 1 to get distances (used for the A* heuristic)
    let shelters = collect:
      for pos, s in grid:
        if s == 'S':
          pos

    let distances = grid.bfs(shelters, (s) => s != '#')

    # get maximum distance for a list of positions
    proc maxDis(positions: openArray[Pos]): int =
      for pos in positions:
        result = max(result, distances[pos])

    # find robots (starting positions)
    let robots = collect:
      for pos, s in grid:
        if s == '@':
          pos

    # priority queue for the robot positions
    var queue = [
      SearchState(positions: robots, iteration: 0, maxDistance: robots.maxDis())
    ].toHeapQueue()
    # set of seen robot positions
    var seen = [robots].toHashSet()

    # simplified A*, since there are no loops and we already know the distances
    while queue.len() > 0:
      let state = queue.pop()

      # if we find the shelters we can stop
      if state.positions == shelters:
        result *= state.iteration
        break

      # try to move robots in a direction
      for offset in Orthogonal:
        let nextPositions = state.positions.mapIt(
          block:
            let n = offset + it
            if grid.getOrDefault(n, '#') != '#': n else: it
        )

        # add the new positions to the seen-set and skip if they were already in there
        if seen.containsOrIncl(nextPositions):
          continue

        # push the new state to the priority queue
        queue.push(
          SearchState(
            positions: nextPositions,
            iteration: state.iteration + 1,
            maxDistance: nextPositions.maxDis(),
          )
        )

when isMainModule:
  let input = readFile "./inputs/day10.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
