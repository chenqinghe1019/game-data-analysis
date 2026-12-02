import fs from 'node:fs/promises';
import path from 'node:path';
import {createRequire} from 'node:module';
import {fileURLToPath,pathToFileURL} from 'node:url';
import {setTimeout as delay} from 'node:timers/promises';
import {loadConfig,heroConfigPath} from './config.mjs';
import {GravityRollupMismatch,openReport,selectReportProduct,refreshReport,collect} from './run.mjs';
import {readAcquisitionCards} from './hero-acquisition-source.mjs';
import {aggregateAcquisition,appendAcquisition} from './hero-acquisition.mjs';
import {readConversionDashboard} from './hero-conversion-source.mjs';
import {conversionDefaults} from './hero-conversion.mjs';
import {appendConversionHistory} from './hero-conversion-history.mjs';
import {readWebhook} from './webhook.mjs';
import {externalDelivery} from './external-retry.mjs';
import {sendImageBatch} from './wecom-image-batch.mjs';
import {beijingSlot,periodDirectory,requirePeriod} from './test-periods.mjs';

export async function captureGravity(chromium,config,date) {
  const browser=await chromium.launchPersistentContext(path.join(process.env.LOCALAPPDATA,'GravityWeComReport/Chrome'),
    {channel:'chrome',headless:config.report.browserMode === 'headless',viewport:{width:1600,height:1000}});
  try {
    const page=browser.pages()[0] ?? await browser.newPage();
    const ids=heroProjects(config).map(({id})=>id);
    const apps=[];
    for (const id of ids) {
      const report={...config.report,productAppId:id};
      let rollups;
      let retries=report.retries;
      for (let attempt=0;attempt<=retries;attempt++) {
        try {
          await openReport(page,report,'hero',attempt>0 || apps.length>0);
          await selectReportProduct(page,report,true);
          const source=await refreshReport(page,date,report.timeoutSeconds*1000,report.product,'external',id);
          rollups=await collect(page,{...config,report},date,source,{useSourceRoi:true});
          break;
        } catch(error) {
          const mismatch=error instanceof GravityRollupMismatch;
          if (mismatch && report.retries>0) retries=Math.max(retries,2);
          const reason=error.message.split('\n')[0];
          if (attempt===retries) throw new Error('APPID '+id+' 引力取数失败：'+reason,{cause:error});
          const pause=mismatch ? (attempt===0 ? 12 : 30) : 0;
          console.warn('APPID '+id+' 引力'+(pause ? '等待 '+pause+' 秒再' : '')+'重新加载后重试：'+reason);
          if (pause) await delay(pause*1000);
        }
      }
      apps.push({id,...rollups});
    }
    return {date,project:config.project.name,apps,observedAt:new Date().toISOString()};
  } finally {await browser.close();}
}

function heroProjects(config) {
  const projects=config.project.groups.flatMap(group=>group.projects.map(project=>({...project,group:group.name})));
  if (projects.length) return projects;
  if (config.report.productAppId) return [{id:config.report.productAppId,name:config.report.product}];
  throw new Error('请在项目配置中添加英雄就是我的 APPID');
}

export function activeHeroProjects(config,gravity) {
  const projects=heroProjects(config);
  if (!gravity.apps) {
    if (projects.length!==1) throw new Error('多 APPID 播报须提供逐 APPID 校验过的引力数据');
    return gravityMetrics(gravity,gravity.date).spend>0 ? projects : [];
  }
  const byId=new Map(gravity.apps.map(app=>[app.id,app]));
  if (byId.size!==gravity.apps.length || byId.size!==projects.length || projects.some(app=>!byId.has(app.id))) {
    throw new Error('引力返回的 APPID 与项目配置不一致');
  }
  return projects.filter(app=>{
    const {total,paid}=byId.get(app.id);
    if (total===null && paid===null) return false;
    if (!Number.isFinite(total?.spend) || total.spend<0) throw new Error('APPID '+app.id+' 引力消耗无效');
    return total.spend>0;
  });
}

