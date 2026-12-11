import std/sequtils
import std/sugar
import std/algorithm

type
  IntRange = tuple[min, max: int]
  RangeSet* = distinct seq[IntRange]

proc `<`(a, b: IntRange): bool =
  a.min < b.min

proc `$`*(s: RangeSet): string {.borrow.}
proc add(a: var RangeSet, val: IntRange) {.borrow.}
proc len(s: RangeSet): int {.borrow.}
iterator items(s: RangeSet): lent IntRange {.borrow.}
iterator mitems(s: var RangeSet): var IntRange {.borrow.}

proc incl*(s: var RangeSet, v: int) =
  for r in seq[IntRange](s):
    if r.min <= v and v <= r.max:
      return

  let leftAdj = seq[IntRange](s).findIt(it.max + 1 == v)
  let rightAdj = seq[IntRange](s).findIt(it.min - 1 == v)

  if leftAdj != -1 and rightAdj != -1:
    seq[IntRange](s)[leftAdj].max = seq[IntRange](s)[rightAdj].max
    seq[IntRange](s).del(rightAdj)
  elif leftAdj != -1:
    seq[IntRange](s)[leftAdj].max = v
  elif rightAdj != -1:
    seq[IntRange](s)[rightAdj].min = v
  else:
    seq[IntRange](s).add((min: v, max: v))

proc initRangeSet*(): RangeSet =
  result = (newSeq[IntRange]()).RangeSet

proc toRangeSet*(values: openArray[int]): RangeSet =
  result = (newSeq[IntRange]()).RangeSet
  for v in values:
    result.incl(v)

proc gtOrEq*(s: RangeSet, val: int): RangeSet =
  result = initRangeSet()

  for r in s:
    if r.max < val:
      continue
    elif r.min >= val:
      result.add((min: r.min, max: r.max))
    else:
      result.add((min: val, max: r.max))

proc smaller*(s: RangeSet, val: int): RangeSet =
  result = initRangeSet()

  for r in s:
    if r.min >= val:
      continue
    elif r.max < val:
      result.add((min: r.min, max: r.max))
    else:
      result.add((min: r.min, max: val - 1))

proc `+`*(s: RangeSet, scalar: int): RangeSet =
  result = initRangeSet()
  for v in s:
    result.add((min: v.min + scalar, max: v.max + scalar))

proc `-`*(scalar: int, s: RangeSet): RangeSet =
  result = initRangeSet()
  for v in s:
    result.add((min: scalar - v.max, max: scalar - v.min))

proc `+`*(a, b: RangeSet): RangeSet =
  var ranges = seq[IntRange](a).concat(seq[IntRange](b))
  ranges.sort((a, b) => (if (a.min - b.min) == 0: b.max - a.max
    else: a.min - b.min))

  result = initRangeSet()
  var i = 0
  while i < ranges.len():
    var r = ranges[i]
    for other in ranges[(i + 1) ..^ 1]:
      if r.max >= other.min - 1:
        r.max = max(r.max, other.max)
        i += 1
      else:
        break

    inc(i)
    result.add(r)

proc card*(s: RangeSet): int =
  for r in s:
    result += (r.max + 1) - r.min
