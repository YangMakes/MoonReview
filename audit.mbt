///|
/// Verify an external allocation without consulting the solver.
pub fn audit(q : Request, rows : Array[Assignment]) -> Array[String] {
  if q.validate() is Some(err) {
    return [err]
  }
  let errors = []
  let left : Map[String, Int32] = Map([])
  let demand : Map[String, Int32] = Map([])
  let papers : Map[String, Paper] = Map([])
  let used : Map[(String, String), Bool] = Map([])
  for r in q.reviewers {
    left[r.id] = r.capacity
  }
  for p in q.papers {
    demand[p.id] = p.need
    papers[p.id] = p
  }
  for i, row in rows {
    let r = row.reviewer
    let p = row.paper
    let key = (r, p)
    let label = "row \{i+1}"
    if !left.contains(r) || !papers.contains(p) {
      errors.push("\{label}: unknown ID")
      continue
    }
    if used.contains(key) {
      errors.push("\{label}: duplicate")
      continue
    }
    used[key] = true
    if !papers[p].allows(r) {
      errors.push("\{label}: conflict")
      continue
    }
    left[r] = left[r] - 1
    demand[p] = demand[p] - 1
  }
  for r in q.reviewers {
    if left[r.id] < 0 {
      errors.push("over capacity: \{r.id}")
    }
  }
  for p in q.papers {
    if demand[p.id] != 0 {
      errors.push("demand mismatch: \{p.id}")
    }
  }
  errors
}
