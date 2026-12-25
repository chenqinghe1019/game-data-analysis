"""Local dashboard bridge. Never return conversation IDs or raw CLI responses."""
from report import LOCAL,HERE,compute,table,DS,draw,dt,json,sys,os,subprocess,DAY
from publish import call,check,weekly_message,default_link
import hashlib
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
cfgpath=LOCAL/'approved.json'
cfg=json.loads(cfgpath.read_text(encoding='utf-8-sig'))
def sessions():
    return [s for s in call('message aibot sessions list')['sessions'] if s['chat_type'] in ('single','group')]
def key(s):
    return hashlib.sha256(s['chat_id'].encode()).hexdigest()[:24]
def preview():
    for scope in sorted((LOCAL/'runs').glob('????-??-??/*/scope.json'),reverse=True):
        out=scope.parent
        if not (out/'核对.csv').exists() or json.loads(scope.read_text(encoding='utf8'))!=cfg['scope']:continue
        end=dt.date.fromisoformat(out.parent.name)
        weeks,daily=compute(out/'source.csv',end)
        msg=weekly_message(end,table(end,weeks,daily),cfg['url'],cfg)
        if not (out/'dashboard.png').exists():
            temp=out/f'dashboard-{os.getpid()}.png'
            draw(temp,end,DS,weeks,daily,'全渠道 · 预览')
            temp.replace(out/'dashboard.png')
        return dict(date=str(end),run=out.name,text=msg.split('[查看')[0].strip().replace('**',''))
def action():
    op=sys.argv[1]
    if op=='status':
        return dict(caption=cfg.get('caption','【下方了】全渠道 LTV 增长日报'),weeks=cfg.get('weeks',3),group=cfg['group'] if cfg.get('chat_id') else cfg['group']+'（待机器人识别，暂停发送）',doc=default_link(cfg['url']),source=cfg['scope']['url'],preview=preview())
    if op=='targets':
        return [dict(key=key(s),name=s['chat_name'],type=s['chat_type'],active=s['chat_id']==cfg['chat_id']) for s in sessions()]
    if op=='template':
        import re
        caption=sys.argv[2].strip()
        weeks=int(sys.argv[3])
        check(weeks in (2,3,4,5) and re.fullmatch(r'[\w 【】·（）()—-]{1,36}',caption),'标题或周数无效')
        cfg.update(caption=caption,weeks=weeks)
        tmp=cfgpath.with_suffix('.next')
        tmp.write_text(json.dumps(cfg,ensure_ascii=False),encoding='utf8')
        tmp.replace(cfgpath)
        return dict(ok=True)
    if op=='target':
        s,=[s for s in sessions() if key(s)==sys.argv[2]]
        cfg.update(group=s['chat_name'],chat_id=s['chat_id'],chat_type=s['chat_type'])
        tmp=cfgpath.with_suffix('.next')
        tmp.write_text(json.dumps(cfg,ensure_ascii=False),encoding='utf8')
        tmp.replace(cfgpath)
        return dict(group=cfg['group'])
    if op=='test':
        me,=[s for s in sessions() if s['chat_type']=='single' and s['chat_name']=='王斌']
        p=preview()
        image=LOCAL/'runs'/p['date']/p['run']/'dashboard.png'
        media=call('media upload',type='image',file_path=str(image))
        for kind,data in [('markdown',dict(content='【调试】'+p['text']+'\n[查看倍率]('+default_link(cfg['url'])+')')),('image',dict(media_id=media['media_id']))]:
            check(call('message aibot send',chat_id=me['chat_id'],msg_type=kind,**{kind:data}).get('success') is True,'回执异常')
        return dict(ok=True)
    raise ValueError('未知动作')
print(json.dumps(action(),ensure_ascii=False))
