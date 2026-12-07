import std/strformat

type
  Point*[T] = tuple[x, y: T]
  PointI* = Point[int]

proc `+`*[T](a, b: Point[T]): Point[T] =
  result = (x: a.x + b.x, y: a.y + b.y)

proc `-`*[T](a, b: Point[T]): Point[T] =
  result = (x: a.x - b.x, y: a.y - b.y)

proc abs*[T](a: Point[T]): Point[T] =
  result = (x: abs(a.x), y: abs(a.y))

proc swap*[T](a: var Point[T]) =
  let t = a.x
  a.x = a.y
  a.y = t

proc flipX*[T](a: var Point[T]) =
  a.x = -a.x

proc flipY*[T](a: var Point[T]) =
  a.y = -a.y

proc `$`*(p: PointI): string =
  fmt"{p.x},{p.y}"
