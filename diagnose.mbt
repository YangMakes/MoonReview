///|
/// A set of papers whose combined demand exceeds its eligible supply.
/// Each reviewer can contribute at most one review per eligible paper.
#derive(ToJson)
pub(all) struct Bottleneck {
  papers : Array[String]
  demand : Int64
  supply : Int32
  shortfall : Int64
  limits : Map[String, Int32]
}

///|
/// Return a witness for the unavoidable total shortage, or None for full coverage.
pub fn diagnose(q : Request) -> Result[Bottleneck?, String] {
  let graph = match maximum_flow(q) {
    Err(e) => return Err(e)
    Ok(g) => g
  }
  // Traverse residual arcs backwards from the sink. The complement is
  // a minimum cut's source side. Ignore unrelated, fully covered components.
  let sink = graph.length() - 1
  let seen = Array::make(graph.length(), false)
  seen[sink] = true
  let queue = [sink]
  for i = 0; i < queue.length(); i = i + 1 {
    let v = queue[i]
    for u, row in graph {
      if !seen[u] && row[v] > 0 {
        seen[u] = true
        queue.push(u)
      }
    }
  }
  let group : Array[Paper] = []
  let mut demand = 0L
  for j, p in q.papers {
    if seen[1 + q.reviewers.length() + j] {
      group.push(p)
      demand += p.need.to_int64()
    }
  }
  if group.is_empty() {
    return Ok(None)
  }
  let limits : Map[String, Int32] = Map([])
  let mut supply = 0
  for r in q.reviewers {
    let mut limit = 0
    for p in group {
      if limit >= r.capacity {
        break
      }
      if p.allows(r.id) {
        limit += 1
      }
    }
    limits[r.id] = limit
    supply += limit
  }
  Ok(
    Some({
      papers: group.map(p => p.id),
      demand,
      supply,
      shortfall: demand - supply.to_int64(),
      limits,
    }),
  )
}

///|
/// Diagnose only outstanding demand after accounting for completed reviews.
pub fn diagnose_remaining(
  q : Request,
  fixed : Array[Assignment],
) -> Result[Bottleneck?, String] {
  match remaining_request(q, fixed) {
    Err(e) => Err(e)
    Ok(rest) => diagnose(rest)
  }
}
