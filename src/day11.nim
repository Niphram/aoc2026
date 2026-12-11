import std/strutils
import std/sequtils
import std/math
import std/algorithm

import lib/rangeset

type
  ConditionKind = enum
    ckGt
    ckSm
    ckNone

  InstructionKind = enum
    ikAdd
    ikSub

  Condition = object
    case kind: ConditionKind
    of ckGt, ckSm:
      val: int
    of ckNone:
      discard

  Instruction = object
    case kind: InstructionKind
    of ikAdd, ikSub:
      val: int
    condition: Condition

proc `$`(cond: Condition): string =
  case cond.kind
  of ckNone:
    result = "-"
  of ckGt:
    result = "when > " & $cond.val
  of ckSm:
    result = "when < " & $cond.val

proc `$`(ins: Instruction): string =
  case ins.kind
  of ikAdd:
    result = "acc = acc + " & $ins.val & " (" & $ins.condition & ")"
  of ikSub:
    result = "acc = " & $ins.val & " - acc (" & $ins.condition & ")"

proc eval(cond: Condition, val: int): bool =
  case cond.kind
  of ckGt:
    val > cond.val
  of ckSm:
    val < cond.val
  of ckNone:
    true

proc eval(instr: Instruction, val: int): int =
  if instr.condition.eval(val):
    case instr.kind
    of ikAdd:
      val + instr.val
    of ikSub:
      instr.val - val
  else:
    val

proc parseInstruction(i: string): Instruction =
  let parts = i.splitWhitespace()

  var condition = Condition(kind: ckNone)
  if parts.len() > 5:
    let val = parts[8].parseInt()
    if parts[7] == "<":
      condition = Condition(kind: ckSm, val: val)
    else:
      condition = Condition(kind: ckGt, val: val)

  if parts[3] == "+":
    result = Instruction(kind: ikAdd, val: parts[4].parseInt(), condition: condition)
  else:
    result = Instruction(kind: ikSub, val: parts[2].parseInt(), condition: condition)

proc part1*(input: string): int =
  result = 2026

  let instructions = input.strip().splitLines().map(parseInstruction)

  for instr in instructions:
    result = instr.eval(result)

proc part2*(input: string): int =
  let instructions = input.strip().splitLines().map(parseInstruction).reversed()

  var values = [2026].toRangeSet()

  for c, i in instructions:
    var beforeValues =
      case i.kind
      of ikAdd:
        values - i.val
      of ikSub:
        i.val - values

    case i.condition.kind
    of ckNone:
      values = beforeValues
    of ckGt:
      let smaller = values.smallerEq(i.condition.val)
      let larger = beforeValues.larger(i.condition.val)
      values = smaller + larger
    of ckSm:
      let larger = values.largerEq(i.condition.val)
      let smaller = beforeValues.smaller(i.condition.val)
      values = larger + smaller

  result = values.card()

when isMainModule:
  let input = readFile "./inputs/day11.txt"

  echo "Results"
  echo "Part 1 = ", part1(input)
  echo "Part 2 = ", part2(input)
