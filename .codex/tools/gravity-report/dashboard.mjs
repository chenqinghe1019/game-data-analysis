import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
import {readFile,readdir,stat,appendFile} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=fileURLToPath(new URL('./ltv/',import.meta.url));
const local=path.resolve(root,'../../../../output/ltv-preview');
const python=path.join(process.env.LOCALAPPDATA,'Python/pythoncore-3.14-64/python.exe');
const ps=path.resolve(path.dirname(process.execPath),'../../native/powershell/pwsh.exe');
const execute=async(file,args,timeout=30000)=>{
 const {stdout}=await promisify(execFile)(file,args,{cwd:root,windowsHide:true,timeout,env:{...process.env,PYTHONUTF8:'1',PATH:path.dirname(process.execPath)+';'+process.env.PATH}});
 return stdout.trim();
};
const task=async(...args)=>JSON.parse(await execute(ps,['-NoProfile','-NonInteractive','-File',path.join(root,'task.ps1'),...args]));
const manage=async(...args)=>JSON.parse(await execute(python,['manage.py',...args],90000));
const read=async p=>readFile(p,'utf8').catch(()=> '');
const date=t=>new Date(+new Date(t)+28800000).toISOString().slice(0,19).replace('T',' ');
const jobFile=path.join(local,'dashboard-events.jsonl');
let active='',png;
export const deskBusy=()=>['重新取数','手动播报'].includes(active);
async function history(logDir){
 const events=[];
 for(const file of (await readdir(logDir)).filter(f=>/^\d{4}-\d\d-\d\d\.jsonl$/.test(f)).sort().slice(-7)){
  for(const line of (await read(path.join(logDir,file))).split('\n')){
   let e;try{e=JSON.parse(line)}catch{continue}
   if(e.event==='job-finished')events.push({time:date(e.time),id:e.project,action:e.push?'投放播报':'生成预览',state:e.state});
  }
 }
 for(const day of (await readdir(path.join(local,'journal')).catch(()=>[])).filter(d=>/^\d{4}-\d\d-\d\d$/.test(d)).sort().slice(-14)){
  const dir=path.join(local,'journal',day);
  const parts=await Promise.all(['text','image'].map(k=>read(path.join(dir,k))));
  const files=await Promise.all(['text','image','digest'].map(k=>stat(path.join(dir,k)).catch(()=>null)));
  const last=Math.max(...files.map(f=>f?.mtimeMs||0));if(!last)continue;
  events.push({id:'ltv',time:date(last),state:parts.every(x=>x==='ok')?'success':'pending',action:'日报 '+day.slice(5)+' · '+parts.map((s,i)=>['文字','图片'][i]+(s==='ok'?'已发送':'待核对')).join(' / ')});
 }
 for(const l of (await read(jobFile)).split('\n'))if(l)try{events.push(JSON.parse(l))}catch{}
 const runs=path.join(local,'runs');
 for(const day of (await readdir(runs).catch(()=>[])).filter(d=>/^\d{4}-\d\d-\d\d$/.test(d)).sort().slice(-7)){
  for(const run of (await readdir(path.join(runs,day))).filter(n=>/^\d+$/.test(n))){
   const tests=await Promise.all(['markdown','image'].map(k=>read(path.join(runs,day,run,'three-weeks-test-'+k))));
   if(tests.every(s=>s.startsWith('ok ')))events.push({time:tests[1].slice(3,22).replace('T',' '),id:'ltv',action:'三周文案调试 · 图文已发送',state:'success'});
  }
 }
 return events.sort((a,b)=>b.time.localeCompare(a.time)).slice(0,150);
}
export async function dashboard(req,res,{json,bodyOf,logDirectory,busy}){
 const route=req.url.slice('/api/desk/'.length);
 try{
 if(req.method==='GET'){
  if(route==='image' && png){const data=await readFile(png);res.writeHead(200,{'Content-Type':'image/png','Cache-Control':'no-store'});return res.end(data)}
  if(route==='targets')return json(res,200,await manage('targets'));
  if(route==='status'){
   const [schedule,ltv,events]=await Promise.all([task().catch(()=>null),manage('status').catch(()=>null),history(logDirectory)]);
   if(ltv?.preview)png=path.join(local,'runs',ltv.preview.date,ltv.preview.run,'dashboard.png');
   return json(res,200,{schedule,ltv,events,active,today:date(Date.now()).slice(0,10),busy:busy()});
  }
  return json(res,404,{error:'未找到资源'});
 }
 const names={template:'调整文案',schedule:'调整定时',target:'修改接收会话',preview:'重新取数',test:'单聊测试',send:'手动播报'};
 if(req.method!=='POST'||!Object.hasOwn(names,route))return json(res,404,{error:'操作不存在'});
 const data=await bodyOf(req);
 if(active||busy())return json(res,409,{error:'有任务正在运行，请稍后再试'});
 active=names[route];
 try{
  const current=await task();
  if(current.running)return json(res,409,{error:'日报执行中，请稍后再试'});
  if(route==='schedule'){
   if(!/^([01]\d|2[0-3]):[0-5]\d$/.test(data.time)||typeof data.enabled!=='boolean')throw Error();
   const saved=await task(data.time,data.enabled?'on':'off');
   if(saved.time!==data.time||saved.enabled!==data.enabled)throw Error();
  }else if(route==='template'){
   if(typeof data.caption!=='string'||!data.caption.trim()||data.caption.length>36||![2,3,4,5].includes(data.weeks))throw Error();
   await manage('template',data.caption,String(data.weeks));
  }else if(route==='target'){
   if(!/^[a-f0-9]{24}$/.test(data.key))throw Error();
   await manage('target',data.key);
  }else if(route==='test'){
   if(data.confirm!=='王斌')throw Error();
   await manage('test');
  }else{
   const args=['report.py','--fetch'];
   if(route==='send'){
    const day=date(Date.now()-86400000).slice(0,10);
    const cfg=await manage('status');
    if(!data.confirm||data.confirm!==cfg.group)throw Error();
    if((await read(path.join(local,'journal',day,'image')))==='ok')return json(res,409,{error:'该数据日已发送，不重复推送'});
    args.push('--publish','--send');
   }
   await execute(python,args,900000);
  }
  if(route!=='send')await appendFile(jobFile,JSON.stringify({time:date(Date.now()),id:'ltv',state:'success',action:active})+'\n');
  return json(res,200,{ok:true});
 }catch{
  await appendFile(jobFile,JSON.stringify({time:date(Date.now()),id:'ltv',state:'failed',action:active})+'\n');
  return json(res,409,{error:'操作未确认完成，请检查登录、计划任务或回执后再试'});
 }finally{active=''}
 }catch{return json(res,503,{error:'无法读取本机任务或企微会话，请检查服务'})}
}
