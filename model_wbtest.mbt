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
