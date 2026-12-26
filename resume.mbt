///|
/// Complete a partially reviewed batch without disturbing completed reviews.
pub fn complete(q : Request, fixed : Array[Assignment]) -> Result[Plan, String] {
  if q.validate() is Some(err) {
    return Err(err)
  }
  let remaining : Map[String, Int32] = Map([])
  let done : Map[String, Array[String]] = Map([])
  let index : Map[String, Paper] = Map([])
  for r in q.reviewers {
    remaining[r.id] = r.capacity
  }
  for p in q.papers {
    done[p.id] = []
    index[p.id] = p
  }
  for i, row in fixed {
    let r = row.reviewer
    let p = row.paper
    if !remaining.contains(r) ||
      !index.contains(p) ||
      !index[p].allows(r) ||
      done[p].contains(r) ||
      done[p].length() >= index[p].need ||
      remaining[r] == 0 {
      return Err("invalid fixed assignment at row \{i+1}")
    }
    remaining[r] = remaining[r] - 1
    done[p].push(r)
  }
  let reviewers = q.reviewers.map(r => { ..r, capacity: remaining[r.id], })
  let papers = q.papers.map(p => {
    ..p,
    need: p.need - done[p.id].length(),
    blocked: [..p.blocked, ..done[p.id]],
  })
  match solve({ reviewers, papers, }) {
    Err(e) => Err(e)
    Ok(plan) => Ok({ ..plan, assignments: [..fixed, ..plan.assignments], })
  }
}
