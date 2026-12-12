import std/strutils
import std/math
import std/sugar
import std/tables

import lib/grid
import lib/geom
import lib/bfs

type
  Direction = enum
    T
    R
    B
    L

  ExtraCost = array[Direction, array[Direction, int]]

  RoomTuple = tuple[recursive: Grid[char], mundane: Grid[char]]

const
  Directions: array[Direction, Pos] = [T: Up, R: Right, B: Down, L: Left]

  DirInvert: array[Direction, Direction] = [T: B, R: L, B: T, L: R]

proc doorDistances(
    grid: Grid[char], costs: Table[char, Table[(Direction, Direction), int]]
): Table[(Direction, Direction), int] =
  let size = grid.width

  let doors = {
    T: (x: size div 2, y: 0),
    R: (x: size - 1, y: size div 2),
    B: (x: size div 2, y: size - 1),
    L: (x: 0, y: size div 2),
  }.toTable()

  proc costFn(pos: (Pos, Direction)): seq[((Pos, Direction), int)] =
    for dir, offset in Directions:
      if dir == pos[1] and grid.contains(pos[0] + offset) and
          grid[pos[0] + offset] != '#':
        result.add(((pos[0] + offset, DirInvert[dir]), 1))
      elif costs.hasKey(grid[pos[0]]):
        let cost = costs[grid[pos[0]]]
        if cost.hasKey((pos[1], dir)):
          result.add(((pos[0], dir), cost[(pos[1], dir)]))

  for d, start in doors:
    let distances = bfs([(start, d)], costFn)
    for d2, exit in doors:
      if distances.hasKey((exit, d2)):
        result[(d, d2)] = distances[(exit, d2)]

proc part1*(input: string): int =
  let rooms = collect:
    for schematic in input.strip().split("\n\n\n"):
      let parts = schematic.split("\n\n")
      let roomName = parts[0][6]
      let recursive = parts[1].toGrid('\n')
      let mundane = parts[2].toGrid('\n')

      {roomName: (recursive: recursive, mundane: mundane)}

  var cost: ExtraCost
  for d1 in [T, R, B, L]:
    for d2 in [T, R, B, L]:
      cost[d1][d2] = if d1 == d2: -1 else: 0

  var extraCosts = {'.': cost}.toTable()

  var adjacencyCosts = initTable[char, Table[(Direction, Direction), int]]()
  adjacencyCosts['.'] = collect:
    for dS, _ in Directions:
      for dE, _ in Directions:
        {(dS, dE): 0}

  var nextCosts = initTable[char, Table[(Direction, Direction), int]]()
  for name, grids in rooms:
    nextCosts[name] = doorDistances(grids.mundane, adjacencyCosts)
  adjacencyCosts = nextCosts

  for _ in 0 .. 7:
    var nextCosts = initTable[char, Table[(Direction, Direction), int]]()
    for name, grids in rooms:
      nextCosts[name] = doorDistances(grids.recursive, adjacencyCosts)
    adjacencyCosts = nextCosts

  let grid = rooms['T'].recursive

  let starts = collect:
    for y in 0 ..< grid.height:
      ((x: 0, y: y), L)

  proc costFn(pos: (Pos, Direction)): seq[((Pos, Direction), int)] =
    for dir, offset in Directions:
      if dir == pos[1] and grid.contains(pos[0] + offset) and
          grid[pos[0] + offset] != '#':
        result.add(((pos[0] + offset, DirInvert[dir]), 1))
      elif adjacencyCosts.hasKey(grid[pos[0]]):
        let cost = adjacencyCosts[grid[pos[0]]]
        if cost.hasKey((pos[1], dir)):
          result.add(((pos[0], dir), cost[(pos[1], dir)]))

  let distances = bfs(starts, costFn)

  result = high(int)
  for y in 0 ..< grid.height:
    if distances.hasKey(((x: grid.width - 1, y: y), R)):
      result = min(result, distances[((x: grid.width - 1, y: y), R)])

when isMainModule:
  let input = readFile "./inputs/day12.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
