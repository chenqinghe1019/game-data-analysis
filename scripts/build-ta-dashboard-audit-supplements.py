#!/usr/bin/env python3
"""Render read-only UI evidence; never connect to TA or execute SQL."""
import argparse
import json
import re
import shutil
from pathlib import Path

PROJECTS = {41: ('xiafangle', '下方了'), 51: ('bietuiwodeta', '别推我的塔'), 44: ('wanyue', '弯月勇者')}


def cell(v):
    return str(v or '未观察到').replace('|', '\\|').replace('\n', '<br>')


def build(root, inputs):
    for pid, (slug, name) in PROJECTS.items():
        base = root / 'knowledge/projects' / slug / 'dashboard-audit/2026-11-30'
        source = base / 'source'
        if inputs:
            for kind in ['metrics', 'properties', 'tags']:
                src = inputs / f'{pid}-{kind}'
                if src.exists():
                    shutil.copytree(src, source / kind, dirs_exist_ok=True)
            for kind in ['metric-links.json', 'metrics-catalog.txt']:
                src = inputs / f'{pid}-{kind}'
                if src.exists():
                    shutil.copyfile(src, source / kind)
        stale = source / 'tags/rclass_level_role-metadata.txt'
        if stale.exists():
            s = stale.read_text(encoding='utf8')
            s = s.replace('查看配置点击未展示规则，表达式本轮未获取。', '后续已展开配置，详见同目录 rclass_level_role-rules.json。')
            stale.write_text(s, encoding='utf8')
        ui = json.loads((source / 'ui-board-filters.json').read_text(encoding='utf8'))
        native = json.loads((source / 'native-export.json').read_text(encoding='utf8'))
        lines = [f'# {name}：空间与看板筛选核查', '', '采集日期：2026-11-30（UTC+8）。仅记录当前账号可见配置；未改动条件、未重新计算验证作用范围。', '',
                 '## 如何合并解读', '',
                 '- 空间页面条件：原生导出的 `sharedSpaces[].filter`，完整原文见下表与源文件。',
                 '- 看板全局默认：下表为页面直接可见文本。仅在出现“全局默认筛选”及“取消默认”时记录为默认；空值表示本次未观察到，不能推导为任意账号均无条件。',
                 '- 看板探索输入：`businessFilter` 与下表页面输入分别保留。`不限`、空选择与 `lackValue=true` 不能擅自翻译成某个业务范围。',
                 '- 报表内部：SQL 中显式 WHERE、动态参数宏，或原生 `openQuery` 的事件/全局/自定义筛选。应与上述两层分别核对；本轮未捕获最终提交查询，不能宣称空间条件已自动进入每一个SQL分支。',
                 '- 页面标题先于筛选加载：有报表页面等任一预期报表链接出现后再读取DOM；没有可见报表链接的页面保留加载不确定性。', '',
                 '## 空间页面筛选（原生原文）', '']
        for space in native.get('sharedSpaces', []):
            lines += [f"### {space['spaceName']}", '', '```json', json.dumps(space.get('filter'), ensure_ascii=False, indent=2), '```', '']
        lines += ['## 全部可见看板的页面筛选', '', '| 看板 | 全局默认原文 | 探索项和当前显示值 | 加载证据 |', '|---|---|---|---|']
        for item in ui:
            lines.append(f"| [{cell(item['name'])}]({item['url']}) | {cell(item['globalDefault'])} | {cell(item['pageFilters'])} | {cell(item.get('readiness', '早期读取，待复核'))} |")
        errors = [(u['name'], e) for u in ui for e in u.get('visibleConfigurationErrors', [])]
        lines += ['', '## 页面异常及覆盖边界', '', f"- 可见看板 {len(ui)} 张；观察到明确全局默认 {sum(bool(u['globalDefault']) for u in ui)} 张。", '- 无报表卡片可作等待依据的页面：' + '、'.join(u['name'] for u in ui if 'unverified' in u.get('readiness', '')) if any('unverified' in u.get('readiness', '') for u in ui) else '- 所有页面均观察到预期报表链接。']
        for name_, error in sorted(set(errors)):
            lines.append(f'- {name_}：{error}')
        lines += ['- 错误仅为浏览时已显示的配置提示；未等待所有结果或逐报排除所有运行错误。', '- 权限仅限当前账号可见范围；未审计全部成员权限、隐藏资产、已删除资产或其他账号私人资产。', '', '[逐页证据](source/ui-board-filters.json) · [完整空间配置](source/native-export.json) · [可见个人文件夹](source/private-folders.json)', '']
        (base / 'FILTERS.md').write_text('\n'.join(lines), encoding='utf8')
        lines = [f'# {name}：指标与依赖定义', '', '采集日期：2026-11-30。下面只列本轮直接读到的元数据定义，完整报表快照仍以各报告 JSON 为准。未通过定义页反推未显示的额外限制。', '', '## 公共指标', '']
        metrics = sorted((source / 'metrics').glob('*.txt')) if (source / 'metrics').exists() else []
        if metrics:
            lines += ['| 指标 | 当前定义页计算方式 |', '|---|---|']
            for f in metrics:
                txt = f.read_text(encoding='utf8')
                rule = txt.split('计算方式')[-1]
                lines.append(f'| [{f.stem}](source/metrics/{f.name}) | {cell(rule)} |')
        else:
            lines += ['当前项目44公共指标目录显示“暂无数据”；导出报表仍含 activeusers/payusers/pay_rate/arpu/arppu 的嵌入指标配置。不能据此宣称当前可正常引用，也不能因外层 `analysis=TOTAL_TIMES` 否定其内部 `TRIG_USER_NUM`。', '', '[目录现场](source/metrics-catalog.txt)']
        lines += ['', '## 虚拟事件属性', '', '| 名称 | 直接读取的表达式 |', '|---|---|']
        valid = set()
        for f in sorted((source / 'properties').glob('*.txt')):
            if '-not-found' in f.stem:
                continue
            txt = f.read_text(encoding='utf8')
            rule = txt.split('tabpanel "属性规则":')[-1].strip()
            lines.append(f'| [#vp@{f.stem}](source/properties/{f.name}) | {cell(rule)} |')
            valid.add(f.stem)
        unavailable = [f.stem for f in sorted((source / 'properties').glob('*.txt')) if '-not-found' not in f.stem and '• 不可用' in f.read_text(encoding='utf8')]
        lines += ['', '定义页显示的实时可用状态为“不可用”的属性：' + ('、'.join('`#vp@'+n+'`' for n in unavailable) or '无') + '。这是实时模式的元数据状态；页面同时可能显示已连接、数据正常，不能据此判定普通离线查询全部失效。取得表达式不代表已验收执行。']
        refs = sorted({v.split('@@')[0] for v in re.findall(r'#vp@([\w@]+)', json.dumps(native, ensure_ascii=False))})
        unresolved = sorted(set(refs) - valid)
        lines += ['', '## 标签及解读注意事项', '']
        if pid == 41:
            lines += ['- `rclass_level_role` 显示名“首日付费分层（创角）”，分析主体“用户”，并非当前累计充值。每日00:00更新，保留历史版本。按先高后低的条件优先匹配；窗口2025/12/01至今日，付费金额（元）总和与事件创角日龄=0共同约束付费档，阈值>1000/500/300/100/30/6/0。免费档是窗口内做过登录登出次数>0且未先匹配付费档，不能称所有注册用户。', '- 金额两个属性 payment_yuan 与 payment_rmb 均按payment/100；不代表每张自写SQL均已换算或排除代币。', '- active_days_create/active_days为创角日龄0起算；create_role_days为1起算；openid_create_days依赖openid首次创建标签，不能混用。', '- 公共指标pay_rate当前显示付费触发用户数/登录登出触发用户数，未显示payusers中payment>0条件；ARPPU分母显示该条件。不要仅凭公共指标名认为筛选完全一致。']
        elif pid == 51:
            lines += ['- `rclass_level_role` 是角色ID的SQL标签，显示名“首日付费分层（创角）”，手动更新；界面最后更新2026-11-18 10:24:48，非每日自动更新。', '- 当前SQL限定2026-11-16起、正式服release、非空角色、事件日期=事件create_role_time日期，至少有Register；同角色当日现金购买且payment>0的payment求和，按0/6/30/100/300/500/1000分档。金额直接为元。它既不是当前累充，也不是战斗发生时累计现金充值。', '- cash_payment_amount只对现金购买且payment>0返回金额；total_payment_rmb则直接取标签total_cash_payment，不能据名称推成事件时累计。has_cash_paid_by_event只比较first_cash_pay_time<=事件时刻。', '- 公共server_cash_pay_rate分子的付费人数及server_cash_arppu分母的付费人数在定义页未显示server_cash_paying_roles中“现金付费金额有值”的限制；有效金额求和会排除非现金，但人数公式仍应单独复核。', '- latest_logout_day_age相对当前北京时间计算；不能用来回溯历史某日流失。server_open_time_local兼容秒/毫秒，保留原表达式边界判定。']
        else:
            lines += ['- `rclass_level_role` 显示名“首日付费分层”，分析主体用户，每天01:00更新并保留历史版本。条件窗口2026/01/01至今日：pay_log充值金额（元）求和，活跃天数（事件-创角）=0；按>1000/500/300/100/30/6/0从高向低匹配。免费档窗口内in_out_log次数>0且未先匹配付费档，非全量新增。', '- 此标签不是战斗时现金累充；外挂伤害6341独立按pay_log成功现金订单重算累充，不能换成该首日标签。', '- 金额属性按payment/100；创角/开服属性包含from_unixtime，不能照抄项目41的时间字段直接date写法。', '- is_first_order严格比较first_pay_time与事件时间；is_first_pay_day比较另一标签tag_20260710_1日期，两者语义和依赖均不同。']
        lines += ['', '## 尚未展开的依赖', '', '- 本轮未获取完整定义或未在事件属性目录命中的虚拟引用：' + ('、'.join('`#vp@'+r+'`' for r in unresolved) or '无导出中直接匹配到的未读虚拟事件属性。'), '- 未完整展开所有用户属性、维度表、虚拟事件、分群和历史标签SQL；例如历史付费/VIP快照、内充分群及版本生效规则，均不能凭字段名推定。', '- 源配置保存了引用名、内嵌指标/过滤及依赖元数据，足够定位，但不等于依赖的当前执行可用性已全部验收。', '', '## 标签证据', '']
        for f in sorted((source / 'tags').glob('*')):
            lines.append(f'- [{f.name}](source/tags/{f.name})')
        (base / 'DEPENDENCIES.md').write_text('\n'.join(lines) + '\n', encoding='utf8')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--input-dir', type=Path)
    args = parser.parse_args()
    build(Path(__file__).resolve().parents[1], args.input_dir)
