import {createRequire} from 'node:module';
import path from 'node:path';
import fs from 'node:fs/promises';
import {openTaSession} from '../external-hourly.mjs';
const out=process.argv[2];
const require=createRequire(path.join(process.env.USERPROFILE,'.cache/codex-runtimes/codex-primary-runtime/dependencies/node/package.json'));
const {chromium}=require('playwright');
const url='https://ta-data.feiyu.com/#/panel/panel/41_2182_0';
const timeout=100000;
const {context,close}=await openTaSession(chromium,timeout,'headless');
try{
 const page=await context.newPage();
 page.setDefaultTimeout(timeout);
 await page.goto(url,{waitUntil:'domcontentloaded'});
 await page.waitForURL(url,{timeout:25000}).catch(async()=>{throw Error('专用会话停留在 '+new URL(page.url()).hostname+' '+await page.title())});
 const query=page.getByRole('button',{name:'查询',exact:true});
 await query.waitFor();
 if(page.url()!==url)throw Error('看板地址不符');
 await query.click();
 const link=page.getByRole('link',{name:'LTV（nb_open_ID）',exact:true});
 const card=page.getByTestId(/^panel-report-card-\d+$/).filter({has:link});
 await card.waitFor();
 const href=await link.getAttribute('href');
 if(!/\/41_3912(?:$|[?#/])/.test(href||'') || !(await page.locator('body').innerText()).includes('【全渠道】LTV'))throw Error('看板或卡片身份不符');
 await card.hover();
 const refresh=card.getByTestId(/--header--refresh-btn$/);
 const start=Date.now();
 await refresh.click();
 for(;;){
  await refresh.hover();
  const stamp=(await page.locator('body').innerText()).match(/最后更新时间[：:]\s*(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})/)?.[1];
  if(stamp && Date.parse(stamp.replace(/\s+/,'T')+'+08:00')>=start-3000)break;
  if(Date.now()-start>timeout)throw Error('无法确认本次刷新');
  await page.waitForTimeout(1000);
 }
 const filters=await page.getByRole('button',{name:'查询',exact:true}).evaluate(el=>el.parentElement.parentElement.innerText);
 const inputs=await page.locator('input:visible').evaluateAll(els=>els.map(e=>[e.placeholder,e.value]));
 await fs.writeFile(path.join(out,'scope.json'),JSON.stringify({url,href,filters,inputs},null,2));
 await card.getByTestId(/--header--more-menu-btn$/).click();
 const item=page.getByRole('menuitem',{name:'数据导出',exact:true}).filter({visible:true});
 const [file]=await Promise.all([page.waitForEvent('download'),item.click()]);
 if(!file.suggestedFilename().endsWith('.csv'))throw Error('未取得 CSV');
 await file.saveAs(path.join(out,'source.csv'));
}finally{await close()}
