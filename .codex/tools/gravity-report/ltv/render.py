from decimal import getcontext,ROUND_HALF_UP
from functools import lru_cache
from PIL import Image,ImageDraw,ImageFont

def draw(target,end,ds,weeks,daily,badge):
 getcontext().rounding=ROUND_HALF_UP
 W=1520
 im=Image.new('RGB',(W,2600),'white')
 g=ImageDraw.Draw(im)
 navy='#12345A';blue='#2061A1';teal='#087469';gray='#526983'
 @lru_cache(None)
 def font(s,b):return ImageFont.truetype('C:/Windows/Fonts/msyh'+('bd' if b else '')+'.ttc',s)
 def box(x,y,w,h,c):g.rectangle((x,y,x+w-1,y+h-1),fill=c)
 def txt(x,y,v,s=24,c=navy,b=False,align='mm'):
  g.text((x,y),v,font=font(s,b),fill=c,anchor=align)
 box(0,0,W,110,navy)
 txt(30,54,'下方了   /   全渠道 LTV 增长日报' if badge.startswith('全渠道') else 'LTV 增长日报   /   来源待核验',41,'white',True,'lm')
 box(782,28,260,54,'#FFE6B3')
 txt(912,54,badge,24,'#814500',True)
 txt(W-30,54,f'数据截至  {end:%Y/%m/%d}',29,'white',True,'rm')
 widths=[198,132]+[104]*11
 y=130
 for part in range(2):
  txt(24,y+26,['01    LTV 绝对值（元 / 人）','02    LTV 倍率（倍）'][part],32,navy,True,'lm')
  txt(W-24,y+26,['按新增自然周汇总    /    浅蓝为本周，浅绿为最近 7 天','倍率 = 当日累计 LTV ÷ D1    |    同列蓝色越深，倍率越高'][part],24,gray,False,'rm')
  y+=68
  def line(items,style):
   nonlocal y
   x=23
   for j,(w,v) in enumerate(zip(widths,items)):
    key=j in (8,10,12)
    bg=[blue,'#DCEEFF','#FFFFFF','#F3F7FC','#EFFAF7','#E0F5F0'][style]
    if style==0 and key:bg=navy
    if style and v=='–':bg='#F3F5F8'
    fg='white' if not style else '#A3B1C0' if v=='–' else teal if key else navy
    if part and style and j in scales and v!='–':
     ratio=float(v)/float(scales[j])-1
     level=max(0,min(1,.5+ratio/.16))
     bg=tuple(round(l+(h-l)*level) for l,h in zip((246,250,255),(92,166,230)))
     fg='#092948'
    box(x,y,w,48,'#8B9BAD')
    box(x+1,y+1,w-1,47,bg)
    txt(x+w/2,y+23,v,23 if j==0 else 24,fg,style<=1 or key)
    x+=w
   box(x,y,1,48,'#8B9BAD')
   y+=48
  for seq,title in [(weeks,'新增周'),(daily,'新增日')]:
   scales={}
   for idx in range(1,len(ds)):
    from statistics import median
    values=[round(a[idx]/a[0],2) for _,_,a in weeks if a[idx]!=None and a[0]]
    if len(values)>1 and median(values)>0:
     scales[idx+2]=median(values)
   line([title,'新增人数']+['D'+str(d) for d in ds],0)
   for i,(label,n,vs) in enumerate(seq):
    line([label,f'{n:,}']+['–' if v is None or (part and not vs[0]) else f'{v/(vs[0] if part else 1):.2f}' for v in vs],4+i%2 if seq is daily else 2+i%2 if i else 1)
   box(23,y,1475,1,'#8B9BAD')
   y+=10
  y+=10
 txt(24,y+20,'周一至周日，本周统计至昨日。整批满 N 天后显示 DN，未满或分母为零时显示短横线。',24,gray,False,'lm')
 txt(24,y+62,'周、日共用色阶，按各列周倍率中位数计算偏差。',23,gray,False,'lm')
 for i,v in enumerate(['≤ −8%','−4%','中位数','+4%','≥ +8%']):
  x=805+i*139
  box(x,y+40,137,46,tuple(round(l+(h-l)*i/4) for l,h in zip((246,250,255),(92,166,230))))
  txt(x+68,y+62,v,22,navy,True)
 im=im.crop((0,0,W,y+104))
 im.save(target)
