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
