# Package

version       = "0.1.0"
author        = "Niphram"
description   = "Advent of Code 2026"
license       = "MIT"
srcDir        = "src"
binDir        = "bin"
bin           = @["day01", "day02", "day03", "day04", "day05", "day06", "day07", "day08", "day09", "day10", "day11", "day12"]


# Dependencies

requires "nim >= 2.4.2"

# tests
task tests, "Run all tests":
  exec "testament all"
