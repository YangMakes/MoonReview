///|
/// Return the balanced plan, diagnostics and independent audit in one JSON value.
#export_name("plan")
pub fn plan(request : String, locks : String) -> String {
  evaluate(request, locks) catch {
    _ => "Invalid JSON"
  }
}

///|
fn evaluate(request : String, locks : String) -> String raise {
  let q : @review.Request = @json.from_json(
    @json.parse(request, reject_duplicate_keys=true),
  )
  let rows : Array[@review.Assignment] = @json.from_json(
    @json.parse(locks, reject_duplicate_keys=true),
  )
  let result = match @review.balanced_complete(q, rows) {
    Ok(p) => p
    Err(e) => return e
  }
  let shortage = if result.missing.is_empty() {
    None
  } else {
    match @review.diagnose_remaining(q, rows) {
      Ok(b) => b
      Err(e) => return e
    }
  }
  let issues = @review.audit(q, result.assignments)
  let data : Json = {
    "plan": @json.ToJson::to_json(result),
    "issues": @json.ToJson::to_json(issues),
    "reason": match shortage {
      None => Json::null()
      Some(b) => @json.ToJson::to_json(b)
    },
  }
  data.stringify()
}
