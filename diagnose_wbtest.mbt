///|
test "shared scarcity excludes unrelated covered work" {
  let q = sample()
  let y = q.papers[1]
  guard diagnose({ ..q, papers: [y, { ..y, id: "z", }, q.papers[0]], })
    is Ok(Some(b)) else {
    fail("expected shortage")
  }
  assert_true(b.papers == ["y", "z"])
  assert_eq(b.demand, 2L)
  assert_eq(b.supply, 1)
  assert_eq(b.limits["a"], 1)
  assert_eq(b.limits["b"], 0)
}

///|
test "large demand cannot overflow the shortage report" {
  let p : Paper = { id: "x", authors: ["a"], blocked: [], need: 2147483647, }
  guard diagnose({ reviewers: [], papers: [p, { ..p, id: "y", }], })
    is Ok(Some(b)) else {
    fail("expected shortage")
  }
  assert_eq(b.shortfall, 4294967294L)
}
