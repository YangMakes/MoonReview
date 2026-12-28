///|
/// Among maximum-cardinality plans minimize the largest individual load.
pub fn balanced(q : Request) -> Result[Plan, String] {
  balanced_complete(q, [])
}

///|
/// Minimize total peak load including all fixed reviews, preserving coverage.
pub fn balanced_complete(
  q : Request,
  fixed : Array[Assignment],
) -> Result[Plan, String] {
  let best = match complete(q, fixed) {
    Ok(p) => p
    Err(e) => return Err(e)
  }
  let target = best.assignments.length()
  let mut high = peak_load(best.assignments)
  let mut low = peak_load(fixed)
  let mut answer = best
  // Every trial cap is at least the locked peak, so fixed stays valid.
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
    match complete({ ..q, reviewers, }, fixed) {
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
