///|
/// Among maximum-cardinality plans minimize the largest individual load.
pub fn balanced(q : Request) -> Result[Plan, String] {
  guard solve(q) is Ok(best) else { return solve(q) }
  let target = best.assignments.length()
  let mut low = 0
  let mut high = q.papers.length()
  let mut answer = best
  while low < high {
    let mid = low + (high - low) / 2
    let reviewers = q.reviewers.map(r => {
      ..r,
      capacity: if r.capacity < mid {
        r.capacity
      } else {
        mid
      },
    })
    match solve({ ..q, reviewers, }) {
      Ok(p) if p.assignments.length() == target => {
        high = mid
        answer = p
      }
      Ok(_) => low = mid + 1
      Err(e) => return Err(e)
    }
  }
  Ok(answer)
}
