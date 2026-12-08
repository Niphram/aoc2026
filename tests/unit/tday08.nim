discard """
  action: "run"
"""
import ../../src/day08

assert part1(
  """Seed: abcde
Password start: 60
Password length: 8"""
) == "dceacbed"

assert part2(
  """Seed: abcde
Password start: 60
Password length: 8"""
) == "edebcaac"
