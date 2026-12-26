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
      if best == need[0] + need[1] {
        assert_true(audit(q, p.assignments).is_empty())
      }
    }
  }
}
