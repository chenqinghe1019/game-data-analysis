// Offline invariant checks. No browser, credentials, live DB writes or network.
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {externalTotals,externalSnapshotForCutoff} from '../../../.codex/tools/gravity-report/external-hourly.mjs';
import {aggregateAcquisition,acquisitionView} from '../../../.codex/tools/gravity-report/hero-acquisition.mjs';
import {imageBatchMessages,sendImageBatch} from '../../../.codex/tools/gravity-report/wecom-image-batch.mjs';
import {docSyncHour} from '../../../.codex/tools/gravity-report/wecom-doc-sync.mjs';
import {beijingSlot,hourlyScheduleStatus,nextScheduleSlot,periodDirectory,periodForSlot,requirePeriod,validateTestPeriods} from '../../../.codex/tools/gravity-report/test-periods.mjs';
import {activeHeroProjects,gravityMetrics} from '../../../.codex/tools/gravity-report/run-hero-acquisition.mjs';
import {GravityRollupMismatch,validateExternalProjectRollup} from '../../../.codex/tools/gravity-report/run.mjs';
const originalProject={spend:40344.9899,roi:0.0696};
const verifiedTotal={spend:40344.9899,revenue:3275,roi:0.0812};
assert.equal(validateExternalProjectRollup(originalProject,verifiedTotal,verifiedTotal,true).roi,0.0812);
assert.throws(()=>validateExternalProjectRollup(originalProject,verifiedTotal,verifiedTotal),GravityRollupMismatch);
assert.throws(()=>validateExternalProjectRollup(originalProject,{...verifiedTotal,roi:0.0696},verifiedTotal,true),GravityRollupMismatch);
assert.throws(()=>validateExternalProjectRollup(originalProject,verifiedTotal,{...verifiedTotal,revenue:2808},true),GravityRollupMismatch);
const decemberFirst={name:'第一期',startDate:'2026-12-01',endDate:'2026-12-02'};
const decemberSecond={name:'第二期',startDate:'2026-12-03',endDate:'2026-12-04'};
const periodSchedule={testPeriods:validateTestPeriods([decemberSecond,decemberFirst]),hours:[0,11]};
assert.throws(()=>validateTestPeriods([decemberFirst,{...decemberSecond,startDate:'2026-12-02'}]),/重叠/);
assert.equal(periodForSlot(periodSchedule,'2026-12-01T00'),undefined);
assert.equal(requirePeriod(periodSchedule,beijingSlot(new Date('2026-12-02T16:00:00Z')),true).name,'第一期');
assert.equal(requirePeriod(periodSchedule,'2026-12-03T11',true).name,'第二期');
assert.throws(()=>requirePeriod(periodSchedule,'2026-12-03T12',true),/小时/);
assert.throws(()=>requirePeriod(periodSchedule,'2026-12-05T11',true),/测试周期/);
assert.notEqual(periodDirectory('history',decemberFirst),periodDirectory('history',decemberSecond));
assert.equal(periodDirectory('history'), 'history');
const planned={...periodSchedule,enabled:true};
assert.equal(nextScheduleSlot(planned,'2026-12-02T23','hero'),'2026-12-03T00:00');
assert.equal(nextScheduleSlot(planned,'2026-12-05T00','hero'),null);
assert.equal(nextScheduleSlot({...planned,testPeriods:[decemberSecond]},'2026-12-01T16','hero'),'2026-12-03T11:00');
assert.equal(nextScheduleSlot({enabled:true,hours:[0],startAt:'2026-12-04T00:00'},'2026-12-01T12','external'),'2026-12-04T00:00');
const status=hourlyScheduleStatus({...planned,enabled:false},'hero',
  {hasReport:true,canPush:true,now:new Date('2026-12-01T04:00:00Z')});
