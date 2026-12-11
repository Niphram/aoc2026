import std/algorithm
import std/sequtils

type
  IntRange = Slice[int]

  RangeSet* = object
    data: seq[IntRange]

proc `$`*(s: RangeSet): string =
  result = $s.data

proc card*(s: RangeSet): int =
  for r in s.data:
    result += (r.b + 1) - r.a

proc incl*(s: var RangeSet, r: IntRange) =
  var mrange = r

  var startIdx = 0
  var endIdx = 0

  for i, d in s.data:
    if mrange.b < d.a - 1:
      break
    elif d.b < mrange.a - 1:
      startIdx = i + 1
    else:
      mrange.a = min(mrange.a, d.a)
      mrange.b = max(mrange.b, d.b)
      endIdx = i + 1

  if startIdx < endIdx:
    s.data[startIdx] = mrange
  else:
    s.data.insert(mrange, startIdx)

  if startIdx + 1 < endIdx:
    s.data.delete((startIdx + 1) ..< endIdx)

proc incl*(a: var RangeSet, b: RangeSet) =
  for r in b.data:
    a.incl(r)

proc incl*(a: var RangeSet, val: int) =
  a.incl(val .. val)

proc initRangeSet*(cap: Natural = 4): RangeSet =
  result = RangeSet(data: newSeqOfCap[IntRange](cap))

proc toRangeSet*(values: openArray[int]): RangeSet =
  result = initRangeSet(values.len())
  for v in values:
    result.incl(v)

proc keepLarger*(s: var RangeSet, val: int) =
  s.data.keepItIf(it.b > val)
  if s.data.len() > 0:
    s.data[0].a = max(val + 1, s.data[0].a)

proc larger*(s: RangeSet, val: int): RangeSet =
  result = s
  result.keepLarger(val)

proc keepSmaller*(s: var RangeSet, val: int) =
  s.data.keepItIf(it.a < val)
  if s.data.len() > 0:
    s.data[^1].b = min(val - 1, s.data[^1].b)

proc smaller*(s: RangeSet, val: int): RangeSet =
  result = s
  result.keepSmaller(val)

proc keepLargerEq*(s: var RangeSet, val: int) =
  s.keepLarger(val - 1)

proc largerEq*(s: RangeSet, val: int): RangeSet =
  result = s.larger(val - 1)

proc keepSmallerEq*(s: var RangeSet, val: int) =
  s.keepSmaller(val + 1)

proc smallerEq*(s: RangeSet, val: int): RangeSet =
  result = s.smaller(val + 1)

proc `+`*(a, b: RangeSet): RangeSet =
  result = a
  result.incl(b)

proc `-=`*(s: var RangeSet, scalar: int) =
  for r in s.data.mitems:
    r.a -= scalar
    r.b -= scalar

proc `-`*(s: RangeSet, scalar: int): RangeSet =
  result = s
  result -= scalar

proc rSub*(s: var RangeSet, scalar: int) =
  s.data.reverse()

  for r in s.data.mitems:
    let t = r.a
    r.a = scalar - r.b
    r.b = scalar - t

proc `-`*(scalar: int, s: RangeSet): RangeSet =
  result = s
  result.rSub(scalar)
