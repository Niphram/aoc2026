import std/strutils

# wether the character is legible
proc isLegible(c: char): bool =
  result = c != '?'

# returns closure iterator that iterates over the string with a specific step size
proc everyN(input: string, step = 1): iterator (): char =
  result =
    iterator (): char {.closure.} =
      for i in countup(0, input.len() - 1, step):
        yield input[i]

# returns closure iterator that yields all values that match the predicate
proc filter[T](iter: iterator (): T, pred: proc(any: T): bool): iterator (): T =
  result =
    iterator (): T {.closure.} =
      for v in iter():
        if pred(v):
          yield v

# takes in an iterator and returns true, if all elements of the iterator match
proc allEqual[T](iter: iterator (): T): bool =
  let f = iter()
  var x = f
  while not finished(iter):
    if f != x:
      return false
    x = iter()
  return true

# tries to find the shortest repeating barcode pattern
proc findShortestPattern(input: string): int =
  # try every length of pattern
  for patternLength in 1 .. input.len():
    block innerLoop:
      # For every offset in the pattern
      for offset in 0 ..< patternLength:
        # start check at offset into the string
        if not input[offset .. high(input)]
        # only keep every n'th character
          .everyN(patternLength)
        # ignore all illegible characters
          .filter(isLegible)
        # check if remaining characters are equal
          .allEqual():
          # if not equal, this pattern-length is impossible
          break innerLoop

      # return the pattern length
      return patternLength

proc part1*(input: string): int =
  for line in input.strip().splitLines():
    result += line.findShortestPattern()

proc part2*(input: string): int =
  result = input.replace("\n").findShortestPattern()

when isMainModule:
  let input = readFile "./inputs/day04.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