export function gravityMetrics(source,date) {
  if(source.date!==date || source.project!=='英雄就是我') throw new Error('引力日期或项目不一致');
  if(source.apps?.length===1) return gravityMetrics({...source,apps:undefined,rollups:source.apps[0]},date);
  if(source.apps) {
    let spend=0,paidRevenue=0,totalRevenue=0;
    const validMoney=value=>Number.isFinite(value) && value>=0;
    if (!source.apps.length || new Set(source.apps.map(app=>app.id)).size!==source.apps.length) throw new Error('引力 APPID 汇总为空或包含重复项目');
    for (const {id,paid,total} of source.apps) {
      if ((total===null && paid===null) || total?.spend===0) continue;
      if (!total || ![total.spend,total.revenue,total.roi].every(validMoney) ||
          (!paid && total.spend>0) || (paid && (![paid.spend,paid.revenue,paid.roi].every(validMoney) ||
          Math.abs(paid.spend-total.spend)>0.01 || paid.revenue>total.revenue+0.01))) {
        throw new Error('APPID '+id+' 缺少可汇总的引力消耗或首日付费金额');
      }
      if (total.spend>0 && (Math.abs(total.revenue/total.spend-total.roi)>0.000051 ||
          Math.abs(paid.revenue/paid.spend-paid.roi)>0.000051 || paid.spend<=0)) {
        throw new Error('APPID '+id+' 的引力首日付费金额与原始 ROI 不一致');
      }
      spend+=total.spend;
      paidRevenue+=paid?.revenue ?? 0;
      totalRevenue+=total.revenue;
    }
    return {spend,paidRoi:spend ? paidRevenue/spend : null,totalRoi:spend ? totalRevenue/spend : null};
  }
  if(source.rollups) {
    const {paid,total}=source.rollups;
    if(!paid || !total || ![paid.spend,paid.roi,total.spend,total.roi].every(value=>Number.isFinite(value) && value>=0) || Math.abs(paid.spend-total.spend)>0.01) throw new Error('引力买量与含自然量原始汇总无效');
    return {spend:paid.spend,paidRoi:paid.roi,totalRoi:total.roi};
  }
  const totals=source.rows.filter(row=>row[0]==='全盘');
  const media=source.rows.filter(row=>row[2]!=='合计' && row[2]!=='自然量');
  if(totals.length!==1 || !media.length) throw new Error('缺少完整的引力项目及媒体数据');
  const spend=totals[0][3];
  if(!Number.isFinite(spend) || spend<0 || Math.abs(media.reduce((sum,row)=>sum+row[3],0)-spend)>0.01) throw new Error('引力买量媒体消耗之和与全盘不一致');
  if(media.length!==1) throw new Error('多媒体ROI需读取引力非自然量原始汇总，不能平均媒体ROI');
  return {spend,totalRoi:totals[0][6],paidRoi:media[0][6]};
}

function mergeAcquisition(rows,date) {
  if (rows.length===1) return rows[0];
  const sum=key=>rows.reduce((total,row)=>({
    registrations:total.registrations+row[key].registrations,payers:total.payers+row[key].payers,
    amount:total.amount+row[key].amount,
  }),{registrations:0,payers:0,amount:0});
  const paid=sum('paid');
  return {date,media:rows.flatMap(row=>row.media),total:sum('total'),paid:{...paid,
    payRate:paid.registrations ? paid.payers/paid.registrations : null,
    arppu:paid.payers ? paid.amount/paid.payers : null}};
}

function mergeConversion(rows,date) {
  if (rows.length===1) return rows[0];
  const start=rows.reduce((sum,row)=>sum+row.start,0);
  const launch=rows.reduce((sum,row)=>sum+row.launch,0);
  const nodes=rows[0].nodes.map((node,index)=>{
    const counts=rows.map(row=>row.nodes[index].devices);
    const devices=counts.every(Number.isSafeInteger) ? counts.reduce((sum,count)=>sum+count,0) : null;
    return {...node,devices,rate:node.id==='launch_scene_start' || devices===null ? null : devices/start};
  });
  const end=nodes.find(node=>node.id==='enter_home_first').devices;
  return {date,start,launch,end,rate:end===null ? null : end/start,nodes};
}

