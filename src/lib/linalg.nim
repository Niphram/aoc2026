import std/tables

type
  Variables = Table[string, float64]

  Equation*[T] = ref object
    value*: T
    variables: Variables

  System*[T] = seq[Equation[T]]

proc `/=`*[T](e: var Equation[T], value: float64) =
  e.value /= value
  for v in e.variables.mvalues:
    v /= value

proc `-=`[T](a: var Equation[T], b: Equation[T]) =
  a.value -= b.value
  for k in b.variables.keys:
    a.variables.mgetOrPut(k) -= b.variables[k]

proc `*`[T](e: Equation[T], scalar: float64): Equation[T] =
  result = Equation[T](value: e.value * scalar, variables: initTable[string, float64]())
  for k, v in e.variables.pairs:
    result.variables[k] = v * scalar

proc addEquation*[T](
    s: var System[T], value: T, variables: openArray[(string, float64)]
) =
  s.add(Equation[T](value: value, variables: variables.toTable()))

proc gaussianElimination*[T](s: var System[T]): Table[string, Equation[T]] =
  for row in s.mitems:
    for variable, value in row.variables.pairs:
      if value.abs() > 1e-9:
        # normalize(?)
        row /= value

        for otherRow in s.mitems:
          # skip same row
          if row == otherRow:
            continue

          let f = otherRow.variables.getOrDefault(variable, 0.0)
          if f.abs() > 1e-9:
            otherRow -= row * f

        result[variable] = row
        break

  result
