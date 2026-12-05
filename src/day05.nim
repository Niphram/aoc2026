import std/intsets
import std/math
import std/sequtils
import std/strutils

type
  ButtonKind = enum
    bkNumber
    bkMul
    bkDiv
    bkReplace
    bkOct
    bkBksp

  Button = object
    case kind: ButtonKind
    of bkNumber, bkMul, bkDiv: number: int8
    of bkReplace: a, b: int8
    of bkOct, bkBksp: nil

# Convert a character in the range '0' to '9' to its corresponding digit
proc toDigit(c: char): int8 =
  result = int8(c) - int8('0')

# Format a decimal number as octal and return it as an int
proc decToOct(input: int): int =
  var decimal = input
  var multiplier = 1
  while decimal != 0:
    let rem = decimal mod 8
    decimal = decimal div 8
    result += rem * multiplier
    multiplier *= 10

proc parseInput(input: string): seq[Button] =
  for instruction in input.splitWhitespace:
    let label = instruction[1 ..^ 2]

    if label == "bksp":
      result.add(Button(kind: bkBksp))
    elif label == "oct":
      result.add(Button(kind: bkOct))
    elif label[0] == '*':
      result.add(Button(kind: bkMul, number: label[1].toDigit()))
    elif label[0] == '/':
      result.add(Button(kind: bkDiv, number: label[1].toDigit()))
    elif label.len() == 1:
      result.add(Button(kind: bkNumber, number: label[0].toDigit()))
    else:
      result.add(Button(kind: bkReplace, a: label[0].toDigit(), b: label[3].toDigit()))

proc apply(btn: Button, display: int): int =
  case btn.kind
  of bkNumber:
    result = display * 10 + btn.number
  of bkMul:
    result = display * btn.number
  of bkDiv:
    result = display div btn.number
  of bkReplace:
    result = ($display).replace($btn.a, $btn.b).parseInt()
  of bkOct:
    result = display.decToOct()
  of bkBksp:
    result = display div 10

# Sum values of an IntSet
proc sum(values: IntSet): int =
  for v in values:
    result += v

# Recursive implementation
proc part1*(input: string): int =
  let buttons = input.parseInput()

  # Keep track of seen display values
  var seenDisplays = initIntSet()

  proc tryButtons(display: int, depth = 3) =
    # add the value to the seen values
    seenDisplays.incl(display)
    # abort if we have reached the recursion depth
    if depth == 0:
      return
    # press every button
    for btn in buttons:
      tryButtons(btn.apply(display), depth - 1)

  tryButtons(0)
  result = seenDisplays.sum()

# Iterative implementation
proc part2*(input: string): int =
  let buttons = input.parseInput()

  # Keep track of seen display values
  var seenDisplays = initIntSet()

  # Keep a list of values yet to be checked
  var displaysToCheck = @[0]

  while displaysToCheck.len() > 0:
    let display = displaysToCheck.pop()
    # if the display would display >9999, it is invalid
    if display > 9999:
      continue
    # if we have already seen this display, no need to check further
    if seenDisplays.containsOrIncl(display):
      continue

    # try every button and add the results to the to-be-checked list
    for btn in buttons:
      displaysToCheck.add(btn.apply(display))

  result = seenDisplays.sum()

when isMainModule:
  let input = readFile "./inputs/day05.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
