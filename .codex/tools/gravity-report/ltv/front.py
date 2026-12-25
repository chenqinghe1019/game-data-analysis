from statistics import median
from publish import call,check
from report import DS,compute

def refresh(url,out,end,rows,dry=False):
 weeks,daily=compute(out/'source.csv',end)
 sheets={s['sheet_id']:s['title'] for s in call('sheet get',docid=url)['sheets']}
 check(sheets.get('000003')=='LTV倍率' and sheets.get('000002')=='LTV绝对值' and sheets.get('000001')=='数据说明','目标子表变化')
 def write(s,k,cells):
  call('sheet cells batchset',docid=url,sheet=s,range='A'+str(k),allow_overwrite=True,cells=cells,dry_run=dry)
 def cell(x,bg='F1F6FC',fg='153557',bold=False,fmt=None,align='center',size=11):
  style=dict(bg_color='FF'+bg,font_color='FF'+fg,bold=bold,horizontal_align=align,vertical_align='center',font_size=size)
  if fmt:style['number_format']=fmt
  return dict(style=style,**(dict(formula=x) if str(x).startswith('=') else dict(value=x)))
 def head(x,day=False):return cell(x,'096C70' if day else '215A91','FFFFFF',True)
 def title(x):return cell(x,'12365B','FFFFFF',True,size=14)
 for s in ['000002','000003']:
  mul=s=='000003'
  write(s,1,[[title('下方了    /    全渠道 LTV '+('增长倍率（倍）    ·    同列蓝色越深，倍率越高' if mul else '累计绝对值（元 / 人）    ·    按新增人数加权')+'     |     截至 '+end.strftime('%Y.%m.%d'))]])
  grid=[]
  for t,seq in [('新增周',weeks),('新增日',daily)]:
   d=seq is daily
   grid.append([head(x,d) for x in [t,'新增人数',*['D'+str(n) for n in DS]]])
   for i,(label,n,v) in enumerate(seq):
    k=len(grid)+2
    bg=('E2F6F2' if d else 'E7F1FC') if i%2==0 else 'FFFFFF'
    line=[cell(label,bg,bold=i==0),cell(n,bg,fmt='#,##0')]
    for j,x in enumerate(v):
     if x is None or (mul and not v[0]):line.append(cell('','F3F6F9'));continue
     fill=bg
     if mul and j:
      med=median(float(a[j]/a[0]) for _,_,a in weeks if a[j] is not None and a[0])
      f=max(0,min(1,.5+(float(x/v[0])/med-1)/.16))
      fill=''.join(f'{round(a+(b-a)*f):02X}' for a,b in zip((246,250,255),(95,172,232)))
     elif not mul and j in [6,8,10]:fill='CDEEE8'
     value=f"""=IFERROR('LTV绝对值'!{chr(67+j)}{k}/'LTV绝对值'!$C{k},"")""" if mul else float(x)
     line.append(cell(value,fill,bold=j in [6,8,10],fmt='0.00'))
    grid.append(line)
  for k in range(0,len(grid),3):write(s,k+2,grid[k:k+3])

  if not dry:
   result=call('sheet cells get',docid=url,sheet=s,range='A1:M22')
   check(not result.get('truncated') and not result.get('not_viewable_cells') and len(result['cells'])==22,'首页回读不全')
   for i,line in enumerate(result['cells'][1:]):
    actual=[c.get('value') if isinstance(c,dict) else c for c in line]
    actual+=[None]*(13-len(actual))
    expected=rows[i+(21 if mul else 0)][1:]
    if i in (0,13):continue
    for v,w in zip(actual,expected):
     if w is None and v in (None,''):continue
     if isinstance(w,float) and isinstance(v,(int,float)) and abs(w-v)<=0.00500001:continue
     check(w==v,f'首页回读不符 {s} 第{i+2}行')
 call('sheet cells batchset',docid=url,sheet='000001',range='B2',allow_overwrite=True,dry_run=dry,cells=[[dict(value=f'{end:%Y 年 %m 月 %d 日}    ·    激活系统不限    ·    12 个自然周及最近 7 个新增日')]])
