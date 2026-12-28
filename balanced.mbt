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
  let rest = match remaining_request(q, fixed) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  let graph = match network(rest) {
    Ok(g) => g
    Err(e) => return Err(e)
  }
  let n = rest.reviewers.length()
  let locked = Array::makei(n, i => {
    q.reviewers[i].capacity - rest.reviewers[i].capacity
  })
  // First get the exact target. Reverse arcs into the source hold new loads.
  fill_flow(graph)
  let mut target = 0
  let mut highest = 0
  let mut lowest = q.papers.length()
  for i in 0..<n {
    let added = graph[i + 1][0]
    let total = added + locked[i]
    target += added
    if added > 0 && total > highest {
      highest = total
    }
    if graph[0][i + 1] > 0 && total < lowest {
      lowest = total
    }
  }
  // Even ignoring conflicts, no unit transfer could reduce squared load.
  if highest > lowest + 1 {
    reset_flow(graph, n)
    fill_fair(graph, locked, target, highest)
  }
  let plan = extract_plan(rest, graph)
  Ok({ ..plan, assignments: [..fixed, ..plan.assignments], })
}

///|
/// Restore forward capacities without rechecking authors or rebuilding edges.
/// Original arcs always point from a lower to a higher node index.
fn reset_flow(g : Array[Array[Int32]], n : Int32) -> Unit {
  let sink = g.length() - 1
  for i in 1..<=n {
    g[0][i] += g[i][0]
    g[i][0] = 0
  }
  for j in (n + 1)..<sink {
    g[j][sink] += g[sink][j]
    g[sink][j] = 0
    for i in 1..<=n {
      if g[j][i] > 0 {
        g[i][j] = 1
        g[j][i] = 0
      }
    }
  }
}

///|
/// Expose marginal units in order of total load. An augmenting path
/// never decreases a source arc, even when it reroutes existing reviews.
/// Saturating the maximum possible prefix of each tier minimizes the sum
/// of squared loads (marginal costs 1,3,5,...) as well as the peak.
fn fill_fair(
  g : Array[Array[Int32]],
  locked : Array[Int32],
  target : Int32,
  max_level : Int32,
) -> Unit {
  let n = locked.length()
  let caps = Array::makei(n, i => g[0][i + 1])
  // Batch the largest prefix whose total capacity fits the target.
  // If all slots fill, every earlier tier is simultaneously saturated.
  let mut start = 1
  let mut offered = 0
  for level in 1..<=max_level {
    let mut extra = 0
    for i in 0..<n {
      if level > locked[i] && level - locked[i] <= caps[i] {
        extra += 1
      }
    }
    if offered + extra > target {
      break
    }
    offered += extra
    start = level + 1
  }
  if offered > 0 {
    for i in 0..<n {
      let slots = start - 1 - locked[i]
      g[0][i + 1] = if slots < 0 {
        0
      } else if slots < caps[i] {
        slots
      } else {
        caps[i]
      }
    }
    fill_flow(g)
    let mut count = 0
    for i in 0..<n {
      count += g[i + 1][0]
    }
    if count == target {
      return
    }
    if count != offered {
      // Conflicts prevented a full prefix. Restart in marginal cost order.
      reset_flow(g, n)
      start = 1
    }
  }
  if start == 1 || offered == 0 {
    for i in 0..<n {
      g[0][i + 1] = 0
    }
  }
  for level in start..<=max_level {
    let mut changed = false
    for i in 0..<n {
      if level > locked[i] && level - locked[i] <= caps[i] {
        g[0][i + 1] += 1
        changed = true
      }
    }
    if changed {
      fill_flow(g)
      let mut count = 0
      for i in 0..<n {
        count += g[i + 1][0]
      }
      if count == target {
        return
      }
    }
  }
}
