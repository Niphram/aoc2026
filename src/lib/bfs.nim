import std/sugar
import std/tables
import std/heapqueue

type QueueItem*[T] = object
  score: int
  item: T

proc `<`*[T](a, b: QueueItem[T]): bool =
  a.score < b.score

proc bfs*[T](start: openArray[T], reachable: (T) -> seq[(T, int)]): Table[T, int] =
  var queue = initHeapQueue[QueueItem[T]]()

  for s in start:
    queue.push(QueueItem[T](score: 0, item: s))

  while queue.len() > 0:
    let node = queue.pop()
    if result.hasKeyOrPut(node.item, node.score):
      continue

    for next in reachable(node.item):
      queue.push(QueueItem[T](score: node.score + next[1], item: next[0]))
