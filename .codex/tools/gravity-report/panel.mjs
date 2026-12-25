import {dashboard,deskBusy} from './dashboard.mjs';
import {createServer} from 'node:http';
import {spawn} from 'node:child_process';
import {appendFile, readFile, mkdir, writeFile, rename} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {configPath,loadConfig,validateConfig} from './config.mjs';
import {clearLogin,loginStatus,saveLogin} from './login.mjs';
import {readWebhook,saveWebhook,webhookStatus} from './webhook.mjs';
import {gameProjects,gravityProject,projectScript} from './game-projects.mjs';
import {externalWorkbookName} from './external-hourly.mjs';
import {claimExternalAttempt,externalAttemptTimeout,needsDispatch} from './external-retry.mjs';
import {orderProjects,readScheduleOrder,saveScheduleOrder} from './schedule-order.mjs';
import {checkWecomConnection} from './wecom-connection.mjs';
import {createAlerts,failure} from './personal-alerts.mjs';
import {beijingSlot,canScheduleSlot,hourlyScheduleStatus,periodDirectory,periodForSlot,requirePeriod,supportsTestPeriods} from './test-periods.mjs';

const host = '127.0.0.1';
const port = Number(process.env.GRAVITY_PANEL_PORT ?? 8731);
if (!Number.isInteger(port) || port < 1024 || port > 65535) throw new Error('后台端口无效');
const origin = 'http://' + host + ':' + port;
const page = await readFile(new URL('./panel.html', import.meta.url));
const projectsPage = await readFile(new URL('./game-projects.html', import.meta.url));
const outputDirectory = fileURLToPath(new URL('../../../outputs/gravity-wecom/', import.meta.url));
const logDirectory = path.join(path.dirname(configPath),'logs');
const scheduleOrderFile=path.join(path.dirname(configPath),'scheduler.json');
const jobs = new Map();
let historyExport = null;
const isRunning = () => deskBusy() || [...jobs.values()].some(job=>job.state === 'running');
let saving = false;
let scheduling = false;
let wecomCheck = null;
const alerts=createAlerts(path.dirname(configPath),logEvent);

async function logEvent(event, details = {}) {
  const time = new Date();
  const day = new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai'}).format(time);
  try {
    await mkdir(logDirectory,{recursive:true});
    await appendFile(path.join(logDirectory,day+'.jsonl'),JSON.stringify({time:time.toISOString(),event,...details})+'\n');
  } catch (error) {
    console.error('无法写入播报日志：'+error.message);
  }
}

