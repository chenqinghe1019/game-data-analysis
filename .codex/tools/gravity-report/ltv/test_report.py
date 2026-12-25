import unittest,tempfile,json,datetime as dt,csv
from pathlib import Path
from unittest.mock import patch
from report import D,compute,table,DS,DAY
from publish import deliver

class TestReport(unittest.TestCase):
    def setUp(self):
        d=tempfile.TemporaryDirectory()
        self.addCleanup(d.cleanup)
        self.root=Path(d.name)
        self.end=dt.date(2026,12,23)
        self.src=self.root/'raw.csv'
        with self.src.open('w',newline='',encoding='utf8') as f:
            w=csv.writer(f)
            w.writerow(['新增日期','新增']+['LTV'+str(i) for i in DS])
            for i in range(80):
                w.writerow([self.end-i*DAY,3 if i%2 else 1]+[k+(i%2) for k in DS])
        self.rows=table(self.end,*compute(self.src,self.end))
    def test_weighting(self):
        self.assertEqual(self.rows[1][3:6],[1.6,None,None])
        self.assertEqual(self.rows[24][9],round((4*7+9*8)/(4+9*2),2))
        self.assertEqual(self.rows[-1][9],7)
        self.assertIsNone(self.rows[-1][10])
    def test_message(self):
        from publish import weekly_message
        msg=weekly_message(self.end,self.rows,'https://doc.weixin.qq.com/sheet/test')
        self.assertEqual(msg.count('D5　'),3)
        self.assertNotIn('12/14',msg)
        self.assertEqual(msg.count('D7　'),3)
        self.assertIn('tab=000003',msg)
        custom=weekly_message(self.end,self.rows,'https://doc.weixin.qq.com/sheet/test',{'caption':'增长日报','weeks':4})
        self.assertEqual(custom.count('D5　'),4)
        self.assertTrue(custom.startswith('**增长日报**'))
    def test_gap(self):
        self.src.write_bytes(self.src.read_bytes().splitlines(True)[0]+b''.join(self.src.read_bytes().splitlines(True)[2:]))
        with self.assertRaises(ValueError):compute(self.src,self.end)
    def test_zero(self):
        self.assertIsNone(table(self.end,[('a',1,[D(0),D(1)])],[])[4][4])
    def test_receipt(self):
        p=self.root
        url='https://doc.weixin.qq.com/sheet/test'
        scope={'inputs':['全部']}
        for name,value in [('scope',scope),('receipt',dict(url=url)),('approved',dict(url=url,scope=scope,chat_id='test'))]:
            (p/(name+'.json')).write_text(json.dumps(value))
        sent=[]
        buffers={}
        def api(cmd,**kw):
            if cmd=='sheet get':return dict(sheets=[dict(title='日报归档-2026-12',sheet_id='t')])
            if cmd.endswith('batchset'):
                buffers[kw['range']]=kw['cells']
                return {}
            if cmd.endswith('cells get'):
                area=kw['range']
                return dict(actual_range=area,cells=buffers[area.split(':')[0]])
            if cmd=='media upload':return dict(media_id='test')
            sent.append(kw['msg_type'])
            return dict(success=True)
        with patch('publish.call',api):
            for _ in range(2):deliver(p,p,self.end,self.rows,True)
            self.assertEqual(sent,['markdown','image'])
            self.assertEqual(len(buffers),3)
            (p/'journal'/str(self.end)/'image').write_text('pending')
            with self.assertRaises(RuntimeError):deliver(p,p,self.end,self.rows,True)
            self.assertEqual(len(sent),2)
if __name__=='__main__':unittest.main()
