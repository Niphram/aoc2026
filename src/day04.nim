import std/strutils

proc findShortestRepeatPlaceholders(input: string): int =
  # try all possible lengths
  for i in 1 ..< input.len():
    block innerLoop:
      # create scratch-copy of input to modify
      var barcode = input

      # for every instruction in the input
      for j, c in barcode.mpairs:
        # if it is illegible, replace it with the corresponding instruction of the repeating pattern
        if c == '?':
          c = barcode[j mod i]
        # else if the repeating pattern is illegible at that position, replace it with the concrete instruction
        elif barcode[j mod i] == '?':
          barcode[j mod i] = c
        # if this pattern does not match the instruction, we need to try a longer pattern
        elif c != barcode[j mod i]:
          break innerLoop

      # if the whole barcode matches the pattern, we return the length of the pattern
      return i

  # if no repeating pattern can be found, it has to be the entire barcode length
  return input.len()

proc part1*(input: string): int =
  for line in input.strip().splitLines():
    result += line.findShortestRepeatPlaceholders()

proc part2*(input: string): int =
  result = input.replace("\n").findShortestRepeatPlaceholders()

when isMainModule:
  let input = readFile "./inputs/day04.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
