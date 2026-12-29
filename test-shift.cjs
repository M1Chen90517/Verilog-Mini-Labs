const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync(require('node:path').join(__dirname,'shift.html'),'utf8');
const els={bits:{children:Array(4).fill({focus(){}})},source:{},result:{},formula:{},report:{},amount:{value:'2'},reset:{}};
const ctx=vm.createContext({document:{getElementById:k=>els[k]}});
vm.runInContext(html.split('<script>')[1].split('</script>')[0],ctx);
for(let a=0;a<16;a++)for(let n=0;n<=4;n++){
 const r=ctx.shift4(a,n);
 assert.equal(r.out.length,4);assert.equal(r.lost.length,n);
 assert.equal(parseInt(r.out,2),(a<<n)&15);
 assert.equal(parseInt(r.lost+r.out,2),a*2**n);
}
assert.match(els.report.textContent,/输出 4$/);
els.bits.onclick({target:{dataset:{i:'0'}}});
assert.match(els.report.textContent,/输入 5　输出 4$/);
els.amount.value=4;els.amount.onchange();assert.match(els.report.textContent,/输出 0$/);
els.reset.onclick();assert.match(els.report.textContent,/输入 13　输出 4$/);
console.log('PASS 80 cases and simulated controls');
