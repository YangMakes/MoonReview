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

///|
fn peak_load(rows : Array[Assignment]) -> Int32 {
  let counts : Map[String, Int32] = Map([])
  let mut peak = 0
  for row in rows {
    let n = counts.get(row.reviewer).unwrap_or(0) + 1
    counts[row.reviewer] = n
    if n > peak {
      peak = n
    }
  }
  peak
}

///|
test "same peak but lower squared load and no idle reviewer" {
  let q : Request = {
    reviewers: ["a", "b", "c"].map(id => { id, capacity: 2, }),
    papers: ["w", "x", "y", "z"].map(id => {
      id,
      authors: ["outside"],
      blocked: [],
      need: 1,
    }),
  }
  guard balanced(q) is Ok(p) else { fail("expected full coverage") }
  assert_true(audit(q, p.assignments).is_empty())
  assert_eq(peak_load(p.assignments), 2)
  for r in q.reviewers {
    assert_true(p.assignments.any(row => row.reviewer == r.id))
  }
}

///|
test "one reviewer can finish the remaining paper after three locked reviews" {
  let q : Request = {
    reviewers: [{ id: "r", capacity: 4, }, { id: "s", capacity: 4, }],
    papers: ["w", "x", "y", "z"].map(id => {
      id,
      authors: ["s"],
      blocked: [],
      need: 1,
    }),
  }
  let fixed : Array[Assignment] = ["w", "x", "y"].map(paper => {
    reviewer: "r",
    paper,
  })
  guard balanced_complete(q, fixed) is Ok(p) else { fail("valid locks") }
  assert_true(audit(q, p.assignments).is_empty())
  assert_eq(p.assignments.length(), 4)
}
