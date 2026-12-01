import path from 'node:path';

export function supportsTestPeriods(kind) {
  return kind === 'hero' || kind === 'external';
}

function validDate(value) {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) &&
    new Date(value+'T00:00:00Z').toJSON()?.slice(0,10) === value;
}

export function validateTestPeriods(periods = []) {
  if (!Array.isArray(periods) || periods.length > 100) throw new Error('最多配置100个测试周期');
  const ordered = periods.map(period => {
    const {name='',startDate,endDate} = period ?? {};
    if (!validDate(startDate) || !validDate(endDate) || endDate < startDate) {
      throw new Error('请填写有效的测试开始和结束日期，结束日期不能早于开始日期');
    }
    if (typeof name !== 'string' || name.length > 80) throw new Error('测试周期名称最多80个字');
    return {name:name.trim(),startDate,endDate};
  }).sort((a,b)=>a.startDate.localeCompare(b.startDate));
  if (ordered.some((period,index)=>index > 0 && period.startDate <= ordered[index-1].endDate)) {
    throw new Error('测试周期不能重叠');
  }
  return ordered;
}

export function beijingSlot(now = new Date()) {
  return new Date(now.getTime()+8*3600_000).toISOString().slice(0,13);
}

export function reportSlot(slot) {
  const hour = Number(slot.slice(11));
  const day = slot.slice(0,10);
  const date = hour === 0 ? new Date(Date.parse(day+'T00:00:00Z')-86400_000).toISOString().slice(0,10) : day;
  return {date,hour,time:hour === 0 ? '24:00' : slot.slice(11)+':00'};
}

export function periodForSlot(schedule,slot) {
  const {date} = reportSlot(slot);
  return schedule.testPeriods?.find(period=>period.startDate <= date && date <= period.endDate);
}

export function canScheduleSlot(schedule,slot,kind) {
  if (!schedule.enabled || !schedule.hours.includes(reportSlot(slot).hour)) return false;
  if (schedule.testPeriods?.length) return Boolean(periodForSlot(schedule,slot));
  return kind !== 'external' || !schedule.startAt || slot+':00' >= schedule.startAt;
}

function nextDay(date) {
  return new Date(Date.parse(date+'T00:00:00Z')+86400_000).toISOString().slice(0,10);
}

export function nextScheduleSlot(schedule,slot,kind) {
  if (!schedule.enabled || !schedule.hours.length) return null;
  const periods=schedule.testPeriods?.length ? schedule.testPeriods : [null];
  const hours=[...schedule.hours].sort((a,b)=>(a || 24)-(b || 24));
  const cutoff=!schedule.testPeriods?.length && kind==='external' ? schedule.startAt : '';
  const earliest=reportSlot(cutoff && cutoff.slice(0,13)>slot ? cutoff.slice(0,13) : slot).date;
  for (const period of periods) {
    const first=period && period.startDate>earliest ? period.startDate : earliest;
    // At most the first eligible business date can have all its selected hours in the past.
    for (const date of [first,nextDay(first)]) {
      if (period && date>period.endDate) break;
      for (const hour of hours) {
        const candidate=hour ? date+'T'+String(hour).padStart(2,'0') : nextDay(date)+'T00';
        if (candidate>slot && canScheduleSlot(schedule,candidate,kind)) return candidate+':00';
      }
    }
  }
  return null;
}

export function hourlyScheduleStatus(schedule,kind,{hasReport,canPush,now=new Date()}) {
  const slot=beijingSlot(now);
  const periods=schedule.testPeriods ?? [];
  const period=periodForSlot(schedule,slot);
  const upcoming=periods.find(item=>item.startDate>reportSlot(slot).date);
  const cycle=!supportsTestPeriods(kind) ? '' : period
    ? '周期已生效 · '+(period.name ? period.name+' · ' : '')+period.startDate+' 至 '+period.endDate
    : !periods.length ? '未配置测试周期' : upcoming
      ? '当前不在测试周期内 · 下期 '+(upcoming.name ? upcoming.name+' · ' : '')+upcoming.startDate
      : '测试周期已全部结束';
  const nextSendAt=hasReport && canPush ? nextScheduleSlot(schedule,slot,kind) : null;
  const state=!schedule.enabled ? '定时推送已关闭' : !hasReport ? '等待配置报表'
    : !canPush ? '等待配置企业微信机器人'
      : periods.length && !period ? (upcoming ? '等待进入测试周期' : '周期结束，停止推送')
        : nextSendAt ? '定时推送已开启' : '本周期后续没有已选推送整点';
  return {cycle,state,nextSendAt,cyclePeriod:period ?? upcoming ?? null,cycleActive:Boolean(period)};
}

export function requirePeriod(schedule,slot,push) {
  if (!schedule.testPeriods?.length) return undefined;
  const period = periodForSlot(schedule,slot);
  if (!period) throw new Error('当前播报日期不在已配置的测试周期内');
  if (push && !schedule.hours.includes(reportSlot(slot).hour)) {
    throw new Error('当前小时不在已配置的发送时点内');
  }
  return period;
}

export function periodDirectory(root,period) {
  return period ? path.join(root,'periods',period.startDate) : root;
}
