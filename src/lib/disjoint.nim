import std/tables

type DisjointSet*[T] = object
  table: Table[T, int]
  count: int

proc initDisjointSet*[T](): DisjointSet[T] =
  result = DisjointSet[T](table: initTable[T, int](), count: 0)

proc setsCount*[T](s: DisjointSet[T]): int =
  result = s.count

proc makeSet*[T](s: var DisjointSet[T], v: T) =
  if not s.table.hasKey(v):
    inc(s.count)
    s.table[v] = s.count

proc sameSet*[T](s: DisjointSet[T], a, b: T): bool =
  if s.table.hasKey(a) and s.table.hasKey(b):
    result = s.table[a] == s.table[b]

proc union*[T](s: var DisjointSet[T], a, b: T) =
  let aIdx = s.table.getOrDefault(a, -1)
  let bIdx = s.table.getOrDefault(b, -1)

  if aIdx == -1 or bIdx == -1:
    return

  if aIdx != bIdx:
    for c, v in s.table.mpairs:
      if v == bIdx:
        v = aIdx

    dec(s.count)
