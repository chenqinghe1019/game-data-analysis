import fs from 'node:fs/promises';
import path from 'node:path';
import {conversionDefaults,validateConversionConfig} from './hero-conversion.mjs';
import {supportsTestPeriods,validateTestPeriods} from './test-periods.mjs';

export const defaults = JSON.parse(await fs.readFile(new URL('./defaults.json', import.meta.url), 'utf8'));
defaults.schedule = {enabled:false,hours:[2]};
defaults.report.browserMode = 'existing';
defaults.report.spendUnit = 'wan-decimal';
defaults.project = normalizeProject(defaults.project);
export const configPath = process.env.GRAVITY_REPORT_CONFIG ??
  path.join(process.env.LOCALAPPDATA, 'GravityWeComReport', 'config.json');
export const iaaConfigPath = path.join(path.dirname(configPath),'iaa','config.json');
export const towerConfigPath = path.join(path.dirname(configPath),'tower','config.json');
export const externalConfigPath = path.join(path.dirname(configPath),'external','config.json');
export const heroConfigPath = path.join(path.dirname(configPath),'hero','config.json');
export const heroConversionConfigPath = path.join(path.dirname(configPath),'hero-conversion','config.json');
export const externalName = '外部小时报';
export const externalRegistrationColumn = '腾讯_注册人数(平台上报)(激活时间)';
export const towerName = '别推我的塔';

function iaaMetrics(fields) {
  return [
    {label:'激活成本',column:fields.activationCost ?? '',format:'number'},
    {label:'广告收入',column:fields.revenue ?? '',format:'number'},
    {label:'广告 ROI',column:fields.roi ?? '',format:'percent'},
  ];
}

function normalizeProject(project) {
  if (project.groups !== undefined || !Array.isArray(project.miniGames) || !Array.isArray(project.apps)) return project;
  const groups = project.miniGames.map(item => ({name:item.name,showProjects:false,projects:[item]}));
  if (project.apps.length) groups.push({name:'APP',showProjects:true,
    projects:project.apps});
  return {name:project.name,groups};
}

