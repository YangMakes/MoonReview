import assert from 'node:assert/strict';
import {readRules,writeRules,writePlan} from '../demo/csv.mjs';
const request={reviewers:[{id:'甲,"一"',capacity:3},{id:'乙',capacity:0}],
  papers:[{id:'001',need:2,authors:['李,四','五'],blocked:['乙']}]};
const fixed=[{reviewer:'甲,"一"',paper:'001'}];
const text=writeRules(request,fixed);
for(const csv of [text,text.slice(1).trimEnd(),text.replaceAll('\r\n','\n')])
  assert.deepEqual(readRules(csv),{request,fixed});
for(const csv of [text+'"',text.replace('"3"','"-1"'),text.replace('"3"','"3"x'),
  text.replace('评审人','未知'),text.replace('乙','=A1'),text.replace('作品','未知'),
  text.replace('李,四','李|'),text.replace('"已完成"','"已完成",')]) assert.throws(()=>readRules(csv));
const result=writePlan({assignments:fixed,missing:{'001':1}},1);
assert.match(result,/"001","甲,""一""","已锁定","0"/);
assert.match(result,/"001","","待补","1"/);
assert.throws(()=>readRules(result));
assert.throws(()=>writePlan({assignments:[],missing:{'=1':1}},0));
console.log('CSV round trips and rejection checks passed');

// Exercise the actual offline bundle, including MoonBit's eligibility rules.
const {readFileSync}=await import('node:fs');
const html=readFileSync('_build/MoonReview.html','utf8');
const modules=[...html.matchAll(/from "(data:text\/javascript;base64,[^"]+)"/g)];
const {plan}=await import(modules[0][1]);
const csv=await import(modules[1][1]);
const example=csv.readRules(readFileSync('examples/rules.csv','utf8'));
const response=JSON.parse(plan(JSON.stringify(example.request),JSON.stringify(example.fixed)));
assert.deepEqual(response.issues,[]);
assert.equal(response.plan.assignments.length,5);
assert.deepEqual(response.plan.assignments[0],example.fixed[0]);
assert.match(csv.writePlan(response.plan,1),/"作品B","评审丙","新分配"/);
console.log('Bundled CSV example passed');
