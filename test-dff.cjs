// Run with Node. Optional argument: ModelSim dff_controls.vcd (1 ps).
const fs=require('node:fs'), vm=require('node:vm'), assert=require('node:assert/strict');
const html=fs.readFileSync(__dirname+'/dff.html','utf8');
const nodes=Object.fromEntries([...html.matchAll(/id="(\w+)"/g)].map(m=>[m[1],{}]));
const ctx=vm.createContext({document:{getElementById:id=>nodes[id]}});
vm.runInContext(html.split('<script>')[1].split('</script>')[0],ctx);
const data=JSON.parse(vm.runInContext('JSON.stringify(trace)',ctx));
if(process.argv[2]){
 const vcd=fs.readFileSync(process.argv[2],'utf8');
 assert.match(vcd,/\$timescale\s+1\s*ps/);
 const ids={}, rows=[];
 let row;
 for(const line of vcd.split(/\r?\n/)){
  if(line.startsWith('$var ')){
   const fields=line.split(/\s+/);
   ids[fields[3]]=['clk','rst_n','set_n','d','q'].indexOf(fields[4])+1;
  }else if(/^#\d/.test(line)){
   row=row?row.slice():[]; row[0]=Number(line.slice(1))/1000; rows.push(row);
  }else if(/^[01x]/.test(line)&&ids[line.slice(1)])row[ids[line.slice(1)]]=line[0];
 }
 assert.deepEqual(rows.filter(r=>r[0]<=355),data);
}
let q='x';
for(let t=0;t<=356;t++){
 nodes.cursor.oninput({target:{value:t}});
 const [,clk,rst,set,d,actual]=data.filter(r=>r[0]<=t).pop();
 if(rst==='0')q='0';
 else if(t%10===5)q=set==='0'?'1':d;
 assert.equal(actual,q);
 assert.ok(nodes.readout.textContent.endsWith('Q = '+q.toUpperCase()));
 assert.doesNotMatch(nodes.plot.innerHTML,/NaN|undefined/);
}
for(const [id,t] of [['start',0],['prev',0],['next',1],['preset',10],['clearQ',27],['rise',35]]){
 nodes[id].onclick(); assert.equal(nodes.cursor.value,t);
}
console.log('PASS 357 time points, navigation and presets');