async function readHeroDashboards(chromium,config,date,sourceDirectory,projects) {
  const {report}=config;
  const legacy=heroProjects(config).length===1;
  const acquisition=report.acquisition ?? {url:'https://ta-data.feiyu.com/#/panel/panel/44_1749_0'};
  const conversion=report.conversion ?? conversionDefaults().report;
  const sources=projects.map(project=>{
    const acquisitionUrl=project.taAcquisitionUrl || (legacy ? acquisition.url : '');
    const conversionUrl=project.taConversionUrl || (legacy ? conversion.url : '');
    if (!acquisitionUrl || !conversionUrl) throw new Error('请为有消耗的 APPID '+project.id+' 配置数数投放及前期转化看板');
    return {...project,acquisitionUrl,conversionUrl};
  });
  const urls=sources.flatMap(({acquisitionUrl,conversionUrl})=>[acquisitionUrl,conversionUrl]);
  if (new Set(urls).size!==urls.length) throw new Error('活跃 APP 的数数看板链接重复，请核对各看板的 APPID 范围');
  const acquisitions=[],conversions=[],source=[];
  for (const app of sources) {
    console.log('正在读取 APPID '+app.id+' 的数数投放与前期转化');
    const appDirectory=path.join(sourceDirectory,app.id);
    const cards=await readAcquisitionCards(chromium,appDirectory,{...acquisition,url:app.acquisitionUrl,
      timeout:report.timeoutSeconds*1000,retries:report.retries,browserMode:report.browserMode});
    const front=await readConversionDashboard(chromium,{...conversion,url:app.conversionUrl},date,
      (csv,attempt)=>fs.writeFile(path.join(appDirectory,'conversion.attempt-'+attempt+'.csv'),csv),report.browserMode);
    acquisitions.push(aggregateAcquisition(cards.media,cards.total,date));
    conversions.push(front.data);
    source.push({id:app.id,group:app.group,name:app.name,acquisition:cards.source,conversion:front.source});
  }
  return {data:mergeAcquisition(acquisitions,date),conversion:mergeConversion(conversions,date),source};
}

