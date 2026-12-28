///|
#derive(ToJson, FromJson, Eq)
pub(all) struct Assignment {
  reviewer : String
  paper : String
}

///|
#derive(ToJson, Eq)
pub(all) struct Plan {
  assignments : Array[Assignment]
  missing : Map[String, Int32]
}

///|
/// Dinic level graph. Every source-sink path has a unit reviewer-paper
/// edge, so each successful traversal sends exactly one review.
fn fill_flow(res : Array[Array[Int32]]) -> Unit {
  let n = res.length()
  let sink = n - 1
  while true {
    let level = Array::make(n, -1)
    level[0] = 0
    let queue = [0]
    for i = 0; i < queue.length(); i = i + 1 {
      let u = queue[i]
      if u == sink {
        break
      }
      for v, cap in res[u] {
        if cap > 0 && level[v] < 0 {
          level[v] = level[u] + 1
          queue.push(v)
        }
      }
    }
    if level[sink] < 0 {
      return
    }
    // Reverse edges point to lower levels. Once exhausted an arc can
    // be skipped for the remainder of this phase.
    let next = Array::make(n, 0)
    fn send(u : Int32) -> Bool {
      if u == sink {
        return true
      }
      while next[u] < n {
        let v = next[u]
        if res[u][v] > 0 && level[v] == level[u] + 1 && send(v) {
          res[u][v] -= 1
          res[v][u] += 1
          return true
        }
        next[u] += 1
      }
      false
    }
    while send(0) {
      ()
    }
  }
}

///|
pub fn solve(q : Request) -> Result[Plan, String] {
  match maximum_flow(q) {
    Err(e) => Err(e)
    Ok(graph) => Ok(extract_plan(q, graph))
  }
}

///|
fn maximum_flow(q : Request) -> Result[Array[Array[Int32]], String] {
  if q.validate() is Some(err) {
    return Err(err)
  }
  let graph = match network(q) {
    Ok(g) => g
    Err(e) => return Err(e)
  }
  fill_flow(graph)
  Ok(graph)
}

///|
/// Caller validates the request before building a graph.
fn network(q : Request) -> Result[Array[Array[Int32]], String] {
  let base = 1 + q.reviewers.length()
  let end = base + q.papers.length()
  if end > 513 {
    return Err("at most 512 reviewers and papers combined")
  }
  let graph = Array::makei(end + 1, _ => Array::make(end + 1, 0))
  let ids : Map[String, Int32] = Map([])
  for i, r in q.reviewers {
    ids[r.id] = i + 1
    graph[0][i + 1] = r.capacity
    for j in 0..<q.papers.length() {
      graph[i + 1][base + j] = 1
    }
  }
  for j, p in q.papers {
    for author in p.authors {
      if ids.get(author) is Some(i) {
        graph[i][base + j] = 0
      }
    }
    for blocked in p.blocked {
      graph[ids[blocked]][base + j] = 0
    }
    graph[base + j][end] = p.need
  }
  Ok(graph)
}

///|
fn extract_plan(q : Request, graph : Array[Array[Int32]]) -> Plan {
  let base = 1 + q.reviewers.length()
  let end = base + q.papers.length()
  let assignments : Array[Assignment] = []
  let missing : Map[String, Int32] = Map([])
  for j, p in q.papers {
    for i, r in q.reviewers {
      if graph[base + j][i + 1] > 0 {
        assignments.push({ reviewer: r.id, paper: p.id, })
      }
    }
    if graph[base + j][end] > 0 {
      missing[p.id] = graph[base + j][end]
    }
  }
  { assignments, missing, }
}
