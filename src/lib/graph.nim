import std/tables
import std/sets

type Graph*[T] = Table[T, seq[T]]

proc delValue[T](s: var seq[T], v: T) =
  let idx = s.find(v)
  if idx >= 0:
    s.del(idx)

# return distances to the starting node
proc bfs*[T](g: Graph[T], start: T): Table[T, int] =
  var seen = initHashSet[T]()
  var frontier = [start].toHashSet()
  var dis = 0
  while frontier.len() > 0:
    var queued = initHashSet[T]()
    for c in frontier.items:
      if seen.containsOrIncl(c):
        continue
      result[c] = dis
      for n in g[c]:
        queued.incl(n)

    frontier = queued
    inc(dis)

proc addConnection*[T](g: var Graph[T], a, b: T) =
  if g.hasKeyOrPut(a, @[b]):
    g[a].add(b)

  if g.hasKeyOrPut(b, @[a]):
    g[b].add(a)

proc delConnection*[T](g: var Graph[T], a, b: T) =
  g.withValue(a, value):
    value[].delValue(b)

  g.withValue(b, value):
    value[].delValue(a)

proc delNode*[T](g: var Graph[T], v: T) =
  var connections: seq[T]
  if g.pop(v, connections):
    for c in connections:
      g.withValue(c, connections2):
        connections2[].delValue(v)
