///|
fn run(args : Array[String]) -> Int32 raise {
  let usage = "moonreview solve|balance REQUEST_JSON or diagnose REQUEST_JSON [ROWS_JSON] or audit|complete|rebalance REQUEST_JSON ROWS_JSON"
  if args.length() == 2 && (args[1] == "--help" || args[1] == "-h") {
    println(usage)
    println(
      "audit also accepts a full solver result. complete and rebalance lock every supplied row.",
    )
    println("Exit 0: complete, 1: shortage or audit issues, 2: invalid input.")
    return 0
  }
  if args.length() < 3 {
    println(usage)
    return 2
  }
  let q : @review.Request = @json.from_json(
    @json.parse(args[2], reject_duplicate_keys=true),
  )
  if args[1] == "diagnose" && args.length() <= 4 {
    let result = if args.length() == 4 {
      let fixed : Array[@review.Assignment] = @json.from_json(
        @json.parse(args[3], reject_duplicate_keys=true),
      )
      @review.diagnose_remaining(q, fixed)
    } else {
      @review.diagnose(q)
    }
    match result {
      Err(e) => {
        println(e)
        return 2
      }
      Ok(None) => {
        println("null")
        return 0
      }
      Ok(Some(b)) => {
        println(@json.ToJson::to_json(b).stringify())
        return 1
      }
    }
  }
  let plan = match (args[1], args.length()) {
    ("solve", 3) => @review.solve(q)
    ("balance", 3) => @review.balanced(q)
    ("audit", 4) | ("complete", 4) | ("rebalance", 4) => {
      let raw = @json.parse(args[3], reject_duplicate_keys=true)
      // Only audit accepts a full plan. Never lock a tentative plan by accident.
      let payload = match raw {
        Object(fields) if args[1] == "audit" && fields.contains("assignments") =>
          fields["assignments"]
        _ => raw
      }
      let rows : Array[@review.Assignment] = @json.from_json(payload)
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
