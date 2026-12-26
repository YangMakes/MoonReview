///|
#derive(FromJson, ToJson)
pub(all) struct Reviewer {
  id : String
  capacity : Int32
}

///|
#derive(FromJson, ToJson)
pub(all) struct Paper {
  id : String
  authors : Array[String]
  blocked : Array[String]
  need : Int32
}

///|
#derive(FromJson, ToJson)
pub(all) struct Request {
  reviewers : Array[Reviewer]
  papers : Array[Paper]
}

///|
pub fn Paper::allows(self : Paper, id : String) -> Bool {
  !self.authors.contains(id) && !self.blocked.contains(id)
}

///|
pub fn Request::validate(self : Request) -> String? {
  let people : Map[String, Bool] = Map([])
  let papers : Map[String, Bool] = Map([])
  for r in self.reviewers {
    if invalid_id(r.id) || people.contains(r.id) || r.capacity < 0 {
      return Some("invalid reviewer: \{r.id}")
    }
    people[r.id] = true
  }
  for p in self.papers {
    if invalid_id(p.id) || papers.contains(p.id) || p.need < 0 {
      return Some("invalid paper: \{p.id}")
    }
    papers[p.id] = true
    if p.authors.is_empty() || p.authors.any(id => invalid_id(id)) {
      return Some("missing or invalid author: \{p.id}")
    }
    for id in p.blocked {
      if !people.contains(id) {
        return Some("unknown blocked reviewer: \{id}")
      }
    }
  }
  None
}

///|
fn invalid_id(id : String) -> Bool {
  id.is_empty() || id.trim().length() != id.length()
}
