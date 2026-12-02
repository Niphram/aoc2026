discard """
  action: "run"
"""
import ../../src/day02

assert part1("obbvb") == 16
assert part1("roygbv") == 11
assert part1("vbgyor") == 30
assert part1("vvvvvv") == 35

assert part2("rybryb") == 32
assert part2("vrvbvg") == 33
assert part2("groovyyoyo") == 55
assert part2("roygbvroygbvroygbv") == 103
