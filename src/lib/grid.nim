import std/options

type Grid*[T] = object
  data: seq[T]
  width: int
  height: int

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
    data: openArray[T], sep: T, map: proc(v: T): R {.closure.}
): Grid[R] {.effectsOf: map.} =
  result = Grid[R]()

  result.width = data.find(sep)
  if result.width == -1:
    result.width = data.len()

  result.height = (data.len() div (result.width + 1)) + 1

  for y in 0 ..< result.height:
    for x in 0 ..< result.width:
      result.data.add(map data[x + y * (result.width + 1)])

proc `[]`*[T](g: Grid[T], x, y: int): T =
  g.data[x + y * g.width]
