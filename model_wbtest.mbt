///|
test "invalid roster and misspelled exclusions" {
  let a : Reviewer = { id: "a", capacity: 1, }
  let p : Paper = { id: "x", authors: ["a", "b"], blocked: ["c"], need: 1, }
  assert_false(p.allows("b"))
  assert_false(p.allows("c"))
  assert_true(p.allows("d"))
  let q : Request = { reviewers: [a], papers: [p], }
  assert_true(q.validate() is Some(_))
  assert_true(Request::validate({ reviewers: [a, a], papers: [], }) is Some(_))
  assert_true(
    Request::validate({ reviewers: [{ ..a, capacity: -1, }], papers: [], })
    is Some(_),
  )
}

///|
test "whitespace must never turn self review into an eligible edge" {
  let q = sample()
  let x = q.papers[0]
  assert_true(solve({ ..q, papers: [{ ..x, authors: ["a "], }], }) is Err(_))
  assert_true(
    solve({ ..q, reviewers: [{ id: " a", capacity: 1, }], }) is Err(_),
  )
  assert_true(solve({ ..q, papers: [{ ..x, id: " x", }], }) is Err(_))
}
