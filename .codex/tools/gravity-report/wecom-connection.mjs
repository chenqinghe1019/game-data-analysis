import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
import {readFile} from 'node:fs/promises';
import path from 'node:path';

const execute = promisify(execFile);
async function run(node, cli, args) {
  const {stdout} = await execute(node,[cli,...args],{windowsHide:true,timeout:35_000,maxBuffer:1024*1024});
  return stdout;
}

// Return only selected status fields. CLI output can contain authorization secrets.
export async function checkWecomConnection(configFile,{invoke=run}={}) {
  const result={checkedAt:new Date().toISOString(),cli:'unknown',authorization:'unknown',document:'unchecked'};
  let config={};
  const directory=path.dirname(configFile);
  try {
    config=JSON.parse(await readFile(path.join(directory,'wecom-doc-sync.json'),'utf8'));
    if(!config || typeof config!=='object' || Array.isArray(config)) throw new Error();
  }
  catch(error) { if(error.code!=='ENOENT') return {...result,message:'文档同步配置无法读取，请检查本机配置文件'}; }
  result.syncEnabled=config.enabled===true;
  try {
    const status=JSON.parse(await readFile(path.join(directory,'wecom-doc-sync/status.json'),'utf8'));
    result.lastSync={
      missingRow:status.state==='pending' && typeof status.error==='string' && status.error.startsWith('当前小时没有预置行'),
      state:['success','pending','planned'].includes(status.state)?status.state:'unknown',
      at:typeof status.at==='string' && Number.isFinite(Date.parse(status.at))?new Date(status.at).toISOString():null};
  } catch { /* No completed sync is also a valid state. */ }
  const cli=config.cli || path.join(process.env.LOCALAPPDATA || '', 'GravityWeComReport/wecom-cli/node_modules/@wecom/cli/bin/wecom.js');
  const node=config.node || process.execPath;
  try {
    const version=await invoke(node,cli,['--version']);
    result.cli='available';
    result.version=version.match(/\b\d+\.\d+\.\d+(?:-[\w.-]+)?\b/)?.[0] || 'unknown';
  } catch { return {...result,cli:'unavailable',message:'无法启动 wecom-cli，请检查本机安装及运行路径'}; }
  try {
    const auth=await invoke(node,cli,['auth','show']);
    if(!/^Status:\s*authorized\s*$/im.test(auth)) {
      return {...result,authorization:'required',message:'需要在本机执行 wecom-cli auth init 完成授权后重新检查'};
    }
    result.authorization='authorized';
  } catch { return {...result,message:'授权状态读取失败，请在本机检查 wecom-cli auth show'}; }
  if(!config.docid || !config.sheet) return {...result,document:'unconfigured',message:'CLI 已授权；此项目尚未配置在线表同步目标'};
  try {
    const workbook=JSON.parse(await invoke(node,cli,['sheet','workbook','get','--json',JSON.stringify({docid:config.docid})]));
    if(workbook.error || workbook.errcode) {
      return {...result,document:'failed',message:'目标工作簿读取失败，请检查授权、文档权限和网络'};
    }
    const sheet=workbook.sheets?.find(item=>item.sheet_id===config.sheet && item.name==='分时数据维度');
    if(!sheet) return {...result,document:'mismatch',message:'已连接工作簿，但目标子表名称或编号不匹配'};
    const cells=JSON.parse(await invoke(node,cli,['sheet','cells','get','--json',JSON.stringify({
      docid:config.docid,sheet:config.sheet,range:'C18:D18',include:['formula'],
    })]));
    if(cells.error || cells.errcode || cells.truncated || cells.actual_range!=='C18:D18' ||
      !Array.isArray(cells.cells) || cells.cells.length!==1 || !Array.isArray(cells.cells[0]) || cells.cells[0].length!==2) {
      return {...result,document:'failed',message:'目标子表已确认，但表头单元格读取未完成，请检查权限后重试'};
    }
    return {...result,document:'readable',message:'已连接企业微信，目标「分时数据维度」子表可读取'};
  } catch { return {...result,document:'failed',message:'在线表读取失败或超时，请检查权限和网络后重试'}; }
}
