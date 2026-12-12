import std/options
import std/tables
import std/sugar

import geom
import bfs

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
  proc costFn(pos: Pos): seq[(Pos, int)] =
    for n in pos.neighbors(Orthogonal):
      if g.contains(n) and g[n].isOpen():
        result.add((n, 1))

  result = bfs.bfs(start, costFn)

proc bfs*[T](g: Grid[T], start: Pos, isOpen: (T) -> bool): Table[Pos, int] =
  result = g.bfs([start], isOpen)

proc printGrid*[T](g: Grid[T]) =
  for y in 0 ..< g.height:
    var line = ""
    for x in 0 ..< g.width:
      line &= $g[x, y]
    echo line
