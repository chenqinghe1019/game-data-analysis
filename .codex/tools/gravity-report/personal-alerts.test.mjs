import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp,writeFile,mkdir,rm,readFile} from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {createAlerts,failure} from './personal-alerts.mjs';
test('alerts: private destination, restart, recovery, stale sync, uncertain delivery',async()=>{
 const root=await mkdtemp(path.join(os.tmpdir(),'alert-test-'));
 try {
  const put=(name,data)=>writeFile(path.join(root,name),JSON.stringify(data));
  await put('personal-alerts.json',{chat_id:'test-only'});
  const calls=[];
  let timeout=false;
  const init=()=>createAlerts(root,()=>{},async(_,args)=>{
    calls.push(JSON.parse(args.at(-1)));
    if(timeout) throw Error('timeout');
    return {stdout:'{"success":true}'};
  },1000);
  let a=init();
  const err=failure('企微image-2发送失败 secret');
  await Promise.all([a.notify('hero','正式播报',err),a.notify('hero','正式播报',err)]);
  a=init();
  await a.notify('hero','正式播报',err);
  await a.notify('hero','正式播报',null);
  await a.notify('hero','正式播报',null);
  assert.equal(calls.length,2);
  assert.match(calls[1].markdown.content,/恢复/);
  assert.ok(!calls[1].markdown.content.includes(err));
  const dir='external/wecom-doc-sync/';
  await mkdir(path.join(root,dir),{recursive:true});
  await put(dir+'request.json',{requestedAt:new Date(500)});
  await put(dir+'status.json',{state:'pending',at:new Date(2000),error:'当前小时没有预置行'});
  await a.document();
  assert.equal(calls.length,2);
  await put(dir+'request.json',{requestedAt:new Date(1500)});
  await a.document();
  await a.document();
  assert.match(calls[2].markdown.content,/预置行/);
  await put(dir+'status.json',{state:'success',at:new Date(3000)});
  await a.document();
  timeout=true;
  await a.notify('hero','正式播报',err);
  await init().notify('hero','正式播报',err);
  assert.equal(calls.length,5);
  assert.ok(calls.every(c=>c.chat_id==='test-only'&&!c.markdown.content.includes('secret')));
  assert.match(await readFile(path.join(root,'personal-alert-state.json'),'utf8'),/unknown/);
  const rejected=createAlerts(root,()=>{},async()=>{throw Object.assign(Error(),{stdout:'{"errcode":850003}'});});
  await rejected.notify('hero','正式播报',null);
  const state=JSON.parse(await readFile(path.join(root,'personal-alert-state.json'),'utf8'));
  assert.equal(state['hero/正式播报'].delivery,'rejected');
  state['hero/正式播报'].at=new Date(0).toISOString();
  await put('personal-alert-state.json',state);
  await init().notify('hero','正式播报',null);
  assert.equal(calls.length,5);
 } finally {await rm(root,{recursive:true,force:true});}
});

test('permission reminders use Beijing 10am, skip old cycles and survive restarts',async()=>{
 const root=await mkdtemp(path.join(os.tmpdir(),'reminder-'));
 try{
  const calls=[];
  const init=()=>createAlerts(root,()=>{},async(_,args)=>{
    if(args.includes('sessions'))return {stdout:JSON.stringify({sessions:[{chat_id:'private',chat_type:'single'}]})};
    calls.push(JSON.parse(args.at(-1)));
    return {stdout:'{"success":true}'};
  });
  await writeFile(path.join(root,'personal-alerts.json'),'{"chat_id":"private"}');
  await writeFile(path.join(root,'permission-reminder.json'),'{"anchor":"2090-12-21"}');
  const a=init();await a.probe();
  const due=Date.parse('2090-12-26T02:00:00Z');
  await a.checkReminder(due-1);
  assert.equal(calls.length,0);
  await a.checkReminder(due);
  const b=init();await b.probe();await b.checkReminder(due+1000);
  assert.equal(calls.length,1);
  assert.match(calls[0].markdown.content,/授权提醒/);
  assert.equal(calls[0].chat_id,'private');
  await b.checkReminder(due+11*86400000);
  assert.equal(calls.length,2);
  assert.match(b.reminder(),/2091-01-10/);
 }finally{await rm(root,{recursive:true,force:true});}
});
