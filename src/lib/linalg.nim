import std/tables

type
  Variables = Table[string, float64]

  Equation* = ref object
    value*: float64
    variables: Variables

  System* = seq[Equation]

proc `/=`*(e: var Equation, value: float64) =
  e.value /= value
  for v in e.variables.mvalues:
    v /= value

proc `-=`(a: var Equation, b: Equation) =
  a.value -= b.value
  for k in b.variables.keys:
    a.variables.mgetOrPut(k) -= b.variables[k]

proc `*`(e: Equation, scalar: float64): Equation =
  result = Equation(value: e.value * scalar, variables: initTable[string, float64]())
  for k, v in e.variables.pairs:
    result.variables[k] = v * scalar

proc addEquation*(
    s: var System, value: float64, variables: openArray[(string, float64)]
) =
  s.add(Equation(value: value, variables: variables.toTable()))

proc gaussianElimination*(s: var System): Table[string, Equation] =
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
