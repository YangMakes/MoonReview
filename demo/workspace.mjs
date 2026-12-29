// The assigned prefix is the contract used by complete(), CSV and the browser.
export function toggleLock(rows,index,locked){
  const copy=rows.slice();
  const [row]=copy.splice(index,1);
  const n=locked+(index<locked?-1:1);
  copy.splice(index<locked?n:locked,0,row);
  return {rows:copy,fixed:copy.slice(0,n)};
}
export function entries(plan,locked){
  return plan.assignments.map(({reviewer,paper},i)=>({
    reviewer,paper,i,status:i<locked?'已完成':'新分配'
  })).concat(Object.entries(plan.missing).map(([paper,gap])=>({paper,gap,status:'待补'})));
}
export function filterRows(rows,query,status,person){
  const s=query.trim().toLowerCase();
  return rows.filter(r=>(!status||status===r.status)&&(!person||person===r.reviewer)&&
    [r.paper,r.reviewer??''].some(x=>x.toLowerCase().includes(s)));
}

export function groupWorks(papers,records,order){
  const groups=new Map(papers.map(p=>[p.id,{...p,rows:[],done:0,gap:0}]));
  for(const row of records){
    const g=groups.get(row.paper);
    if(row.gap)g.gap=row.gap;
    else{
      g.rows.push(row);
      if(row.status==='已完成')g.done++;
    }
  }
  for(const g of groups.values())g.rows.sort((a,b)=>order.get(a.reviewer)-order.get(b.reviewer));
  return [...groups.values()];
}
