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

///|
test "balance counts locked work, preserves order, and leaves input alone" {
  let r : Reviewer = { id: "a", capacity: 3, }
  let p : Paper = { id: "x", authors: ["external"], blocked: [], need: 1, }
  let q : Request = {
    reviewers: [r, { ..r, id: "b", }],
    papers: [p, { ..p, id: "y", }, { ..p, id: "z", }],
  }
  let rows : Array[Assignment] = [
    { reviewer: "a", paper: "y", },
    { reviewer: "a", paper: "x", },
  ]
  guard balanced_complete(q, rows) is Ok(plan) else { fail("expected plan") }
  assert_true(plan.assignments == [..rows, { reviewer: "b", paper: "z", }])
  assert_true(audit(q, plan.assignments).is_empty())
  assert_eq(rows.length(), 2)
  assert_eq(q.reviewers[0].capacity, 3)
  assert_true(balanced_complete(q, [rows[0], rows[0]]) is Err(_))
  assert_true(balanced_complete(q, []) == balanced(q))
}
