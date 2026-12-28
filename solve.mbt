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
/// Augment by a shortest residual path. Reverse arcs let us revise earlier choices.
fn augment(res : Array[Array[Int32]]) -> Bool {
  let end = res.length() - 1
  let prev = Array::make(end + 1, -1)
  prev[0] = 0
  let queue = [0]
  for i = 0; i < queue.length(); i = i + 1 {
    let u = queue[i]
    for v, capacity in res[u] {
      if capacity > 0 && prev[v] < 0 {
        prev[v] = u
        if v == end {
          let mut node = end
          while node != 0 {
            let parent = prev[node]
            res[parent][node] -= 1
            res[node][parent] += 1
            node = parent
          }
          return true
        }
        queue.push(v)
      }
    }
  }
  false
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
  let base = 1 + q.reviewers.length()
  let end = base + q.papers.length()
  if end > 513 {
    return Err("at most 512 reviewers and papers combined")
  }
  let graph = Array::makei(end + 1, _ => Array::make(end + 1, 0))
  for i, r in q.reviewers {
    graph[0][i + 1] = r.capacity
    for j, p in q.papers {
      if p.allows(r.id) {
        graph[i + 1][base + j] = 1
      }
    }
  }
  for j, p in q.papers {
    graph[base + j][end] = p.need
  }
  while augment(graph) {
    ()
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
