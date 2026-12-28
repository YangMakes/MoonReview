// Spreadsheet interchange for the offline demo. Preserve IDs verbatim.
// Refuse formula-like IDs instead of silently changing them on export.
const header = ['类型','编号','上限','需评人数','作者','回避','评审人'];
const quote = s => '"' + String(s).replaceAll('"','""') + '"';
const encode = rows => '\uFEFF' + rows.map(row=>row.map(quote).join(',')).join('\r\n') + '\r\n';

function parse(text) {
  text=text.replace(/^\uFEFF/,'');
  if(text.includes('\uFFFD')) throw Error('无法解码，请保存为 UTF-8 CSV');
  const rows=[];
  let field='', row=[], quoted=false, closed=false;
  function push(){row.push(field);field='';closed=false}
  function finish(){push();if(row.length!==1 || row[0]!=='')rows.push(row);row=[]}
  for(let i=0;i<text.length;i++){
    const c=text[i];
    if(quoted){
      if(c!=='"')field+=c;
      else if(text[i+1]==='"'){field+='"';i++}
      else {quoted=false;closed=true}
    }else if(c===',')push();
    else if(c==='\r'||c==='\n'){
      if(c==='\r'&&text[i+1]==='\n')i++;
      finish();
    }else if(closed || (c==='"' && field))throw Error('记录 '+(rows.length+1)+' 引号位置错误');
    else if(c==='"')quoted=true;
    else field+=c;
  }
  if(quoted)throw Error('末尾引号未闭合');
  if(row.length||field||closed)finish();
  return rows;
}

function id(s){
  if(typeof s!=='string'||!s||s.trim()!==s||/[|\x00-\x1f]/.test(s)||/^[=+@\-＝＋＠－]/.test(s))
    throw Error('编号不能为空、含首尾空格、竖线、控制符或以公式符号开头');
  return s;
}
function integer(s){
  if(!/^\d+$/.test(s)||Number(s)>2147483647)throw Error('人数应为 0 至 2147483647 的整数');
  return Number(s);
}
export function readRules(text){
  const [first,...rows]=parse(text);
  if(!first||first.length!==header.length||header.some((h,i)=>h!==first[i]))
    throw Error('表头不符，请先下载规则模板。分配结果不能直接作为锁定记录导入。');
  const reviewers=[],papers=[],fixed=[];
  rows.forEach((row,i)=>{
    try {
      if(row.length!==header.length)throw Error('应有 7 列');
      const [type,key,cap,need,authors,blocked,reviewer]=row;
      id(key);
      if(type==='评审人' && !(need||authors||blocked||reviewer))
        reviewers.push({id:key,capacity:integer(cap)});
      else if(type==='作品' && !(cap||reviewer))
        papers.push({id:key,need:integer(need),authors:authors.split('|').map(id),blocked:blocked?blocked.split('|').map(id):[]});
      else if(type==='已完成' && !(cap||need||authors||blocked))
        fixed.push({paper:key,reviewer:id(reviewer)});
      else throw Error('请检查类型及多余字段');
    }catch(e){throw Error('记录 '+(i+2)+'：'+e.message)}
  });
  if(!reviewers.length&&!papers.length)throw Error('缺少评审人或作品数据');
  return {request:{reviewers,papers},fixed};
}
export function writeRules({reviewers,papers},fixed){
  return encode([header,
    ...reviewers.map(r=>['评审人',id(r.id),integer(String(r.capacity)),'','','','']),
    ...papers.map(p=>['作品',id(p.id),'',integer(String(p.need)),p.authors.map(id).join('|'),p.blocked.map(id).join('|'),'']),
    ...fixed.map(f=>['已完成',id(f.paper),'','','','',id(f.reviewer)])]);
}
export function writePlan(plan,locked){
  return encode([['作品','评审人','状态','缺额'],
    ...plan.assignments.map((r,i)=>[id(r.paper),id(r.reviewer),i<locked?'已锁定':'新分配',0]),
    ...Object.entries(plan.missing).map(([p,n])=>[id(p),'','待补',integer(String(n))])]);
}
