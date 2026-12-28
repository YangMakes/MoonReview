// Independent subset oracle. Enumerate all 512 ways to select edges, then
// compare coverage, peak and squared total load, including the locked prefix.
import {strict as assert} from 'node:assert';
import {readFileSync} from 'node:fs';
const html=readFileSync('_build/MoonReview.html','utf8');
const {plan}=await import(html.match(/from "(data:text\/javascript;base64,[^"]+)"/)[1]);
let seed=173;
function random(n) {
  seed=(Math.imul(seed,1664525)+1013904223)>>>0;
  return Math.floor(seed*n/4294967296);
}
const ids=['a','b','c'];
const edges=Array.from({length:9},(_,i)=>({reviewer:ids[i%3],paper:String(Math.floor(i/3))}));
const subsets=Array.from({length:512},(_,m)=>{
  const rows=edges.filter((_,i)=>m&(1<<i));
  const loads=ids.map(id=>rows.filter(r=>r.reviewer===id).length);
  const counts=ids.map((_,i)=>rows.filter(r=>r.paper===String(i)).length);
  const score=(9-rows.length)*1000+Math.max(...loads)*100+loads.reduce((s,x)=>s+x*x,0);
  return {m,rows,loads,counts,score};
});
let partial=0,locked=0;
for(let t=0;t<2000;t++){
  const banned=random(512);
  const reviewers=ids.map(id=>({id,capacity:random(4)}));
  const papers=ids.map((_,j)=>({id:String(j),need:random(4),authors:['outside'],
    blocked:ids.filter((_,i)=>banned&(1<<(3*j+i)))}));
  const valid=subsets.filter(s=>!(s.m&banned)&&ids.every((_,i)=>
    s.loads[i]<=reviewers[i].capacity&&s.counts[i]<=papers[i].need));
  const fixed=valid[random(valid.length)];
  const optimum=Math.min(...valid.filter(s=>(s.m&fixed.m)===fixed.m).map(s=>s.score));
  const result=JSON.parse(plan(JSON.stringify({reviewers,papers}),JSON.stringify(fixed.rows)));
  const rows=result.plan.assignments;
  assert.deepEqual(rows.slice(0,fixed.rows.length),fixed.rows);
  const actual=valid.find(s=>s.rows.length===rows.length&&s.rows.every(e=>
    rows.some(r=>r.paper===e.paper&&r.reviewer===e.reviewer)));
  assert.ok(actual,'invalid allocation at case '+t);
  assert.equal(actual.score,optimum,'objective mismatch at case '+t);
  assert.equal(Number(result.reason?.shortfall??0),papers.reduce((s,p)=>s+p.need,0)-rows.length);
  if(result.reason)partial++;
  if(fixed.m)locked++;
}
console.log('2000 exact comparisons passed',{partial,locked});
