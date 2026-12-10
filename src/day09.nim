import std/strutils
import std/sequtils
import std/math
import std/deques
import std/tables
import std/sugar

import lib/geom
import lib/grid
import lib/disjoint

type
  Connection = enum
    Connected
    Disconnected
    Unknown

  Dir = enum
    U
    R
    D
    L

  Trace = enum
    Wall = "#"
    Open = "·"
    UD = "│"
    LR = "─"
    DR = "┌"
    DL = "┐"
    UR = "└"
    UL = "┘"

  Cell = object
    value: char
    right: Connection
    bottom: Connection

  CircuitBoard = Grid[Cell]

const
  Connections: array[Trace, array[Dir, Connection]] = [
    Wall: [Disconnected, Disconnected, Disconnected, Disconnected],
    Open: [Unknown, Unknown, Unknown, Unknown],
    UD: [Connected, Disconnected, Connected, Disconnected],
    LR: [Disconnected, Connected, Disconnected, Connected],
    DR: [Disconnected, Connected, Connected, Disconnected],
    DL: [Disconnected, Disconnected, Connected, Connected],
    UR: [Connected, Connected, Disconnected, Disconnected],
    UL: [Connected, Disconnected, Disconnected, Connected],
  ]

  DirOffset: array[Dir, Pos] = [U: Up, R: Right, D: Down, L: Left]

  DirInvert: array[Dir, Dir] = [U: D, R: L, D: U, L: R]

  TraceCost: array[Trace, int] =
    [Wall: 0, Open: 0, UD: 2, LR: 3, DR: 5, DL: 7, UR: 11, UL: 13]

proc charToTrace(c: char): Trace =
  case c
  of '#': Wall
  of '.': Open
  of '|': UD
  of '-': LR
  of 'F': DR
  of '7': DL
  of 'L': UR
  of 'J': UL
  else: Wall

proc toTrace(connections: array[Dir, Connection]): Trace =
  result = Open
  for t, c in Connections:
    if c == connections:
      return t

proc `$`(connections: array[Dir, Connection]): string =
  for t, c in Connections:
    if c == connections:
      return $t

  result = "?"

proc getCost(g: Grid[array[Dir, Connection]]): int =
  for pos, c in g:
    let baseCost = 1 + pos.y + (pos.x * 1000)
    result += baseCost * TraceCost[c.toTrace()]

proc part1*(input: string): int =
  var grid = input.strip().toGrid('\n', (v, _) => Connections[v.charToTrace()])

  var queue = initDeque[Pos]()

  # connect all initially given traces with their neighbors and add them to the queue
  for pos, c in grid.mpairs:
    queue.addLast(pos)
    for dir, offset in DirOffset:
      # only consider actual connections
      if c[dir] != Unknown:
        continue

      if not grid.contains(pos + offset):
        c[dir] = Disconnected
      elif grid[pos + offset][DirInvert[dir]] == Disconnected:
        c[dir] = Disconnected
      elif grid[pos + offset][DirInvert[dir]] == Connected:
        c[dir] = Connected

  # connect both traces and add them back to the queue
  proc connect(a, b: Pos, connect: bool) =
    let state = if connect: Connected else: Disconnected

    let delta = b - a
    for dir, offset in DirOffset:
      if delta == offset:
        grid[a][dir] = state
        grid[b][DirInvert[dir]] = state

    queue.addLast(a)
    queue.addLast(b)

  while queue.len() > 0:
    let pos = queue.popFirst()
    var connections = grid[pos]

    let connected = connections.countIt(it == Connected)
    let unknown = connections.countIt(it == Unknown)

    if connected == 2:
      for dir, c in connections:
        if c == Unknown:
          pos.connect(pos + DirOffset[dir], false)
    elif connected + unknown <= 2:
      for dir, c in connections:
        if c == Unknown:
          pos.connect(pos + DirOffset[dir], true)

  result = grid.getCost()

proc part2*(input: string): int =
  var grid = input.strip().toGrid('\n', (v, _) => Connections[v.charToTrace()])

  var segments = initDisjointSet[Pos]()
  var queue = initDeque[Pos]()

  # sets the connection and joins the segments if they connect
  proc connect(a, b: Pos, connect: bool) =
    if connect:
      segments.union(a, b)

    let state = if connect: Connected else: Disconnected
    let delta = b - a
    for dir, offset in DirOffset:
      if delta == offset:
        grid[a][dir] = state
        grid[b][DirInvert[dir]] = state

  # add all non-walls to the queue and create segments
  for pos, c in grid.mpairs:
    if c.anyIt(it != Disconnected):
      queue.addLast(pos)
      segments.makeSet(pos)

  # set initial connections for given traces/walls
  for pos, c in grid.mpairs:
    for dir, offset in DirOffset:
      # outside the grid, disconnect
      if not grid.contains(pos + offset):
        c[dir] = Disconnected
      # neighbor is set to disconnected
      elif grid[pos + offset][DirInvert[dir]] == Disconnected:
        c[dir] = Disconnected
      # neighbor is set to connected
      elif grid[pos + offset][DirInvert[dir]] == Connected:
        c[dir] = Connected
        # join the segments
        segments.union(pos, pos + offset)

  # while there are unknown traces
  while queue.len() > 0:
    let pos = queue.popFirst()
    var connections = grid[pos]

    # if we don't have exactly one segment, we need to check if unknown connections point to the same segment
    if segments.setsCount() != 1:
      for dir, n in DirOffset:
        if connections[dir] == Unknown and segments.sameSet(pos, pos + n):
          connect(pos, pos + n, false)

    # count connected and disconnected sides
    let connected = connections.countIt(it == Connected)
    let disconnected = connections.countIt(it == Disconnected)

    # exactly two connected sides: set all unknown to disconnected
    if connected == 2:
      for dir, c in connections:
        if c == Unknown:
          pos.connect(pos + DirOffset[dir], false)
    # exactly two disconnected sides: set all unknown to connected
    elif disconnected == 2:
      for dir, c in connections:
        if c == Unknown:
          pos.connect(pos + DirOffset[dir], true)
    # if there are still unknown sides, add back to the queue
    elif connected + disconnected != 4:
      queue.addLast(pos)

  result = grid.getCost()

when isMainModule:
  let input = readFile "./inputs/day09.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
