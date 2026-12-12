import std/options
import std/tables
import std/deques
import std/sugar

import geom

type
  Pos* = Point[int]

  Grid*[T] = object
    data: seq[T]
    width: int
    height: int

const
  Up* = (x: 0, y: -1).Pos
  Right* = (x: 1, y: 0).Pos
  Down* = (x: 0, y: 1).Pos
  Left* = (x: -1, y: 0).Pos

template `width`*[T](g: Grid[T]): int =
  g.width

template `height`*[T](g: Grid[T]): int =
  g.height

proc toGrid*[T](data: openArray[T], sep: T): Grid[T] =
  result = Grid[T]()

  result.width = data.find(sep)
  if result.width == -1:
    result.width = data.len()

  result.height = (data.len() div (result.width + 1)) + 1

  for y in 0 ..< result.height:
    for x in 0 ..< result.width:
      result.data.add(data[x + y * (result.width + 1)])

proc toGrid*[T, R](
    data: openArray[T], sep: T, map: (T, Pos) -> R
): Grid[R] {.effectsOf: map.} =
  result = Grid[R]()

  result.width = data.find(sep)
  if result.width == -1:
    result.width = data.len()

  result.height = (data.len() div (result.width + 1)) + 1

  for y in 0 ..< result.height:
    for x in 0 ..< result.width:
      let pos = (x: x, y: y)
      result.data.add(map(data[x + y * (result.width + 1)], pos))

iterator pairs*[T](g: Grid[T]): (Pos, T) =
  for y in 0 ..< g.height:
    for x in 0 ..< g.width:
      yield ((x: x, y: y), g.data[x + y * g.width])

iterator mpairs*[T](g: var Grid[T]): (Pos, var T) =
  for y in 0 ..< g.height:
    for x in 0 ..< g.width:
      yield ((x: x, y: y), g.data[x + y * g.width])

proc `[]`*[T](g: Grid[T], x, y: int): T =
  g.data[x + y * g.width]

proc `[]`*[T](g: Grid[T], pos: Pos): T =
  g[pos.x, pos.y]

proc `[]`*[T](g: var Grid[T], x, y: int): var T =
  g.data[x + y * g.width]

proc `[]`*[T](g: var Grid[T], pos: Pos): var T =
  g[pos.x, pos.y]

proc contains*[T](g: Grid[T], pos: Pos): bool =
  result = pos.x >= 0 and pos.x < g.width and pos.y >= 0 and pos.y < g.height

proc getOrDefault*[T](g: Grid[T], x, y: int, default: T): T =
  if x >= 0 and x < g.width and y >= 0 and y < g.height:
    result = g[x, y]
  else:
    result = default

proc getOrDefault*[T](g: Grid[T], pos: Pos, default: T): T =
  result = g.getOrDefault(pos.x, pos.y, default)

proc bfs*[T](g: Grid[T], start: openArray[Pos], isOpen: (T) -> bool): Table[Pos, int] =
  var tochecktodo = initDeque[(Pos, int)]()
  for pos in start:
    tochecktodo.addLast((pos, 0))

  while tochecktodo.len() > 0:
    let (pos, dis) = tochecktodo.popFirst()
    for n in pos.neighbors(Orthogonal):
      if g.contains(n) and g[n].isOpen() and not result.hasKeyOrPut(n, dis + 1):
        tochecktodo.addLast((n, dis + 1))

proc bfs*[T](g: Grid[T], start: Pos, isOpen: (T) -> bool): Table[Pos, int] =
  result = g.bfs([start], isOpen)

proc bfsWithCost*[T, D](
    g: Grid[T], start: openArray[(Pos, D)], cost: ((Pos, D), (Pos, T)) -> (bool, int, D)
): Table[(Pos, D), int] =
  var tochecktodo = initDeque[(Pos, D, int)]()
  for s in start:
    tochecktodo.addLast((s[0], s[1], 0))
    result.add(s, 0)

  while tochecktodo.len() > 0:
    let (pos, data, dis) = tochecktodo.popFirst()
    for n in pos.neighbors(Orthogonal):
      if not g.contains(n):
        continue

      let (valid, cost, nextData) = cost((pos, data), (n, g[n]))
      if not valid:
        continue

      if not result.hasKeyOrPut((n, nextData), dis + cost):
        tochecktodo.addLast((n, nextData, dis + cost))

proc printGrid*[T](g: Grid[T]) =
  for y in 0 ..< g.height:
    var line = ""
    for x in 0 ..< g.width:
      line &= $g[x, y]
    echo line