assert.match(status.cycle,/周期已生效/);
assert.equal(status.state,'定时推送已关闭');
assert.equal(status.nextSendAt,null);
const gravity={date:'2026-12-01',project:'英雄就是我',apps:[
  {id:'1',paid:{spend:100,revenue:10,roi:0.10},total:{spend:100,revenue:40,roi:0.40}},
  {id:'2',paid:{spend:300,revenue:90,roi:0.30},total:{spend:300,revenue:120,roi:0.40}},
  {id:'3',paid:null,total:null},
  {id:'4',paid:null,total:{spend:0,revenue:100,roi:0}},
]};
assert.deepEqual(gravityMetrics(gravity,gravity.date),{spend:400,paidRoi:0.25,totalRoi:0.4});
assert.throws(()=>gravityMetrics({...gravity,apps:[gravity.apps[0],gravity.apps[0]]},gravity.date),/重复/);
const heroConfig={project:{groups:[
  {name:'第一组',projects:[{id:'1'},{id:'2'}]}, {name:'无投放组',projects:[{id:'3'},{id:'4'}]},
]}};
assert.deepEqual(activeHeroProjects(heroConfig,gravity).map(app=>app.id),['1','2']);
assert.throws(()=>activeHeroProjects(heroConfig,{...gravity,apps:gravity.apps.slice(0,3)}),/配置不一致/);
const code=new URL('../../../.codex/tools/gravity-report/',import.meta.url);
assert.equal(docSyncHour('10:00'),false);
assert.equal(docSyncHour('00:00'),false);
assert.equal(docSyncHour('11:00'),true);
assert.equal(docSyncHour('24:00'),true);
const closing={date:'2026-11-23',time:'24:00',ta:[12,20,3,100,5,0.15,0.8,0.5,1.2,30]};
const prepared=externalSnapshotForCutoff(closing);
assert.deepEqual(prepared.ta.slice(6,8),[null,null]);
assert.deepEqual(prepared.ta.slice(0,6),closing.ta.slice(0,6));
assert.deepEqual(prepared.ta.slice(8),closing.ta.slice(8));
assert.deepEqual(closing.ta.slice(6,8),[0.8,0.5]);
assert.equal(externalSnapshotForCutoff({...closing,time:'11:00'}).ta,closing.ta);
assert.equal(externalSnapshotForCutoff({...closing,baseline:true}).ta,closing.ta);
for(const name of await fs.readdir(code)) if(name.endsWith('.mjs')) {
  const check=spawnSync(process.execPath,['--check',fileURLToPath(new URL(name,code))],{encoding:'utf8'});
  assert.equal(check.status,0,name+': '+check.stderr);
}
const baseline={date:'2026-11-16',time:'24:00',baseline:true,ta:[548,552,45,1804],gravity:{paid:{spend:3661.27}}};
const morning={date:'2026-11-17',time:'09:00',ta:[10,20,2,100],gravity:{paid:{spend:50}}};
const later={...morning,time:'10:00',ta:[15,30,3,120],gravity:{paid:{spend:70}}};
assert.deepEqual(externalTotals([baseline,morning,later],baseline).get(later),[563,1924,3731.27]);
const firstPeriodRow={...morning,date:'2026-12-01',time:'24:00',periodStartDate:'2026-12-01'};
const nextPeriodDay={...later,date:'2026-12-02',periodStartDate:'2026-12-01'};
assert.deepEqual(externalTotals([firstPeriodRow,nextPeriodDay]).get(nextPeriodDay),[25,220,120]);
assert.deepEqual(externalTotals([nextPeriodDay]).get(nextPeriodDay),[null,null,null]);
const nextPeriodStart={...later,date:'2026-12-03',periodStartDate:'2026-12-03'};
assert.deepEqual(externalTotals([nextPeriodStart]).get(nextPeriodStart),[15,120,70]);
const row=(date,time,spend)=>({date,time,gravity:{spend,paidRoi:0.1,totalRoi:0.2},paid:{registrations:10,payers:2,payRate:0.2,arppu:20},total:{}});
const view=acquisitionView([row('2026-11-20','23:00',90),row('2026-11-20','24:00',100),row('2026-11-21','01:00',10)],'2026-11-20');
assert.equal(view.visible.length,2);
assert.equal(view.values.at(-1)[7],110);
const headers='新增日期,媒体平台,新增,新增首日付费人数,新增首日付费金额,新增首日付费率,新增首日ARPPU';
const media=headers+'\n2026-11-20,tencent,100,10,100,10%,10\n2026-11-20,bytedance,20,10,300,50%,30';
const total='新增日期,新增,新增首日付费人数,新增首日付费金额,新增首日付费率,新增首日ARPPU\n2026-11-20,150,30,600,20%,20';
const aggregated=aggregateAcquisition(media,total,'2026-11-20');
assert.equal(aggregated.paid.arppu,20);
assert.equal(aggregated.paid.payRate,20/120);
assert.throws(()=>aggregateAcquisition(media+'\n2026-11-20,tencent,100,10,100,10%,10',total,'2026-11-20'));
const pictures=[Buffer.from('image1'),Buffer.from('image2')];
assert.deepEqual(imageBatchMessages(pictures,'test').map(x=>x.key),['image-1','image-2','text']);
assert.throws(()=>imageBatchMessages([Buffer.alloc(2*1024*1024+1)],'test'));
const states=new Map([['image-1','sent']]),sent=[];
await sendImageBatch('https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=00000000-0000-0000-0000-000000000000',pictures,'test',{
 delivery:{status:async k=>states.get(k),begin:async k=>states.set(k,'sending'),sent:async k=>states.set(k,'sent')},
 fetchImpl:async (_url,req)=>{sent.push(JSON.parse(req.body).msgtype);return {ok:true,json:async()=>({errcode:0})};}
});
assert.deepEqual(sent,['image','text']);
console.log('PASS: syntax, cumulative snapshots, prior-day24 visibility, weighted media, duplicate rejection, image resume; no network used.');
