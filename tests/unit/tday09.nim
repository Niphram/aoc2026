discard """
  action: "run"
"""
import ../../src/day09

const EXAMPLE1 = """...#..
......
F...F.
L..7..
......
...#..
"""

const EXAMPLE2 = """..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
"""

assert part1(EXAMPLE1) == 290521
assert part1(EXAMPLE2) == 1853455

assert part2(EXAMPLE1) == 662985
assert part2(EXAMPLE2) == 2663193
