import std/strutils
import std/math
import std/sugar
import std/tables

import lib/grid
import lib/geom
import lib/bfs

type Direction = enum
  T
  R
  B
  L

const
  Directions: array[Direction, Pos] = [T: Up, R: Right, B: Down, L: Left]

  DirInvert: array[Direction, Direction] = [T: B, R: L, B: T, L: R]

# creates a cost function closure.
# procedure should return a list of valid candidates from the given location
# 1. moving between rooms (e.g. going from the left door of a room to the right door of the room at (-1,0)) costs 1 
#    (unless the other "room" is a wall '#'. relevant for the first iteration)
# 2. staying in the same and going to another door is determined by the costs table
proc makeCostProc(
    grid: Grid[char], costs: Table[char, Table[(Direction, Direction), int]]
): ((Pos, Direction)) -> seq[((Pos, Direction), int)] =
  result = proc(loc: (Pos, Direction)): seq[((Pos, Direction), int)] =
    for dir, offset in Directions:
      if dir == loc[1] and grid.contains(loc[0] + offset) and
          grid[loc[0] + offset] != '#':
        result.add(((loc[0] + offset, DirInvert[dir]), 1))
      else:
        costs.withValue(grid[loc[0]], doorCosts):
          doorCosts.withValue((loc[1], dir), cost):
            result.add(((loc[0], dir), cost))

proc doorDistances(
    grid: Grid[char], costs: Table[char, Table[(Direction, Direction), int]]
): Table[(Direction, Direction), int] =
  let size = grid.width

  # mapping of direction to door location
  let doors = collect:
    for d, o in Directions:
      {d: ((x: size, y: size) div 2) + ((o * size) div 2)}

  let costFn = makeCostProc(grid, costs)

  for d, start in doors:
    # do a bfs for every door
    let distances = bfs([(start, d)], costFn)
    # add door-to-door distances to result (only if reachable)
    for d2, exit in doors:
      distances.withValue((exit, d2), cost):
        result[(d, d2)] = cost

proc part1*(input: string): int =
  let rooms = collect:
    for schematic in input.strip().split("\n\n\n"):
      let parts = schematic.split("\n\n")
      let roomName = parts[0][6]
      let recursive = parts[1].toGrid('\n')
      let mundane = parts[2].toGrid('\n')

      {roomName: (recursive: recursive, mundane: mundane)}

  # contains the cost for every room to go from door A to door B.
  # at the very start, we treat '.' as a room where it is free to go from any "door" to any other
  # allows us to reuse the same cost function for the entire solution
  var adjacencyCosts = initTable[char, Table[(Direction, Direction), int]]()
  adjacencyCosts['.'] = collect:
    for dS, _ in Directions:
      for dE, _ in Directions:
        {(dS, dE): 0}

  # calculate door-to-door costs for every mundane blueprint
  var nextCosts = initTable[char, Table[(Direction, Direction), int]]()
  for name, grids in rooms:
    nextCosts[name] = doorDistances(grids.mundane, adjacencyCosts)
  adjacencyCosts = nextCosts

  # calculate door-to-door costs for every recursive blueprint (using the previously calculated costs).
  # repeat 8 times for the recursions
  for _ in 0 .. 7:
    var nextCosts = initTable[char, Table[(Direction, Direction), int]]()
    for name, grids in rooms:
      nextCosts[name] = doorDistances(grids.recursive, adjacencyCosts)
    adjacencyCosts = nextCosts

  let roomTRecursive = rooms['T'].recursive

  # list of all starting points (every left-most door in the blueprint)
  let starts = collect:
    for y in 0 ..< roomTRecursive.height:
      ((x: 0, y: y), L)

  # final bfs, starting at all the left entrances
  let distances = bfs(starts, makeCostProc(roomTRecursive, adjacencyCosts))

  # finding the smallest cost for all right exits
  result = high(int)
  for y in 0 ..< roomTRecursive.height:
    distances.withValue(((x: roomTRecursive.width - 1, y: y), R), cost):
      result = min(result, cost)

when isMainModule:
  let input = readFile "./inputs/day12.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
