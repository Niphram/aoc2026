import std/tables
import std/rationals
import std/math

type
  Variables = Table[string, Rational[int]]

  Equation*[T] = ref object
    value*: T
    variables: Variables

  System*[T] = seq[Equation[T]]

proc `$`*[T](e: Equation[T]): string =
  result = $e.value & " = " & $e.variables

proc `/=`*[T](e: var Equation[T], value: Rational[int]) =
  e.value /= value
  for v in e.variables.mvalues:
    v /= value

proc `-=`[T](a: var Equation[T], b: Equation[T]) =
  a.value -= b.value
  for k in b.variables.keys:
    a.variables.mgetOrPut(k, 0.toRational()) -= b.variables[k]

proc `*`[T](e: Equation[T], scalar: Rational[int]): Equation[T] =
  result = Equation[T]()
  result.value = e.value * scalar
  result.variables = initTable[string, Rational[int]]()
  for k, v in e.variables.pairs:
    result.variables[k] = v * scalar

proc addEquation*[T](
    s: var System[T], value: T, variables: openArray[(string, Rational[int])]
) =
  s.add(Equation[T](value: value, variables: variables.toTable()))

proc gaussianElimination*[T](s: var System[T]): Table[string, Equation[T]] =
  for row in s.mitems:
    for variable, value in row.variables.pairs:
      if value.num != 0:
        # normalize(?)
        row /= value

        for otherRow in s.mitems:
          # skip same row
          if row == otherRow:
            continue

          let f = otherRow.variables.getOrDefault(variable, 0.toRational())
          if f.num != 0:
            otherRow -= row * f

        result[variable] = row
        break

  result
