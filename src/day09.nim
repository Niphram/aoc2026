import std/strutils
import std/sequtils
import std/math
import std/sets
import std/deques
import std/tables

import lib/geom
import lib/grid

type
  Pos = Point[int]

  Dir = enum
    T
    R
    B
    L

  Connection = enum
    Connected = (0, "O")
    Disconnected = (1, "X")
    Unknown = (2, "?")

  Trace = object
    value: char
    neighbors: array[Dir, Connection]

  CircuitBoard = Grid[Trace]

proc traceCost(v: char): int =
  case v
  of '|': 2
  of '-': 3
  of 'F': 5
  of '7': 7
  of 'L': 11
  of 'J': 13
  else: 0

proc traceSymbol(v: char): string =
  case v
  of '.': "•"
  of '#': "#"
  of '|': "│"
  of '-': "─"
  of 'F': "┌"
  of '7': "┐"
  of 'L': "└"
  of 'J': "┘"
  else: "?"

proc `$`(t: array[Dir, Connection]): string =
  result = "?"

  if t[T] == Connected and t[B] == Connected:
    result = "│"
  elif t[L] == Connected and t[R] == Connected:
    result = "─"
  elif t[B] == Connected and t[R] == Connected:
    result = "┌"
  elif t[B] == Connected and t[L] == Connected:
    result = "┐"
  elif t[T] == Connected and t[R] == Connected:
    result = "└"
  elif t[T] == Connected and t[L] == Connected:
    result = "┘"
  elif t.allIt(it == Disconnected):
    result = "#"
  else:
    for c in t:
      result &= $c

const DirOpposite = [T: B, R: L, B: T, L: R]

const DirOffset = [T: (x: 0, y: -1), R: (x: 1, y: 0), B: (x: 0, y: 1), L: (x: -1, y: 0)]

const TraceConnections = {
  '-': [L, R], '7': [L, B], 'F': [B, R], 'J': [L, T], 'L': [T, R], '|': [T, B]
}.toTable()

proc `$`(t: Trace): string =
  result = $t.neighbors

proc needConnections(g: Grid[char], x, y: int): char =
  var t = g.getOrDefault(x, y - 1, '#')
  var b = g.getOrDefault(x, y + 1, '#')
  var l = g.getOrDefault(x - 1, y, '#')
  var r = g.getOrDefault(x + 1, y, '#')

  if g[x, y] != '.':
    return g[x, y]

  if t == 'L' or t == '-' or t == 'J':
    t = '#'
  if b == 'F' or b == '-' or b == '7':
    b = '#'
  if l == 'J' or l == '|' or l == '7':
    l = '#'
  if r == 'L' or r == '|' or r == 'F':
    r = '#'

  if t == 'F' or t == '|' or t == '7':
    t = '+'
  if b == 'J' or b == '|' or b == 'L':
    b = '+'
  if l == 'F' or l == '-' or l == 'L':
    l = '+'
  if r == 'J' or r == '-' or r == '7':
    r = '+'

  if t == '#' and l == '#':
    'F'
  elif t == '#' and r == '#':
    '7'
  elif b == '#' and l == '#':
    'L'
  elif b == '#' and r == '#':
    'J'
  elif t == '#' and b == '#':
    '-'
  elif l == '#' and r == '#':
    '|'
  elif t == '+' and b == '+':
    '|'
  elif l == '+' and r == '+':
    '-'
  elif l == '+' and t == '+':
    'J'
  elif b == '+' and r == '+':
    'F'
  elif l == '+' and b == '+':
    '7'
  elif t == '+' and r == '+':
    'L'
  else:
    '.'

proc cost(t: array[Dir, Connection], x, y: int): int =
  let posFactor = 1 + y + (x * 1000)

  var traceVal = 0

  if t[T] == Connected and t[B] == Connected:
    traceVal = 2
  elif t[L] == Connected and t[R] == Connected:
    traceVal = 3
  elif t[B] == Connected and t[R] == Connected:
    traceVal = 5
  elif t[B] == Connected and t[L] == Connected:
    traceVal = 7
  elif t[T] == Connected and t[R] == Connected:
    traceVal = 11
  elif t[T] == Connected and t[L] == Connected:
    traceVal = 13

  result = posFactor * traceVal