export function validateConfig(config, kind = 'gravity') {
  if (kind === 'hero-conversion') return validateConversionConfig(config);
  const {report, project:rawProject} = config ?? {};
  const validText = value => typeof value === 'string' && value.trim().length > 0 && value.length <= 160;
  if (!report || !rawProject || typeof report.url !== 'string') throw new Error('缺少报表或项目配置');
  const project = normalizeProject(rawProject);
  const url = URL.parse(report.url);
  const external = kind === 'external';
  const draft = (kind === 'tower' || external) && report.url === '';
  if (!draft && (!url || url.origin !== 'https://web.gravity-engine.com' || url.username || url.password ||
      !/^#\/pivotReport\/(?:shared|mine)\?id=\d+&category=adreport$/.test(url.hash))) {
    throw new Error('请填写引力引擎投放报表的分享地址或「我的报表」地址');
  }
  if (!validText(project.name) || ![report.title,report.product].every(value=>validText(value) || (draft && value === ''))) {
    throw new Error('请填写报表标题、产品筛选和项目名称');
  }
  if (!Number.isInteger(report.timeoutSeconds) || report.timeoutSeconds < 10 || report.timeoutSeconds > 600 ||
      !Number.isInteger(report.retries) || report.retries < 0 || report.retries > 3) {
    throw new Error('查询超时须为 10–600 秒，重试次数须为 0–3 次');
  }
  let fields;
  let metrics;
  if (kind === 'iaa') {
    metrics = report.metrics === undefined ? iaaMetrics(report.fields ?? {}) : report.metrics;
    if (!Array.isArray(metrics) || metrics.length > 20 || metrics.some(metric=>
      !validText(metric?.label) || !validText(metric?.column) ||
      !['number','integer','percent'].includes(metric.format))) {
      throw new Error('请填写指标显示名、引力原表列名和数字格式，最多可添加 20 项');
    }
    if (new Set(['消耗',...metrics.map(metric=>metric.label)]).size !== metrics.length+1) {
      throw new Error('指标显示名不能重复');
    }
    metrics = metrics.map(({label,column,format})=>({label,column,format}));
    fields = {spend:report.fields?.spend,
      ...Object.fromEntries(metrics.map(({column},index)=>['metric'+index,column]))};
  } else {
    fields = Object.fromEntries(Object.keys(defaults.report.fields).map(key=>[key,report.fields?.[key]]));
  }
  if (external) {
    fields = Object.fromEntries(['spend','impressions','roi']
      .map(key=>[key,report.fields?.[key]]));
    fields.registrations = externalRegistrationColumn;
  }
  const columnNames = Object.values(fields);
  if (!columnNames.every(validText) || new Set(columnNames).size !== columnNames.length) {
    throw new Error('请填写不同的指标列名');
  }
  if (!Array.isArray(project.groups) || project.groups.some(group=>
      !validText(group?.name) || group.name === '全盘' ||
      !Array.isArray(group.projects)) ||
      new Set(project.groups.map(group=>group.name)).size !== project.groups.length) {
    throw new Error('请填写不重复的分组名称');
  }
  const entries = project.groups.flatMap(group=>group.projects);
  if (entries.some(item => !validText(item?.name) || typeof item.id !== 'string' || !/^\d+$/.test(item.id)) ||
      new Set(entries.map(item => item.id)).size !== entries.length) throw new Error('请填写项目名称和不重复的数字 APPID');
  const schedule = config.schedule === undefined ? defaults.schedule : config.schedule;
  if (typeof schedule?.enabled !== 'boolean' || !Array.isArray(schedule.hours) ||
      schedule.hours.some(hour => !Number.isInteger(hour) || hour < 0 || hour > 23) ||
      new Set(schedule.hours).size !== schedule.hours.length ||
      (schedule.enabled && !schedule.hours.length)) throw new Error('请为小时发送选择有效的北京时间小时');
  if (draft && schedule.enabled) throw new Error('请先保存报表链接再启用定时发送');
  const startAt = schedule.startAt ?? '';
  const testPeriods = supportsTestPeriods(kind) ? validateTestPeriods(schedule.testPeriods) : undefined;
  if (external && startAt !== '' && (typeof startAt !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}T(?:[01]\d|2[0-3]):00$/.test(startAt) ||
      new Date(startAt+'Z').toJSON()?.slice(0,16) !== startAt)) {
    throw new Error('首报时点须为有效的北京时间整点');
  }
  const {url:reportUrl,title,product,timeoutSeconds,retries,browserMode='existing'} = report;
  const conversion=kind==='hero' && report.conversion ? validateConversionConfig({
    project:{name:project.name},report:report.conversion,schedule:{enabled:false,hours:[]},
  }).report : undefined;
  let acquisition;
  if(kind==='hero' && report.acquisition) {
    const source=report.acquisition;
    const checked=validateConversionConfig({project:{name:project.name},schedule:{enabled:false,hours:[]},
      report:{url:source.url,title:source.mediaCard,timeoutSeconds,retries}}).report;
    if(!validText(source.totalCard) || source.totalCard===source.mediaCard || source.roiMode!=='gravity' ||
        !/^\d{4}-\d{2}-\d{2}$/.test(source.startDate) || new Date(source.startDate+'T00:00:00Z').toJSON()?.slice(0,10)!==source.startDate) throw new Error('请核对投放汇总卡片、累计起算日期和引力ROI口径');
    acquisition={url:checked.url,mediaCard:checked.title,totalCard:source.totalCard,startDate:source.startDate,roiMode:'gravity'};
  }
  if (!['existing','dedicated','headless'].includes(browserMode)) throw new Error('浏览器模式无效');
  const layout = kind === 'iaa' ? report.layout ?? 'project' : 'project';
  if (!['project','daily','flat'].includes(layout)) throw new Error('报表展示维度无效');
  const spendUnit = report.spendUnit ?? (kind === 'iaa' ? 'yuan' : defaults.report.spendUnit);
  if (!['yuan','wan','wan-decimal'].includes(spendUnit)) throw new Error('消耗显示单位无效');
  const productAppId = report.productAppId ?? '';
  if ((external || kind === 'tower') && !draft && !/^\d+$/.test(productAppId)) throw new Error('请填写引力产品 APPID');
  if (productAppId && !/^\d+$/.test(productAppId)) throw new Error('引力产品 APPID 须为数字');
  if (kind==='hero') {
    for (const item of entries) {
      for (const key of ['taAcquisitionUrl','taConversionUrl']) {
        if (item[key] === undefined || item[key] === '') continue;
        try {
          validateConversionConfig({project:{name:project.name},schedule:{enabled:false,hours:[]},
            report:{url:item[key],title:report.title,timeoutSeconds,retries}});
        } catch (error) {
          throw new Error('APPID '+item.id+'：'+error.message);
        }
      }
    }
  }
  const taUrl = report.taUrl ?? '';
  const taPanelUrl = external ? report.taPanelUrl ?? '' : '';
  if (taPanelUrl) {
    const panel = typeof taPanelUrl === 'string' ? URL.parse(taPanelUrl) : null;
    if (!panel || panel.origin !== 'https://ta-data.feiyu.com' || panel.username || panel.password ||
        panel.pathname !== '/' || panel.search || !/^#\/panel\/panel\/\d+_\d+_\d+$/.test(panel.hash)) {
      throw new Error('请填写数数看板地址');
    }
  } else if (external && (taUrl || !draft)) {
    const ta = URL.parse(taUrl);
    if (!ta || ta.origin !== 'https://ta-data.feiyu.com' || ta.username || ta.password ||
        !/^#\/tga\/ide\/\d+_\d+(?:\?fromPanel=\d+_\d+)?$/.test(ta.hash)) {
      throw new Error('请填写数数 SQL 报表地址');
    }
  }
  const taMediaUrl = !taPanelUrl && external && report.taMediaUrl ? validateTaMediaUrl(report.taMediaUrl,taUrl) : '';
  const taTotalCard = report.taTotalCard ?? '每日累计指标';
  const taMediaCard = report.taMediaCard ?? '【分媒体】每日累计指标';
  const pushTitleTemplate=report.pushTitleTemplate ?? '【{项目}】{日期} {时段}';
  if (external && (!validText(pushTitleTemplate) ||
      /\{[^{}]*\}/g.test(pushTitleTemplate.replace(/\{(项目|日期|时段)\}/g,'')))) {
    throw new Error('推送文本模板最多 160 字，变量支持 {项目}、{日期}、{时段}');
  }
  if (taPanelUrl && (![taTotalCard,taMediaCard].every(validText) || taTotalCard === taMediaCard)) {
    throw new Error('数数总表与分媒体卡片需要填写不同的卡片名称');
  }
  return {...config,report:{url:reportUrl,title,product,timeoutSeconds,retries,browserMode,
    fields,spendUnit,...(external || kind === 'tower' || productAppId ? {productAppId} : {}),
    ...(conversion ? {conversion} : {}),
    ...(acquisition ? {acquisition} : {}),
    ...(external ? {pushTitleTemplate,...(taPanelUrl ? {taPanelUrl,taTotalCard,taMediaCard} : {taUrl,taMediaUrl})} : {}),
    ...(metrics ? {metrics,layout} : {})},
    project:{name:project.name,groups:project.groups.map(group=>({name:group.name,
      projects:group.projects.map(({name,id,taAcquisitionUrl,taConversionUrl})=>({
        name,id,...(kind==='hero' ? {taAcquisitionUrl:taAcquisitionUrl ?? '',taConversionUrl:taConversionUrl ?? ''} : {}),
      })),
    }))},schedule:{...schedule,...(external ? {startAt} : {}),...(testPeriods ? {testPeriods} : {})}};
}

