"""Write only new snapshot ranges. Ambiguous operations require reconciliation."""
import os,json,subprocess,hashlib
from pathlib import Path
CLI=Path(os.environ['LOCALAPPDATA'])/'GravityWeComReport/wecom-cli/node_modules/@wecom/cli/bin/wecom.js'
def check(ok,msg):
    if not ok:raise RuntimeError(msg)
def call(cmd,**kw):
    args=['node',str(CLI),*cmd.split(),'--json',json.dumps(kw,ensure_ascii=False,separators=(',',':'))]
    if cmd=='media upload':
        args=['node',str(CLI),'media','upload','--type','image','--file-path',kw['file_path']]
    r=subprocess.run(args,capture_output=True,timeout=90,cwd=Path(kw['file_path']).parent if cmd=='media upload' else None)
    check(r.returncode==0,cmd+' 失败，请核对回执')
    result=json.loads(r.stdout)
    check(not result.get('errcode') and not result.get('error'),cmd+' 错误')
    return result
def default_link(url):
    from urllib.parse import urlsplit,urlunsplit,parse_qsl,urlencode
    parts=urlsplit(url)
    q=dict(parse_qsl(parts.query))
    q.update(tab="000003",version="5.0.16.6016",platform="win")
    return urlunsplit(parts._replace(query=urlencode(q)))

def weekly_message(end,rows,url,options=None):
    options=options or {}
    weeks=options.get('weeks',3)
    caption=options.get('caption','【下方了】全渠道 LTV 增长日报')
    check(weeks in (2,3,4,5) and 1<=len(caption)<=36,'播报文案配置错误')
    header=rows[0]
    start=rows.index(next(r for r in rows if r[1]=='新增周倍率'))
    pairs=[(row,rows[start+i]) for i,row in enumerate(rows[1:13],1)
           if row[header.index('D5')] is not None][:weeks]
    check(len(pairs)==weeks,'缺少三周成熟数据')
    days=[d for d in ('D1','D3','D5','D7') if all(a[header.index(d)] is not None for a,b in pairs)]
    blocks=[f'**{caption}**\n截至 {end:%Y年%m月%d日} · 最近{"二三四五"[weeks-2]}个已满 D5 的新增周']
    for a,b in pairs:
        check(a[1]==b[1],'倍率与新增周错位')
        lines=[f'**{a[1]} 新增用户**']
        for day in days:
            j=header.index(day)
            line=f'{day}　{a[j]:.2f} 元'
            if day!='D1':
                line+='｜'+(f'{b[j]:.2f} 倍' if b[j] is not None else '倍率不可算')
            lines.append(line)
        blocks.append('\n'.join(lines))
    return '\n\n'.join(blocks+[f'[查看完整数据明细]({default_link(url)})'])

def deliver(local,out,end,rows,send):
    cfg=json.loads((local/'approved.json').read_text(encoding='utf-8-sig'))
    url=json.loads((local/'receipt.json').read_text(encoding='utf-8-sig'))['url']
    scope=json.loads((out/'scope.json').read_text(encoding='utf8'))
    check(scope==cfg['scope'] and (scope['inputs'] or scope['filters'].strip() not in ('','查询')),'未核定筛选')
    check(url.startswith('https://doc.weixin.qq.com/sheet/') and cfg['url']==url,'目标表格不符')
    check(not send or cfg.get('chat_id'),'缺少会话')
    state=local/'journal'/str(end)
    state.mkdir(parents=True,exist_ok=True)
    def once(name,fn):
        marker=state/name
        if marker.exists():
            check(marker.read_text()=='ok',name+' 回执待核对，禁止重复操作')
            return
        with marker.open('x') as f:f.write('pending')
        fn()
        marker.write_text('ok')
    digest=hashlib.sha256(json.dumps([rows,url,cfg.get('chat_id')]).encode()).hexdigest()
    key=state/'digest'
    if not key.exists():
        with key.open('x') as f:f.write(digest)
    check(key.read_text()==digest,'同日数据或接收目标变化，停止')
    title=f'日报归档-{end:%Y-%m}'
    def lookup():
        sheets=call('sheet get',docid=url)['sheets']
        return next((s['sheet_id'] for s in sheets if s['title']==title),None)
    sid=lookup()
    if not sid:
        once('create',lambda:call('sheet subsheets add',docid=url,sheet=dict(title=title,row_count=31*42,column_count=14)))
        sid=lookup()
    check(sid,'缺少归档表')
    base=(end.day-1)*42+1
    for pos in range(0,42,14):
        batch=rows[pos:pos+14]
        area=f'A{base+pos}:N{base+pos+13}'
        def write():
            call('sheet cells batchset',docid=url,sheet=sid,range=f'A{base+pos}',allow_overwrite=False,
                 cells=[[dict(value=v if v is not None else "–") for v in row] for row in batch])
        once('write'+str(pos),write)
        result=call('sheet cells get',docid=url,sheet=sid,range=area)
        check(result.get('actual_range')==area and not result.get('truncated') and not result.get('not_viewable_cells'),'回读不完整')
        cells=result['cells']
        actual=[[None if (v.get('value') if isinstance(v,dict) else v) in ('','–') else (v.get('value') if isinstance(v,dict) else v) for v in row]+[None]*(14-len(row)) for row in cells]
        check(actual==batch,'回读差异 '+area)
    if cfg.get('group'):
        from front import refresh
        refresh(url,out,end,rows)
    if not send:return
    def push(kind,data):
        r=call('message aibot send',chat_id=cfg['chat_id'],msg_type=kind,**{kind:data})
        check(r.get('success') is True,'推送结果不明')
    once('text',lambda:push('markdown',dict(content=weekly_message(end,rows,url,cfg))))
    def picture():
        r=call('media upload',type='image',file_path=str(out/'日报.png'))
        push('image',dict(media_id=r['media_id']))
    once('image',picture)
