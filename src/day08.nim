import std/strutils
import std/sequtils
import std/math

#[
  Observations about the puzzle:

  1: Every iteration appends one more character than the last.
     The entire sequence grows like the triangular numbers.
  2: The appended characters follow this pattern (where the value is the index in the expanded series, so 0 is the first character of the seed)
     0
     2 1
     4 3 2
     6 5 4 3
     8 7 6 5 4
     [...]
     rows start with 2*n and count down n-1 steps
  
  Using this we can solve this using math, instead of using petabytes of memory.
  To find the actual character when using an index
  1. subtract the length of the seed to get the index into the triangular sequence
  2. calculate the triangular root of the index
  3. use that to find the row (n-th triangular number) and the column (index into our row)
  4. use (r * 2 - c) to find the value
  5. if the value is still not low enough to index the seed, start at 1. again using the value as the new index
]#

type Parameters = object
  seed: string
  passStart: int # 1-indexed
  passLength: int

proc parseInput(input: string): Parameters =
  let lines = toSeq(input.strip().splitLines)
  result.seed = lines[0][6 ..^ 1]
  result.passStart = lines[1][16 ..^ 1].parseInt()
  result.passLength = lines[2][17 ..^ 1].parseInt()

proc calculatePassword(parameters: Parameters): string =
  proc findCharacterIndex(index: int): int =
    result = index

    let seedLength = parameters.seed.len()
    while result >= seedLength:
      # get the index in the expansion triangle
      let triangleIndex = result - seedLength

      # calculate the triangular root
      let triangularRoot = (sqrt(float64(8 * triangleIndex + 1)) - 1) / 2
      # row is just the integer part of the root
      let rowIndex = int64(triangularRoot)
      # start of the row (in the continuous sequence) is just the triangular number
      let rowStart = rowIndex * (rowIndex + 1) div 2
      # column is just the position in the sequence minus the start of the row
      let colIndex = triangleIndex - rowStart

      # get the actual value at the index
      # repeat this until the index is low enough to index the seed
      result = 2 * rowIndex - colIndex

  let startIdx = parameters.passStart - 1
  let endIdx = startIdx + parameters.passLength

  for i in startIdx ..< endIdx:
    let index = findCharacterIndex(i)
    result &= parameters.seed[index]

proc part1*(input: string): string =
  let parameters = input.parseInput()

  result = parameters.calculatePassword()

proc part2*(input: string): string =
  var parameters = input.parseInput()

  parameters.passStart += 100_000_000_000_000

  result = parameters.calculatePassword()

when isMainModule:
  let input = readFile "./inputs/day08.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