async function main() {
  const root=fileURLToPath(new URL('../../../outputs/gravity-wecom/hero/',import.meta.url));
  const preview=process.argv.includes('--preview');
  const activeConfigPath=process.env.GRAVITY_REPORT_CONFIG ?? heroConfigPath;
  const config=await loadConfig(activeConfigPath,'hero');
  const currentSlot=beijingSlot();
  const runDate=currentSlot.slice(0,10);
  const slot=process.env.GRAVITY_REPORT_SLOT;
  if(slot && (!/^\d{4}-\d{2}-\d{2}T(?:[01]\d|2[0-3])$/.test(slot) || slot.slice(0,10)!==runDate)) throw new Error('定时时点与当前北京时间不符');
  const period=requirePeriod(config.schedule,slot ?? currentSlot,
    !preview && Boolean(process.argv.includes('--send') || process.env.GRAVITY_WECOM_WEBHOOK));
  const official=path.join(periodDirectory(root,period),'英雄就是我_小时报_累计.xlsx');
  const previewRoot=path.join(root,'previews');
  let output=path.resolve(period && !preview ? official : process.argv[2] ?? official);
  if (period && preview) {
    const relative=path.relative(previewRoot,output);
    if (!relative || relative.startsWith('..') || path.isAbsolute(relative)) {
      output=path.join(previewRoot,String(Date.now()),'预览.xlsx');
    }
  }
  const directory=path.dirname(output);
  if(path.extname(output).toLowerCase()!=='.xlsx') throw new Error('输出文件须为xlsx');
  const clockHour=(slot ?? currentSlot).slice(11);
  const date=clockHour==='00' ? new Date(Date.parse(runDate+'T00:00:00Z')-86400000).toISOString().slice(0,10) : runDate;
  const hour=clockHour==='00' ? '24' : clockHour;
  const settingsFile=path.join(directory,'report-settings.json');
  const settings=await fs.readFile(settingsFile,'utf8').then(JSON.parse,error=>{if(error.code==='ENOENT') return {};throw error;});
  const deps=process.env.GRAVITY_NODE_MODULES ?? path.join(process.env.USERPROFILE,'.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules');
  const require=createRequire(path.join(deps,'package.json'));
  const chromium=require('playwright').chromium;
  const startDate=period?.startDate ?? process.env.HERO_ACQUISITION_START_DATE ?? config.report.acquisition?.startDate ?? settings.startDate ?? date;
  const roiMode=process.env.HERO_ACQUISITION_ROI ?? config.report.acquisition?.roiMode ?? settings.roiMode ?? 'gravity';
  await fs.mkdir(directory,{recursive:true});
  await fs.writeFile(settingsFile,JSON.stringify({startDate,roiMode},null,2));
  const sourceDirectory=path.join(directory,'sources',Date.now().toString());
  await fs.mkdir(sourceDirectory,{recursive:true});
  const gravity=process.env.HERO_ACQUISITION_GRAVITY_JSON
    ? JSON.parse(await fs.readFile(process.env.HERO_ACQUISITION_GRAVITY_JSON,'utf8'))
    : await captureGravity(chromium,config,date);
  if(gravity.hour && gravity.hour!==clockHour) throw new Error('引力快照不是当前小时，请重新拉取');
  if (gravity.date!==date || gravity.project!==config.project.name) throw new Error('引力日期或项目不一致');
  await fs.writeFile(path.join(sourceDirectory,'gravity.json'),JSON.stringify(gravity,null,2));
  const active=activeHeroProjects(config,gravity);
  if (!active.length) {
    console.log('本次无投放消耗，已跳过播报和数数取数。');
    return;
  }
  const metrics=gravityMetrics(gravity,date);
  const {data,conversion,source}=await readHeroDashboards(chromium,config,date,sourceDirectory,active);
  if(new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai'}).format(new Date())!==runDate) throw new Error('取数期间跨天');
  const snapshot={...data,time:hour+':00',gravity:metrics,source};
  const conversionSnapshot={...conversion,time:hour+':00',source};
  await fs.writeFile(path.join(sourceDirectory,'snapshot.json'),JSON.stringify(snapshot,null,2));
  await fs.writeFile(path.join(sourceDirectory,'conversion.snapshot.json'),JSON.stringify(conversionSnapshot,null,2));
  const archive=path.join(directory,'hourly-snapshots.sqlite');
  const acquisitionImage=path.join(directory,'英雄就是我_买量小时报.png');
  const conversionImage=path.join(directory,'英雄就是我_前期转化.png');
  const result=await appendAcquisition(snapshot,archive,output,deps,{startDate,roiMode,deferSave:true,pngOutput:acquisitionImage});
  const conversionArchive=path.join(directory,'conversion-snapshots.sqlite');
  const converted=await appendConversionHistory(conversionSnapshot,conversionArchive,output,deps,{workbook:result.workbook,pngOutput:conversionImage});
  const images=[acquisitionImage,conversionImage];
  const bundle={date,time:hour+':00',images,workbooks:[output],archive,conversionArchive};
  await fs.writeFile(path.join(directory,'latest-bundle.json'),JSON.stringify(bundle,null,2));
  const webhook=process.argv.includes('--send') ? await readWebhook(activeConfigPath) : process.env.GRAVITY_WECOM_WEBHOOK;
  if(process.argv.includes('--send') && !webhook) throw new Error('英雄就是我尚未配置Webhook');
  if(webhook && !process.argv.includes('--preview')) {
    const sentDirectory=path.join(directory,'sent-slots',date+'T'+hour);
    await fs.mkdir(sentDirectory,{recursive:true});
    await sendImageBatch(webhook,await Promise.all(images.map(image=>fs.readFile(image))),
      '【'+config.project.name+'】'+date+' 截至北京时间 '+Number(hour)+' 点',
      {delivery:slot ? externalDelivery(sentDirectory,'bundle') : undefined});
  }
  console.log(JSON.stringify({...bundle,startDate,roiMode,rows:result.rows,conversionRows:converted.rows,latest:result.values.at(-1)}));
}
// A preview uses the same persisted data and layout, but never sends messages.
if(process.argv[1] && import.meta.url===pathToFileURL(process.argv[1]).href) main().catch(error=>{
  console.error('英雄买量小时报测试失败：'+error.message);process.exitCode=1;
});
