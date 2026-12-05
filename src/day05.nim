import std/strutils
import std/sequtils
import std/intsets

proc pressNumber(display: int, n: int): int =
  result = display * 10 + n

proc pressMult(display: int, n: int): int =
  result = display * n

proc pressDiv(display: int, n: int): int =
  result = int(display / n)

proc pressReplace(display: int, a, b: int): int =
  result = ($display).replace($a, $b).parseInt()

proc pressOct(display: int): int =
  result = ($display.toOct(100)).parseInt()

proc pressBksp(display: int): int =
  result = int(display / 10)

proc press(display: int, btn: string): int =
  let instruction = btn[1 ..^ 2]

  if instruction == "bksp":
    return display.pressBksp()
  elif instruction == "oct":
    return display.pressOct()
  elif instruction[0] == '*':
    return display.pressMult(parseInt(instruction[1 .. 1]))
  elif instruction[0] == '/':
    return display.pressDiv(parseInt(instruction[1 .. 1]))
  elif instruction.len() == 1:
    return display.pressNumber(parseInt(instruction))
  else:
    return
      display.pressReplace(parseInt(instruction[0 .. 0]), parseInt(instruction[3 .. 3]))

proc tryCombinations(
    display: int, buttons: openArray[string], reached: var IntSet, depth: int
) =
  if reached.containsOrIncl(display):
    return

  if depth == 0:
    return

  for btn in buttons:
    let nint = display.press(btn)
    tryCombinations(nint, buttons, reached, depth - 1)

proc tryCombinations2(display: int, buttons: openArray[string], reached: var IntSet) =
  if reached.containsOrIncl(display):
    return

  for btn in buttons:
    let nint = display.press(btn)
    if nint <= 9999:
      tryCombinations2(nint, buttons, reached)

proc part1*(input: string): int =
  var displays = initIntSet()
  let buttons = toSeq(input.splitWhitespace)

  tryCombinations(0, buttons, displays, 3)

  for v in displays.items:
    result += v

proc part2*(input: string): int =
  var displays = initIntSet()
  let buttons = toSeq(input.splitWhitespace)

  tryCombinations2(0, buttons, displays)

  for v in displays.items:
    result += v

when isMainModule:
  let input = readFile "./inputs/day05.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
