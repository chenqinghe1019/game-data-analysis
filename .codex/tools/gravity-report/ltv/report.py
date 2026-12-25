"""Offline by default. No user browser or model calls."""
import csv,datetime as dt,sys,os,json,subprocess,argparse,hashlib
from decimal import Decimal as D, ROUND_HALF_UP
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
LOCAL=ROOT/'output'/'ltv-preview'
sys.path.insert(0,str(LOCAL/'lib'))
from render import draw
DS=[1,2,3,4,5,6,7,14,30,45,60]
DAY=dt.timedelta(days=1)
def need(ok,why):
    if not ok: raise ValueError(why)

def compute(source,end):
    monday=end-DAY*end.weekday()
    start=monday-77*DAY
    data={}
    with source.open(encoding='utf-8-sig',newline='') as f:
        reader=csv.DictReader(f)
        fields=reader.fieldnames or []
        need(len(fields)==len(set(fields)) and fields[:2]==['新增日期','新增'] and all('LTV'+str(d) in fields for d in DS),'日期、新增或生命周期列有误')
        for r in reader:
            t=dt.date.fromisoformat(r['新增日期'])
            if not start<=t<=end:continue
            need(t not in data,'重复日期 '+str(t))
            n=int(r['新增'].replace(',',''))
            need(n>0,'无有效新增 '+str(t))
            values=[]
            for d in DS:
                if t+(d-1)*DAY>end:
                    values.append(None)
                    continue
                v=D(r['LTV'+str(d)].strip().replace(',',''))
                need(v.is_finite() and v>=(values[-1] if values else 0),f'{t} D{d} 累计值异常')
                values.append(v)
            data[t]=n,values
    def row(t,k):
        last=t+(k-1)*DAY
        days=[t+i*DAY for i in range(k)]
        for z in days:need(z in data,'缺少新增日期 '+str(z))
        n=sum(data[z][0] for z in days)
        vals=[sum(data[z][0]*data[z][1][j] for z in days)/n if last+(d-1)*DAY<=end else None for j,d in enumerate(DS)]
        label=t.strftime('%m/%d')+(' – '+last.strftime('%m/%d') if k>1 else '  周'+'一二三四五六日'[t.weekday()])
        return label,n,vals
    return [row(monday-i*7*DAY,7 if i else end.weekday()+1) for i in range(12)],[row(end-i*DAY,1) for i in range(7)]

def table(end,weeks,daily):
    rows=[]
    for mult in (False,True):
        for title,seq in [('新增周',weeks),('新增日',daily)]:
            rows.append([str(end),title+('倍率' if mult else '绝对值'),'新增人数',*['D'+str(d) for d in DS]])
            for label,n,vs in seq:
                rows.append([str(end),label,n,*[None if x is None or mult and not vs[0] else float((x/vs[0] if mult else x).quantize(D('.01'),rounding=ROUND_HALF_UP)) for x in vs]])
    return rows

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--csv',type=Path)
    p.add_argument('--fetch',action='store_true')
    p.add_argument('--date',type=dt.date.fromisoformat)
    p.add_argument('--publish',action='store_true')
    p.add_argument('--send',action='store_true')
    a=p.parse_args()
    yesterday=dt.datetime.now(dt.timezone(dt.timedelta(hours=8))).date()-DAY
    end=a.date or yesterday
    need(end<=yesterday and bool(a.csv)!=a.fetch,'选择一个来源，截止日不得晚于昨日')
    need(not a.send or a.publish,'发送前必须先写入并回读')
    need(not a.publish or a.fetch and end==yesterday,'本地文件及历史回放禁止发布')
    out=LOCAL/'runs'/str(end)/dt.datetime.now().strftime('%H%M%S%f')
    out.mkdir(parents=True)
    print(out,flush=True)
    source=out/'source.csv'
    if a.fetch:
        import msvcrt
        lock=(LOCAL/'fetch.lock').open('a+b')
        lock.seek(0)
        try:msvcrt.locking(lock.fileno(),msvcrt.LK_NBLCK,1)
        except OSError:raise RuntimeError('日报正在取数或发布，请稍后再试')
        subprocess.run(['node',HERE/'fetch.mjs',out],check=True,timeout=360)
    else:source.write_bytes(a.csv.read_bytes())
    weeks,daily=compute(source,end)
    rows=table(end,weeks,daily)
    with (out/'核对.csv').open('w',encoding='utf-8-sig',newline='') as f:csv.writer(f).writerows(rows)
    draw(out/'日报.png',end,DS,weeks,daily,'全渠道 · 日报' if a.publish else '待核验 · 禁止转发')
    print('source SHA256',hashlib.sha256(source.read_bytes()).hexdigest())
    if a.publish:
        from publish import deliver
        deliver(LOCAL,out,end,rows,a.send)
if __name__=='__main__':main()