proc part1*(input: string): int =
  var grid = input.strip().toGrid('\n')

  var foundSome = true
  while foundSome:
    foundSome = false
    for pos, val in grid.mpairs:
      let newTrace = grid.needConnections(pos[0], pos[1])
      if newTrace != val:
        foundSome = true
      val = newTrace

  for pos, val in grid.pairs:
    let c =
      case val
      of '|': 2
      of '-': 3
      of 'F': 5
      of '7': 7
      of 'L': 11
      of 'J': 13
      else: 0

    result += (1 + pos.y + (pos.x * 1000)) * c

proc part2*(input: string): int =
  var segments = initTable[tuple[x, y: int], int]()
  var pending = initDeque[Pos]()

  var segmentCount = 0

  proc setPending(pos: tuple[x, y: int]) =
    if not pending.contains(pos):
      pending.addLast(pos)

  proc combine(segments: var Table[tuple[x, y: int], int], a, b: tuple[x, y: int]) =
    let aSeg = segments[a]
    let bSeg = segments[b]

    if aSeg != bSeg:
      segmentCount -= 1
      for v in segments.mvalues:
        if v == bSeg:
          v = aSeg

  proc sameSegment(
      segments: Table[tuple[x, y: int], int], a, b: tuple[x, y: int]
  ): bool =
    var aSeg = segments[a]
    var bSeg = segments[b]

    result = bSeg == aSeg

  var board = input.strip().toGrid(
      '\n',
      proc(v: char, pos: (int, int)): Trace =
        result =
          Trace(value: v, neighbors: [T: Unknown, R: Unknown, B: Unknown, L: Unknown]),
    )

  proc decide(pos: tuple[x, y: int], dir: Dir, connect: bool) =
    let n = pos + DirOffset[dir]

    if connect:
      board[pos.x, pos.y].neighbors[dir] = Connected
      board[n.x, n.y].neighbors[DirOpposite[dir]] = Connected
      segments.combine(pos, n)
    else:
      board[pos.x, pos.y].neighbors[dir] = Disconnected
      board[n.x, n.y].neighbors[DirOpposite[dir]] = Disconnected

    setPending(pos)
    setPending(n)

  # Remove walls from all open connections
  for pos, t in board.mpairs:
    if t.value == '#':
      t.neighbors = [Disconnected, Disconnected, Disconnected, Disconnected]
    else:
      for dir in [T, L, B, R]:
        let n = DirOffset[dir] + pos
        if n.x < 0 or n.x >= board.width or n.y < 0 or n.y >= board.height or
            board[n.x, n.y].value == '#':
          t.neighbors[dir] = Disconnected
      inc(segmentCount)
      segments[pos] = segmentCount
      setPending(pos)

  # Traversal
  for pos, t in board.mpairs:
    if t.value == '#' or t.value == '.':
      continue
    # connect all traces
    for dir in TraceConnections[t.value]:
      decide(pos, dir, true)

  while pending.len() > 0:
    let pos = pending.popFirst()

    var t = board[pos.x, pos.y]

    let connected = t.neighbors.countIt(it == Connected)
    let unknown = t.neighbors.countIt(it == Unknown)

    if connected == 2:
      for dir, adj in t.neighbors.pairs:
        if adj == Unknown:
          decide(pos, dir, false)
    elif connected + unknown <= 2:
      for dir, adj in t.neighbors.pairs:
        if adj == Unknown:
          decide(pos, dir, true)

    if segmentCount > 1:
      for pos, t in board.pairs:
        for dir, adj in t.neighbors.pairs:
          if adj == Unknown and segments.sameSegment(pos, pos + DirOffset[dir]):
            decide(pos, dir, false)

  for pos, val in board.pairs:
    result += cost(val.neighbors, pos[0], pos[1])

when isMainModule:
  let input = readFile "./inputs/day09.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
