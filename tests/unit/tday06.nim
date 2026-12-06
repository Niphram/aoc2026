discard """
  action: "run"
"""
import std/tables

import ../../src/day06

assert part1(
  """7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"""
) == 6

assert part2(
  """7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
""",
  {1: (x: 11, y: 20), 2: (x: 10, y: 22), 3: (x: 12, y: 20)}.toTable(),
  7,
) == "12,22"
