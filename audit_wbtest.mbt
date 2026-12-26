///|
test "audit catches conflicts and duplicates without counting invalid rows" {
  let q = sample()
  let x : Assignment = { reviewer: "a", paper: "x", }
  let y : Assignment = { reviewer: "b", paper: "y", }
  assert_true(
    audit(q, [x, x, y, { ..y, reviewer: "z", }]) ==
    [
      "row 2: duplicate", "row 3: conflict", "row 4: unknown ID", "demand mismatch: y",
    ],
  )
  assert_true(audit(q, [x, { ..y, reviewer: "a", }]) == ["over capacity: a"])
  guard solve(q) is Ok(p) else { fail("unexpected") }
  assert_true(audit(q, p.assignments).is_empty())
}
