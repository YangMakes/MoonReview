///|
fn run(args : Array[String]) -> Int32 raise {
  let usage = "moonreview solve|balance REQUEST_JSON or audit|complete|rebalance REQUEST_JSON ROWS_JSON"
  if args.length() < 3 {
    println(usage)
    return 2
  }
  let q : @review.Request = @json.from_json(
    @json.parse(args[2], reject_duplicate_keys=true),
  )
  let plan = match (args[1], args.length()) {
    ("solve", 3) => @review.solve(q)
    ("balance", 3) => @review.balanced(q)
    ("audit", 4) | ("complete", 4) | ("rebalance", 4) => {
      let rows : Array[@review.Assignment] = @json.from_json(
        @json.parse(args[3], reject_duplicate_keys=true),
      )
      if args[1] == "audit" {
        let issues = @review.audit(q, rows)
        println(@json.ToJson::to_json(issues).stringify())
        return if issues.is_empty() { 0 } else { 1 }
      }
      if args[1] == "rebalance" {
        @review.balanced_complete(q, rows)
      } else {
        @review.complete(q, rows)
      }
    }
    _ => {
      println(usage)
      return 2
    }
  }
  match plan {
    Err(e) => {
      println(e)
      2
    }
    Ok(p) => {
      println(@json.ToJson::to_json(p).stringify())
      if p.missing.is_empty() {
        0
      } else {
        1
      }
    }
  }
}

///|
fn main {
  let code = run(@env.args()) catch {
    _ => {
      println("Invalid JSON or missing/invalid fields")
      2
    }
  }
  if code != 0 {
    @env.exit(code)
  }
}
