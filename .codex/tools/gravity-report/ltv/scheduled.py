import os,sys,subprocess,time,datetime as dt,json
from pathlib import Path
here=Path(__file__).resolve().parent
os.environ['PATH']=str(Path.home()/'.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin')+os.pathsep+os.environ['PATH']
os.environ['PYTHONUTF8']='1'
from report import LOCAL
from publish import call,check
def scheduled():
    now=dt.datetime.now(dt.timezone(dt.timedelta(hours=8)))
    end=str(now.date()-dt.timedelta(days=1))
    cfg=json.loads((LOCAL/'approved.json').read_text(encoding='utf8'))
    if cfg.get('group') and not cfg.get('chat_id') and cfg.get('chat_type')=='group':
        matches=[s for s in call('message aibot sessions list')['sessions']
                 if s['chat_type']=='group' and s['chat_name']==cfg['group']]
        check(len(matches)==1,'接收群未唯一匹配，本次不发送')
        path=LOCAL/'approved.json'
        check(json.loads(path.read_text(encoding='utf-8-sig'))==cfg,'接收设置已变动')
        cfg['chat_id']=matches[0]['chat_id']
        tmp=path.with_suffix('.resolve')
        tmp.write_text(json.dumps(cfg,ensure_ascii=False),encoding='utf8')
        tmp.replace(path)
    check(cfg.get('group') and cfg['chat_id'],'群配置错误')
    if '--check' in sys.argv:
        sessions=call('message aibot sessions list')['sessions']
        check(any(x['chat_type']==cfg.get('chat_type','group') and x['chat_name']==cfg['group'] and x['chat_id']==cfg['chat_id'] for x in sessions),'群未核实')
        print('OK',cfg['group'])
        return
    # Windows Task Scheduler owns the daily trigger time.
    state=LOCAL/'journal'/end
    with (LOCAL/('schedule-'+end+'.log')).open('a',encoding='utf8') as log:
        for delay in (0,90,180,300):
            if delay:time.sleep(delay)
            if all((state/k).exists() and (state/k).read_text()=='ok' for k in ['text','image']):return
            if state.exists() and any(f.read_text()=='pending' for f in state.iterdir() if f.is_file()):break
            print(dt.datetime.now().isoformat(),file=log,flush=True)
            result=subprocess.run([sys.executable,'-u',str(here/'report.py'),'--date',end,'--fetch','--publish','--send'],stdout=log,stderr=subprocess.STDOUT,cwd=here)
            if result.returncode==0:
                print('sent text + image',file=log)
                return
    raise RuntimeError('未确认两条回执，请核对日志')
if __name__=='__main__':scheduled()
