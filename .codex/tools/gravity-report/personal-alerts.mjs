import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
import {readFile,writeFile,rename} from 'node:fs/promises';
import path from 'node:path';

const exec=promisify(execFile);
const names={hero:'英雄就是我',gravity:'下方了',iaa:'IAA',external:'别推我的塔',scheduler:'后台'};
const json=async file=>JSON.parse(await readFile(file,'utf8'));
export function failure(log){
  const tail=log.slice(-1800);
  if(/企微.*(?:失败|未知|未确认|不确定)|Webhook|发送结果/i.test(tail))
    return '群推送异常，请核对图片和文字回执';
  if(/登录.*(?:失效|超时|失败|过期)|请.*登录|未登录|需要.*登录/.test(tail))
    return '登录异常，请检查引力和数数登录状态';
  if(/截图|PNG|Excel|工作簿|EBUSY/i.test(tail)) return '报表生成异常，请检查截图和文件占用';
  if(/数数|引力|取数|看板/.test(tail)) return '取数异常，请检查引力和数数看板';
  return '播报未完成，请查看运行日志';
}

export function createAlerts(root,log,run=exec,started=Date.now()){
  const file=path.join(root,'personal-alert-state.json');
  const target=path.join(root,'personal-alerts.json');
  const cli=path.join(root,'wecom-cli/node_modules/@wecom/cli/bin/wecom.js');
  let queue=Promise.resolve(),lastDoc=started;
  async function save(state){
    await writeFile(file+'.tmp',JSON.stringify(state));
    await rename(file+'.tmp',file);
  }
  async function update(id,channel,issue,slot){
    const state=await json(file).catch(e=>{if(e.code==='ENOENT')return {};throw e;});
    const key=id+'/'+channel;
    const previous=state[key];
    if((previous?.issue??null)===issue && !(issue && previous?.delivery==='rejected' && Date.now()-Date.parse(previous.at)>3600000)) return;
    const {chat_id}=await json(target);
    if(typeof chat_id!=='string'||!chat_id) throw new Error();
    const at=new Date().toISOString();
    const time=slot ? slot+':00' : new Date(Date.now()+8*3600000).toISOString().slice(0,16);
    const recovery=channel==='调度执行'?'调度已恢复，本时段任务已启动。':channel==='正式播报'?'本次播报已成功完成。':'该项检查已恢复正常。';
    const content='**倍特小时报 · '+(channel==='权限检查'?'授权提醒':issue?'异常提醒':'恢复通知')+'**\n'+names[id]+' · '+channel+' · '+time.replace('T',' ')+'（北京时间）\n'+(issue||recovery);
    const record=state[key]={issue,at,delivery:'unknown'};
    await save(state);
    try {
      const {stdout}=await run(process.execPath,[cli,'message','aibot','send','--json',JSON.stringify({chat_id,msg_type:'markdown',markdown:{content}})],{timeout:20000,windowsHide:true});
      const r=JSON.parse(stdout);
      if(r.success===true && !r.errcode && !r.error) record.delivery='accepted';
      else if(r.success===false || r.errcode || r.error) record.delivery='rejected';
    } catch(error) {
      if(!error.killed && !error.signal && error.stdout){
        try {
          const r=JSON.parse(error.stdout);
          if(r.success===false || r.errcode || r.error) record.delivery='rejected';
        } catch { /* No definitive receipt. */ }
      }
    }
    if(record.delivery!=='accepted')health='unavailable';
    await save(state);
    await log('personal-alert',{project:id,channel,issue,delivery:record.delivery});
  }
  function notify(...args){
    queue=queue.then(()=>update(...args)).catch(()=>log('personal-alert-error',{project:args[0]}));
    return queue;
  }
  async function document(){
    const dir=path.join(root,'external/wecom-doc-sync');
    try {
      const req=await json(path.join(dir,'request.json'));
      const requested=Date.parse(req.requestedAt);
      if(!(requested>=started))return;
      const status=await json(path.join(dir,'status.json')).catch(e=>{if(e.code==='ENOENT')return {};throw e;});
      const at=Date.parse(status.at);
      if(Date.now()-requested>16*60000 && !(at>=requested))
        return notify('external','在线表','同步超过16分钟没有返回状态，请检查工作进程');
      if(!(at>lastDoc)||!['success','pending'].includes(status.state))return;
      if(!(Date.parse(req.requestedAt)>=started && Date.parse(req.requestedAt)<=at))return;
      lastDoc=at;
      const missing=String(status.error).includes('没有预置行');
      return notify('external','在线表',status.state==='success'?null:missing?'缺少预置行，请核对模板日期和小时':'同步待处理，请检查文档权限和同步日志');
    } catch(e){if(e.code!=='ENOENT') await notify('external','在线表','同步状态读取失败，请检查本机文件');}
  }
  let health='checking',reminder='';
  async function checkReminder(now=Date.now()){
    try{
      const {anchor}=await json(path.join(root,'permission-reminder.json'));
      if(!/^\d{4}-\d{2}-\d{2}$/.test(anchor))throw new Error();
      const start=Date.parse(anchor+'T10:00:00+08:00');
      const interval=5*86400000;
      const cycle=Math.max(0,Math.floor((now-start)/interval));
      const date=i=>new Date(start+i*interval).toISOString().slice(0,10);
      reminder='下次企微权限检查提醒 '+date(cycle+1)+' 10:00（北京时间，每5天一次）';
      if(!cycle)return;
      const key='scheduler/权限检查';
      const issue=date(cycle)+' 定期提醒。请在企业微信检查机器人的消息和文档权限有效期，按需续期。后台无法读取实际到期时间。';
      const read=async()=> (await json(file).catch(e=>{if(e.code==='ENOENT')return {};throw e;}))[key];
      const previous=await read();
      if(previous?.issue===issue && previous.delivery==='accepted')return;
      if(health==='ready')await notify('scheduler','权限检查',issue);
      const record=await read();
      if(record?.issue!==issue || record.delivery!=='accepted')
        reminder='本期权限提醒尚未确认发送，请直接检查企微消息和文档权限。';
    }catch(e){
      reminder=e.code==='ENOENT'?'':'权限提醒配置或记录读取失败';
    }
  }
  async function probe(){
    let next='unavailable';
    try{
      const {chat_id}=await json(target);
      const {stdout}=await run(process.execPath,[cli,'message','aibot','sessions','list','--json','{}'],{timeout:15000,windowsHide:true});
      const r=JSON.parse(stdout);
      if(!r.errcode && !r.error && chat_id && r.sessions?.some(s=>s.chat_type==='single' && s.chat_id===chat_id))next='ready';
    }catch{}
    if(next!==health)await log('personal-alert-channel',{state:next});
    health=next;
    await checkReminder();
  }
  return {notify,document,probe,checkReminder,reminder:()=>reminder,health:()=>health};
}
