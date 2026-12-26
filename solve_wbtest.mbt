///|
fn sample() -> Request {
  {
    reviewers: [{ id: "a", capacity: 1, }, { id: "b", capacity: 1, }],
    papers: [
      { id: "x", authors: ["c"], blocked: [], need: 1, },
      { id: "y", authors: ["b"], blocked: [], need: 1, },
    ],
  }
}

///|
test "reverse the greedy first choice" {
  let q = sample()
  guard solve(q) is Ok(p) else { fail("valid roster") }
  assert_true(p.missing.is_empty())
  assert_true(
    p.assignments ==
    [{ reviewer: "b", paper: "x", }, { reviewer: "a", paper: "y", }],
  )
  assert_true(solve(q) == Ok(p))
}

///|
test "one reviewer cannot fill two slots on the same paper" {
  let q = sample()
  guard solve({ ..q, papers: [{ ..q.papers[1], need: 2, }], }) is Ok(p) else {
    fail("expected partial")
  }
  assert_eq(p.missing["y"], 1)
}
