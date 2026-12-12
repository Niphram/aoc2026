import std/strformat

type
  Point*[T] = tuple[x, y: T]
  PointI* = Point[int]

const Orthogonal* = [(x: 1, y: 0), (x: 0, y: 1), (x: -1, y: 0), (x: 0, y: -1)]

iterator neighbors*[T](pos: Point[T], offsets: openArray[Point[T]]): Point[T] =
  for o in offsets:
    yield pos + o

proc `+`*[T](a, b: Point[T]): Point[T] =
  result = (x: a.x + b.x, y: a.y + b.y)

proc `+`*[T](a: Point[T], scalar: T): Point[T] =
  result = (x: a.x + scalar, y: a.y + scalar)

proc `-`*[T](a, b: Point[T]): Point[T] =
  result = (x: a.x - b.x, y: a.y - b.y)

proc `*`*[T](a: Point[T], scalar: T): Point[T] =
  result = (x: a.x * scalar, y: a.y * scalar)

proc `-=`*[T](a: var Point[T], b: Point[T]) =
  a.x -= b.x
  a.y -= b.y

proc `/=`*[T](a: var Point[T], scalar: T) =
  a.x /= scalar
  a.y /= scalar

proc `div`*(a: Point[int], scalar: int): Point[int] =
  result = (x: a.x div 2, y: a.y div 2)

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
