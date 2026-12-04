import std/math
import std/strutils

import lib/grid

func isTree(c: char): bool =
  c == '#'

proc parseInput(input: string): Grid[bool] =
  input.strip().toGrid('\n', isTree)

proc part1*(input: string): int =
  let grid = input.parseInput()

  let width = grid.width
  let height = grid.height

  for x in 0 ..< (width - 1):
    for y in 0 ..< (height - 1):
      if not grid[x, y]:
        continue

      for size in 1 ..< (min(width - x, height - y)):
        if grid[x, y] and grid[x + size, y] and grid[x, y + size] and
            grid[x + size, y + size]:
          result += 1

proc part2*(input: string): int =
  let grid = input.parseInput()

  let width = grid.width
  let height = grid.height

  for x in 0 ..< (width):
    for y in 0 ..< (height):
      if not grid[x, y]:
        continue

      for xStep in 1 .. width:
        for yStep in 0 .. height:
          if x + xStep >= grid.width or y + yStep + xStep >= grid.height or x - yStep < 0:
            continue

          if grid[x, y] and grid[x + xStep, y + yStep] and
              grid[x + xStep - yStep, y + yStep + xStep] and grid[x - yStep, y + xStep]:
            result += 1

when isMainModule:
  let input = readFile "./inputs/day03.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
