///|
test "minimize peak load even with unmet demand" {
  let a : Reviewer = { id: "a", capacity: 3, }
  let p : Paper = { id: "x", authors: ["z"], blocked: [], need: 1, }
  let q : Request = {
    reviewers: [a, { ..a, id: "b", }],
    papers: [p, { ..p, id: "y", }],
  }
  guard balanced(q) is Ok(plan) else { fail("unexpected") }
  assert_true(audit(q, plan.assignments).is_empty())
  assert_true(plan.assignments[0].reviewer != plan.assignments[1].reviewer)
  guard balanced({
      ..q,
      papers: [..q.papers, { ..p, id: "unavailable", blocked: ["a", "b"], }],
    })
    is Ok(partial) else {
    fail("unexpected")
  }
  assert_eq(partial.missing["unavailable"], 1)
  assert_eq(partial.assignments.length(), 2)
  assert_true(
    partial.assignments[0].reviewer != partial.assignments[1].reviewer,
  )
}
