///|
test "completed reviews stay fixed even when that limits coverage" {
  let q = sample()
  let row : Assignment = { reviewer: "a", paper: "x", }
  guard complete(q, [row]) is Ok(plan) else { fail("unexpected") }
  assert_true(plan.assignments == [row])
  assert_eq(plan.missing["y"], 1)
  assert_true(complete(q, [row, row]) is Err(_))
  assert_true(complete(q, [{ reviewer: "b", paper: "y", }]) is Err(_))
  assert_true(complete(q, []) == solve(q))
}