export function validateTaMediaUrl(value,totalUrl) {
  const media = typeof value === 'string' ? URL.parse(value) : null;
  const total = URL.parse(totalUrl)?.hash.match(/^#\/tga\/ide\/(\d+)_(\d+)/);
  const match = media?.hash.match(/^#\/tga\/ide\/(\d+)_(\d+)(?:\?fromPanel=\d+_\d+)?$/);
  if (!media || media.origin !== 'https://ta-data.feiyu.com' || media.username || media.password ||
      media.pathname !== '/' || media.search || !total || !match || match[1] !== total[1] || match[2] === total[2]) {
    throw new Error('请填写与数数总表同项目的分媒体 SQL 报表地址');
  }
  return media.href;
}

export async function loadConfig(file = configPath, kind = 'gravity') {
  try {
    return validateConfig(JSON.parse(await fs.readFile(file,'utf8')),kind);
  } catch (error) {
    if (error.code === 'ENOENT' && kind === 'hero-conversion') return conversionDefaults();
    if (error.code === 'ENOENT' && kind === 'hero') {
      return validateConfig({...defaults,report:{...defaults.report,
        url:'https://web.gravity-engine.com/#/pivotReport/mine?id=1795155162413133&category=adreport',
        title:'英雄就是我-每日_拉取分时数',product:'英雄就是我',productAppId:'13204597',conversion:conversionDefaults().report},
        project:{name:'英雄就是我',groups:[{name:'微小',projects:[{name:'英雄就是我',id:'13204597'}]}]},
        schedule:{...defaults.schedule,enabled:false}},'hero');
    }
    if (error.code === 'ENOENT' && kind === 'external') {
      return {...defaults,project:{name:externalName,groups:[]},schedule:{enabled:false,hours:[]},
        report:{...defaults.report,productAppId:'',taUrl:'',fields:{
          spend:'平台_消耗',impressions:'平台_展示数',registrations:externalRegistrationColumn,
          roi:'标准_首日付费ROI',
        }}};
    }
    if (error.code === 'ENOENT' && kind === 'tower') {
      return {...defaults,project:{name:towerName,groups:[]},schedule:{enabled:false,hours:[]}};
    }
    if (error.code === 'ENOENT' && (kind === 'iaa' || !process.env.GRAVITY_REPORT_CONFIG)) {
      if (kind !== 'iaa') return defaults;
      return {...defaults,project:{name:'IAA 项目',groups:[{name:'IAA',projects:[]}]},
        report:{...defaults.report,browserMode:'dedicated',layout:'project',spendUnit:'yuan',fields:{spend:defaults.report.fields.spend},
          metrics:iaaMetrics(defaults.report.fields).map((metric,index)=>index === 0 ? metric : {...metric,column:''})}};
    }
    throw error;
  }
}
