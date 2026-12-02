discard """
  action: "run"
"""
import ../../src/day01

const input = """57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"""

assert part1(input) == 186276

assert part2(input) == 193050
