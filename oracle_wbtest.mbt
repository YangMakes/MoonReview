///|
/// Enumerate the 16 possible edge subsets independently of the flow graph.
test "all 1296 two-by-two exclusion and quota combinations" {
  for mask in 0..<16 {
    for config in 0..<81 {
      let ids = ["a", "b"]
      let cap = [config % 3, config / 3 % 3]
      let need = [config / 9 % 3, config / 27 % 3]
      let q : Request = {
        reviewers: Array::makei(2, i => { id: ids[i], capacity: cap[i], }),
        papers: Array::makei(2, j => {
          let blocked = []
          for i in 0..<2 {
            if (mask & (1 << (2 * j + i))) != 0 {
              blocked.push(ids[i])
            }
          }
          { id: "p\{j}", authors: ["external"], blocked, need: need[j], }
        }),
      }
      let mut best = 0
      let mut peak = 0
      for pick in 0..<16 {
        if (pick & mask) != 0 {
          continue
        }
        let a = pick % 2
        let b = pick / 2 % 2
        let c = pick / 4 % 2
        let d = pick / 8 % 2
        if a + c > cap[0] ||
          b + d > cap[1] ||
          a + b > need[0] ||
          c + d > need[1] {
          continue
        }
        let n = a + b + c + d
        let load = if a + c > b + d { a + c } else { b + d }
        if n > best || (n == best && load < peak) {
          best = n
          peak = load
        }
      }
      guard balanced(q) is Ok(p) else { fail("unexpected") }
      assert_eq(p.assignments.length(), best)
      for id in ids {
        assert_true(
          p.assignments.filter(row => row.reviewer == id).length() <= peak,
        )
      }
      let gap = need[0] + need[1] - best
      match diagnose(q) {
        Ok(None) => assert_eq(gap, 0)
        Ok(Some(b)) => {
          assert_true(gap > 0)
          assert_eq(b.shortfall, gap.to_int64())
          assert_eq(b.demand - b.supply.to_int64(), b.shortfall)
        }
        Err(_) => fail("unexpected diagnosis failure")
      }
      if best == need[0] + need[1] {
        assert_true(audit(q, p.assignments).is_empty())
      }
    }
  }
}

///|
/// Each feasible subset is both a possible lock set and a candidate final plan.
test "every valid lock set on three papers with two reviewers" {
  let r : Reviewer = { id: "a", capacity: 3, }
  let p : Paper = { id: "x", authors: ["external"], blocked: [], need: 1, }
  let q : Request = {
    reviewers: [r, { id: "b", capacity: 2, }],
    papers: [p, { ..p, id: "y", }, { ..p, id: "z", need: 2, }],
  }
  let valid : Array[(Int32, Array[Assignment], Int32)] = []
  for mask in 0..<64 {
    let rows : Array[Assignment] = []
    let loads = [0, 0]
    let demand = [1, 1, 2]
    for k in 0..<6 {
      if (mask & (1 << k)) != 0 {
        loads[k % 2] += 1
        demand[k / 2] -= 1
        rows.push({
          reviewer: q.reviewers[k % 2].id,
          paper: q.papers[k / 2].id,
        })
      }
    }
    if loads[1] <= 2 && demand.all(x => x >= 0) {
      valid.push(
        (mask, rows, if loads[0] > loads[1] { loads[0] } else { loads[1] }),
      )
    }
  }
  for (locked, rows, _) in valid {
    let mut count = 0
    let mut peak = 0
    for (mask, candidate, cost) in valid {
      if (mask & locked) == locked &&
        (
          candidate.length() > count ||
          (candidate.length() == count && cost < peak)
        ) {
        count = candidate.length()
        peak = cost
      }
    }
    guard balanced_complete(q, rows) is Ok(plan) else { fail("valid lock set") }
    assert_eq(plan.assignments.length(), count)
    assert_eq(peak_load(plan.assignments), peak)
    match diagnose_remaining(q, rows) {
      Ok(None) => assert_eq(count, 4)
      Ok(Some(b)) => assert_eq(b.shortfall, (4 - count).to_int64())
      Err(_) => fail("valid locks rejected")
    }
    for i, row in rows {
      assert_true(plan.assignments[i] == row)
    }
  }
}