function startJob(project, webhook, slot = null, retry = null, period = undefined, mode) {
  const push = Boolean(webhook);
  const job = {state:'running',log:'',startedAt:new Date().toISOString(),push,slot,scriptId:project.scriptId};
  if (retry) job.attempt=retry.attempt;
  jobs.set(project.id,job);
  const env = {...process.env,GRAVITY_REPORT_CONFIG:project.config,GRAVITY_LOGIN_CONFIG:configPath};
  env.GRAVITY_REPORT_KIND = project.id;
  env.REPORT_SILENT=mode==='headless'?'1':'0';
  if (push) env.GRAVITY_WECOM_WEBHOOK = webhook;
  else delete env.GRAVITY_WECOM_WEBHOOK;
  if (slot) env.GRAVITY_REPORT_SLOT = slot;
  else delete env.GRAVITY_REPORT_SLOT;
  const root = project === gravityProject ? outputDirectory : path.join(outputDirectory,project.id);
  const preview = Boolean(period && !push);
  const directory = preview ? path.join(root,'previews',String(Date.now())) : periodDirectory(root,period);
  const output = path.join(directory,preview ? '预览.xlsx' : projectScript(project).workbookName ?? (project.id === 'external' ? externalWorkbookName : Date.now()+'.xlsx'));
  const child = spawn(process.execPath,[projectScript(project).entry,output,...(preview ? ['--preview'] : [])],{env,windowsHide:true,
    timeout:retry ? externalAttemptTimeout : 20*60*1000});
  void logEvent('job-started',{project:project.id,scriptId:project.scriptId,slot,push,startedAt:job.startedAt,...(retry ? {attempt:retry.attempt} : {})});
  let authIssue;
  const append = message => {
    job.log=(job.log+message).slice(-10000);
    const platform=job.log.match(/\[AUTH\] (引力|数数)/)?.[1];
    if(push && platform && !authIssue){
      authIssue=platform+'登录或安全验证未通过，请在专用浏览器确认登录';
      void alerts.notify(project.id,'正式播报',authIssue,slot);
    }
  };
  for (const stream of [child.stdout,child.stderr]) stream.setEncoding('utf8').on('data',append);
  child.once('error',error => append('无法启动脚本：'+error.message));
  child.once('close',async (code,signal) => {
    if(push && code===0 && !job.slow) void alerts.notify(project.id,'执行时长',null,slot);
    if (retry) {
      try { await retry.finish(code === 0); void alerts.notify(project.id,'重试记录',null,slot); }
      catch (error) { void alerts.notify(project.id,'重试记录','保存重试状态失败，请核对回执',slot); append('无法保存重试状态：'+error.message+'\n'); }
    }
    const skipped = code === 0 && job.log.includes('本次无投放消耗，已跳过播报和数数取数。');
    job.state = code !== 0 ? 'failed' : skipped ? 'skipped' : 'success';
    job.finishedAt = new Date().toISOString();
    if (job.state === 'success') job.output = output;
    if(push && !skipped){
      void alerts.notify(project.id,'正式播报',code===0?null:signal?'播报超时或进程中断，请核对回执':authIssue || failure(job.log),slot);
      if(project.id==='external' && job.log.includes('企业文档后置任务未启动'))
        void alerts.notify('external','在线表','文档同步任务未启动，请检查本机配置',slot);
    }
    if (signal) append('播报进程已终止（'+signal+'）');
    void logEvent('job-finished',{project:project.id,...job,code,signal,log:job.log.replace(/https?:\/\/[^\s"'<>]+/g,'[URL]')});
  });
}

const expectedSlots=new Map();
let watching=false;
async function watchReports(){
  if(watching)return;
  watching=true;
  try {
    const now=Date.now(),slot=beijingSlot(new Date(now));
    const elapsed=now-Date.parse(slot+':00:00+08:00');
    for(const project of gameProjects){
      const job=jobs.get(project.id);
      if(job?.push && job.state==='running' && !job.slow && now-Date.parse(job.startedAt)>10*60000){
        job.slow=true;
        void alerts.notify(project.id,'执行时长','运行超过10分钟，请检查进度',job.slot);
      }
      try {
        const {schedule}=await loadConfig(project.config,project.id);
        if(elapsed<20*60000){
          if(canScheduleSlot(schedule,slot,project.id))expectedSlots.set(project.id,slot);
          else expectedSlots.delete(project.id);
          continue;
        }
        if(expectedSlots.get(project.id)!==slot)continue;
        expectedSlots.delete(project.id);
        if(!canScheduleSlot(schedule,slot,project.id))continue;
        await readFile(path.join(path.dirname(project.config),'sent-slots',slot));
      } catch(e){
        void alerts.notify(project.id,'时段检查',e.code==='ENOENT'?'调度窗口已结束，未找到任务启动记录':'无法检查任务启动记录',slot);
      }
    }
    await alerts.document();
  } finally { watching=false; }
}

async function checkSchedule() {
  const beijing = new Date(Date.now()+8*60*60*1000);
  const minute = beijing.getUTCMinutes();
  if (saving || scheduling || isRunning() || minute >= 20) return;
  scheduling = true;
  try {
    const slot = beijing.toISOString().slice(0,13);
    const order=await readScheduleOrder(scheduleOrderFile,gameProjects);
    void alerts.notify('scheduler','调度顺序',null);
    for (const project of orderProjects(gameProjects,order)) {
      // All projects share the 20-minute dispatch window, so a higher priority
      // report's query/retry cannot make later reports expire after five minutes.
      try {
        const {schedule,report} = await loadConfig(project.config,project.id);
        if (!canScheduleSlot(schedule,slot,project.id)) continue;
        const directory = path.join(path.dirname(project.config),'sent-slots');
        if(!await needsDispatch(directory,slot,project.id)) continue;
        const period = periodForSlot(schedule,slot);
        const webhook = await readWebhook(project.config);
        if (!webhook) {
          void alerts.notify(project.id,'调度','未配置群机器人，无法推送',slot);
          continue;
        }
        void alerts.notify(project.id,'调度',null,slot);
        await mkdir(directory,{recursive:true});
        // Claim before launching so a restart cannot send the same project and slot twice.
        const retry=project.id === 'external' ? await claimExternalAttempt(directory,slot) : null;
        if (project.id === 'external') {
          if (!retry) continue;
        } else await writeFile(path.join(directory,slot),'started\n',{flag:'wx'});
        startJob(project,webhook,slot,retry,period,report.browserMode);
        void alerts.notify(project.id,'时段检查',null,slot);
        void alerts.notify(project.id,'调度执行',null,slot);
        return;
      } catch (error) {
        if (error.code === 'EEXIST') continue;
        void alerts.notify(project.id,'调度执行','调度失败，请检查配置和任务记录',slot);
        console.error('小时发送调度失败：'+error.message);
        void logEvent('schedule-error',{project:project.id,message:error.message.replace(/https?:\/\/[^\s"'<>]+/g,'[URL]')});
      }
    }
  } catch(error) {
    void alerts.notify('scheduler','调度顺序','调度顺序读取失败');
    console.error('小时发送调度失败：'+error.message);
    void logEvent('schedule-error',{message:error.message.replace(/https?:\/\/[^\s"'<>]+/g,'[URL]')});
  } finally { scheduling = false; }
}

function json(response, status, body) {
  response.writeHead(status, {'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store'});
  response.end(JSON.stringify(body));
}

async function bodyOf(request) {
  let size = 0;
  const chunks = [];
  for await (const chunk of request) {
    size += chunk.length;
    if (size > 64 * 1024) throw new Error('配置请求超过大小限制');
    chunks.push(chunk);
  }
  return JSON.parse(Buffer.concat(chunks).toString('utf8'));
}

const server = createServer(async (request,response) => {
  try {
    if (request.headers.host !== host+':'+port) return json(response,403,{error:'请使用本机后台地址'});
    if (request.method==='GET' && ['/hero-conversion','/hero-conversion/'].includes(request.url)) {
      response.writeHead(302,{'Location':'/hero#taSection','Cache-Control':'no-store'});
      return response.end();
    }
    if (request.url === '/tower' || request.url.startsWith('/tower/')) {
      return json(response,404,{error:'该播报配置已移除，请使用联合小时报'});
    }
    const project = gameProjects.find(item=>item !== gravityProject &&
      (request.url === item.settings || request.url.startsWith(item.settings+'/'))) ?? gravityProject;
    const routePath = project === gravityProject ? request.url : request.url.slice(project.settings.length) || '/';
    const route = request.method + ' ' + routePath;
    if (project===gravityProject && route==='GET /projects') {
      const html=await readFile(new URL('./dashboard.html',import.meta.url));
      response.writeHead(200,{'Content-Type':'text/html; charset=utf-8','Cache-Control':'no-store','X-Frame-Options':'DENY','Referrer-Policy':'no-referrer'});
      return response.end(html);
    }
    if (project===gravityProject && request.url.startsWith('/api/desk/')) {
      if (request.method!=='GET' && (request.headers.origin!==origin || !request.headers['content-type']?.startsWith('application/json'))) return json(response,403,{error:'请求必须来自本机后台页面'});
      return await dashboard(request,response,{json,bodyOf,logDirectory,busy:()=>isRunning()||scheduling||saving});
    }
    if (project === gravityProject && route === 'GET /ltv-sample.png') {
      const png=await readFile(new URL('../../../output/ltv-preview/LTV-heat.png',import.meta.url)).catch(()=>null);
      if (!png) return json(response,404,{error:'暂无样例'});
      response.writeHead(200,{'Content-Type':'image/png','Cache-Control':'no-store'});
      return response.end(png);
    }
    if (route === 'GET /' || (project === gravityProject && route === 'GET /projects-classic')) {
      response.writeHead(200,{'Content-Type':'text/html; charset=utf-8','Cache-Control':'no-store','X-Frame-Options':'DENY'});
      return response.end(route === 'GET /' ? page : projectsPage);
    }
    if (project === gravityProject && route === 'GET /api/game-projects') {
      const ordered=orderProjects(gameProjects,await readScheduleOrder(scheduleOrderFile,gameProjects));
      return json(response,200,await Promise.all(ordered.map(async (item,index)=>{
        const config = await loadConfig(item.config,item.id);
        const canPush=(await webhookStatus(item.config)).configured;
        return {id:item.id,name:config.project.name || item.name || '引力投放项目',
          script:projectScript(item).name,settings:item.settings,
          hourlyStatus:hourlyScheduleStatus(config.schedule,item.id,{hasReport:Boolean(config.report.url),canPush}),
          configured:Boolean(config.report.url),scheduleEnabled:config.schedule.enabled,executionPosition:index+1};
      })));
    }
    if (route === 'GET /api/config') return json(response,200,await loadConfig(project.config,project.id));
    if (route === 'GET /api/projects') {
      const {report} = await loadConfig(project.config,project.id);
      try {
        const catalog = JSON.parse(await readFile(project.config+'.projects.json','utf8'));
        if (catalog.reportUrl === report.url && catalog.product === report.product) {
          return json(response,200,{date:catalog.date,projects:catalog.projects});
        }
      } catch (error) {
        if (error.code !== 'ENOENT') throw error;
      }
      return json(response,200,{date:null,projects:[]});
    }
    if (route === 'GET /api/job') {
      const config=await loadConfig(project.config,project.id);
      const canPush=(await webhookStatus(project.config)).configured;
      return json(response,200,{
        ...(jobs.get(project.id) ?? {state:'idle',log:''}),busy:isRunning(),canPush,alertHealth:alerts.health(),permissionReminder:alerts.reminder(),
        hourlyStatus:hourlyScheduleStatus(config.schedule,project.id,{hasReport:Boolean(config.report.url),canPush}),
      });
    }
    if (route === 'GET /api/login') return json(response,200,await loginStatus());
    if (route === 'GET /api/webhook') return json(response,200,await webhookStatus(project.config));
    if (request.headers.origin !== origin || !request.headers['content-type']?.startsWith('application/json')) {
      return json(response,403,{error:'请求必须来自本机后台页面'});
    }
    if (route === 'POST /api/wecom/check') {
      if(wecomCheck) return json(response,409,{error:'正在检查企业微信连接，请稍候'});
      wecomCheck=checkWecomConnection(project.config);
      try {
        const result=await wecomCheck;
        if(project.id==='external') result.scheduleEnabled=(await loadConfig(project.config,project.id)).schedule.enabled;
        return json(response,200,result);
      }
      finally { wecomCheck=null; }
    }
    if(project===gravityProject && route==='PUT /api/schedule-order') {
      const {order}=await bodyOf(request);
      if(saving || scheduling) return json(response,409,{error:'请稍候重试'});
      saving=true;
      try {
        const saved=await saveScheduleOrder(scheduleOrderFile,order,gameProjects);
        void logEvent('execution-order-updated',{order:saved});
        return json(response,200,{order:saved});
      } finally {saving=false;}
    }
    if (route === 'POST /api/history' && supportsTestPeriods(project.id)) {
      if (historyExport) return json(response,409,{error:'正在生成历史副本，请稍候'});
      const {periodStart=''}=await bodyOf(request);
      const {schedule}=await loadConfig(project.config,project.id);
      const period=schedule.testPeriods?.find(item=>item.startDate===periodStart);
      if (periodStart!=='' && !period) return json(response,400,{error:'请选择已保存的测试周期'});
      if (historyExport) return json(response,409,{error:'正在生成历史副本，请稍候'});
      const archive=project.id==='hero' ? periodDirectory(path.join(outputDirectory,'hero'),period)
        : path.join(periodDirectory(path.dirname(project.config),period),'hourly-snapshots.sqlite');
      const directory=periodDirectory(path.join(outputDirectory,project.id+'-history'),period);
      // Export in a separate process; do not claim a report job or block the scheduler.
      historyExport=new Promise((resolve,reject)=>{
        const worker=spawn(process.execPath,[fileURLToPath(new URL(project.id==='hero' ? './hero-history.mjs' : './external-history.mjs',import.meta.url)),archive,directory],
          {windowsHide:true,timeout:120_000});
        let stdout='',stderr='';
        worker.stdout.setEncoding('utf8').on('data',chunk=>{stdout+=chunk;});
        worker.stderr.setEncoding('utf8').on('data',chunk=>{stderr=(stderr+chunk).slice(-4000);});
        worker.once('error',reject);
        worker.once('close',code=>{
          if (code!==0) return reject(new Error(stderr.replace(/\(node:\d+\).*\n/g,'').trim() || '历史副本生成失败，请重试'));
          try { resolve(JSON.parse(stdout.trim().split(/\r?\n/).at(-1))); } catch { reject(new Error('历史副本结果读取失败')); }
        });
      });
      try {
        const result=await historyExport;
        // Open only the newly exported copy, never the live cumulative workbook.
        await new Promise((resolve,reject)=>{
          const opener=spawn('explorer.exe',[result.output],{windowsHide:true,detached:true,stdio:'ignore'});
          opener.once('error',reject);
          opener.once('spawn',()=>{opener.unref();resolve();});
        });
        return json(response,200,result);
      } finally { historyExport=null; }
    }
    if (route === 'PUT /api/webhook') {
      const settings = await bodyOf(request);
      if (saving || scheduling || isRunning()) return json(response,409,{error:'请等待当前操作完成'});
      saving = true;
      try {
        await saveWebhook(settings === null ? null : settings.url,project.config);
        return json(response,200,await webhookStatus(project.config));
      } finally { saving = false; }
    }
    if (route === 'PUT /api/login') {
      const login = await bodyOf(request);
      if (saving || scheduling || isRunning()) return json(response,409,{error:'请等待当前操作完成'});
      saving = true;
      try {
        if (login === null) await clearLogin();
        else await saveLogin(login.email,login.password);
        return json(response,200,await loginStatus());
      } finally { saving = false; }
    }
    if (route === 'PUT /api/config') {
      const config = validateConfig(await bodyOf(request),project.id);
      if (saving || scheduling || isRunning()) return json(response,409,{error:'请等待当前操作完成'});
      saving = true;
      try {
        const previous = await loadConfig(project.config,project.id);
        const today = beijingSlot().slice(0,10);
        if (previous.schedule.testPeriods?.some(period=>period.startDate<=today &&
            !config.schedule.testPeriods?.some(item=>item.startDate===period.startDate))) {
          return json(response,400,{error:'已开始的测试周期须保留，以便继续查看历史记录'});
        }
        if (previous.schedule.testPeriods?.some(period=>{
          const updated=config.schedule.testPeriods?.find(item=>item.startDate===period.startDate);
          const earliestEnd=period.endDate < today ? period.endDate : today;
          return updated && updated.endDate<earliestEnd;
        })) return json(response,400,{error:'结束日期不能缩短到已经经过的日期'});
        if (config.schedule.enabled && !(await webhookStatus(project.config)).configured &&
            !previous.schedule.enabled) {
          return json(response,400,{error:'请先在后台保存企微 Webhook'});
        }
        await mkdir(path.dirname(project.config),{recursive:true});
        const pending = project.config+'.'+process.pid+'.tmp';
        await writeFile(pending,JSON.stringify(config,null,2)+'\n','utf8');
        await rename(pending,project.config);
      } finally { saving = false; }
      return json(response,200,config);
    }
    if (route === 'POST /api/run') {
      const {push} = await bodyOf(request);
      if (typeof push !== 'boolean') return json(response,400,{error:'请指定运行模式'});
      if (saving || scheduling || isRunning()) return json(response,409,{error:'请等待当前操作完成'});
      saving = true;
      try {
        const config = await loadConfig(project.config,project.id);
        if (!config.report.url) return json(response,400,{error:'请先保存该项目的报表配置'});
        const slot = beijingSlot();
        const period = requirePeriod(config.schedule,slot,push);
        const webhook = push ? await readWebhook(project.config) : null;
        if (push && !webhook) return json(response,400,{error:'请先在后台保存企微 Webhook'});
        startJob(project,webhook,period ? slot : null,null,period,config.report.browserMode);
        return json(response,202,jobs.get(project.id));
      } finally { saving = false; }
    }
    return json(response,404,{error:'页面不存在'});
  } catch (error) {
    return json(response,400,{error:error.message});
  }
});
server.listen(port,host,() => {
  console.log('引力引擎播报后台 '+origin);
  void logEvent('panel-started',{port,pid:process.pid});
  checkSchedule();
  void alerts.probe();
  setInterval(()=>void alerts.probe(),15*60000).unref();
  setInterval(checkSchedule,10_000).unref();
  setInterval(()=>void watchReports().catch(()=>logEvent('monitor-error')),30_000).unref();
});
