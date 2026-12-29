import assert from 'node:assert/strict';
import {toggleLock,entries,filterRows,groupWorks} from '../demo/workspace.mjs';
const rows=[{paper:'A',reviewer:'甲'},{paper:'B',reviewer:'乙'},{paper:'C',reviewer:'甲'}];
for(let locked=0;locked<=3;locked++){
  for(let i=0;i<3;i++){
    const result=toggleLock(rows,i,locked);
    assert.deepEqual(new Set(result.rows),new Set(rows));
    assert.equal(result.fixed.length,locked+(i<locked?-1:1));
    assert.deepEqual(result.rows.slice(0,result.fixed.length),result.fixed);
    for(let j=0;j<3;j++)assert.equal(result.fixed.includes(rows[j]),i===j?j>=locked:j<locked);
  }
}
const all=entries({assignments:rows,missing:{A:2}},1);
assert.equal(filterRows(all,' a ','','').length,2);
assert.equal(filterRows(all,'','待补','')[0].gap,2);
assert.equal(filterRows(all,'','新分配','甲')[0].i,2);
assert.equal(filterRows(all,'','已完成','乙').length,0);
console.log('Lock transitions and filtered row identity passed');
const papers=[{id:'A',need:3},{id:'B',need:1},{id:'C',need:0}];
const order=new Map([['甲',0],['乙',1]]);
const assigned=[{paper:'A',reviewer:'甲'},{paper:'A',reviewer:'乙'}];
for(const index of [0,1]){
  const {rows:changed}=toggleLock(assigned,index,0);
  const groups=groupWorks(papers,entries({assignments:changed,missing:{A:1,B:1}},1),order);
  assert.deepEqual(groups.map(g=>[g.id,g.done,g.gap]),[['A',1,1],['B',0,1],['C',0,0]]);
  assert.deepEqual(groups[0].rows.map(r=>r.reviewer),['甲','乙']);
  assert.equal(groups[0].rows[index].i,0);
}
console.log('Work progress, gaps and stable reviewer order passed');
