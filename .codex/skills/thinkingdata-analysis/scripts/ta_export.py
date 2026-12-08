"""Offline TA CSV checks and WeCom plans. Python stdlib; no business network calls."""
import argparse
import csv
import datetime as dt
import hashlib
import json
import sys
from collections import defaultdict
from decimal import Decimal, InvalidOperation
from pathlib import Path

COLS = dict(day='活跃天数（事件-创角）', category='礼包小类_商品ID+昵称',
            name='礼包名', price='礼包价格_商品ID+昵称', uv='付费人数', amount='付费金额')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def load(path):
    return json.loads(Path(path).read_text(encoding='utf-8-sig'))


def save(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def number(text):
    try:
        value = Decimal(str(text).replace(',', '').strip())
    except InvalidOperation as exc:
        raise ValueError(f'Invalid numeric cell: {text!r}') from exc
    require(value.is_finite(), 'Non-finite numeric cell')
    return value


def integer(text):
    value = number(text)
    require(value == value.to_integral_value() and value >= 0, 'Expected nonnegative integer')
    return int(value)


def scalar(value):
    return int(value) if value == value.to_integral_value() else float(value)


def csv_rows(path):
    with Path(path).open(encoding='utf-8-sig', newline='') as file:
        reader = csv.DictReader(file)
        require(reader.fieldnames and len(reader.fieldnames) == len(set(reader.fieldnames)),
                f'Missing or duplicate headers: {path}')
        rows = list(reader)
    require(rows and all(None not in row and None not in row.values() for row in rows),
            f'Empty or ragged CSV: {path}')
    return rows


def items_plan(manifest_path):
    """Validate full exports against independent day totals before filling any missing pair with 0."""
    manifest_path = Path(manifest_path).resolve()
    spec = load(manifest_path)
    require(spec.get('schema_version') == 1, 'Unsupported manifest schema')
    require(type(spec.get('synthetic')) is bool, 'Manifest must explicitly declare synthetic true/false')
    through = dt.date.fromisoformat(spec['through_date'])
    days = spec.get('days')
    require(days == list(range(7)), 'This layout requires explicit creation days 0..6')
    require(spec.get('subject') and spec.get('age_property') and spec.get('source_report'),
            'Record verified subject, age property and source report')
    require(spec.get('channel_property'), 'Record the verified channel property')
    columns = dict(COLS, **spec.get('columns', {}))
    sheets, qa, inputs = [], [], {}

    def read_csv(relative):
        path = (manifest_path.parent / relative).resolve()
        inputs[str(path)] = hashlib.sha256(path.read_bytes()).hexdigest()
        return csv_rows(path)

    for channel in spec['channels']:
        require(channel.get('filter_value') and channel.get('title'), 'Channel identity is required')
        months = channel['months']
        require(len(months) == 2, 'Each sheet must compare exactly two cohorts')
        datasets, totals, keys = [], [], set()
        for month in months:
            start, end = [dt.date.fromisoformat(month[x]) for x in ('cohort_start', 'cohort_end')]
            obs_start, obs_end = [dt.date.fromisoformat(month[x]) for x in ('observation_start', 'observation_end')]
            require(start <= end and obs_start <= start and obs_end >= end + dt.timedelta(days=6),
                    'Observation window must cover the last cohort through creation day 6')
            require(end + dt.timedelta(days=6) <= through,
                    'Last cohort has not completed day 6 by through_date; do not zero-fill immature data')
            require(month.get('label') and month.get('configuration_verified') is True,
                    'Confirm native UI cohort, channel, exclusions, subject and amount branches first')
            total = {}
            for row in read_csv(month['totals']):
                day = integer(row[columns['day']])
                require(day in days and day not in total, 'Duplicate or unexpected total day')
                total[day] = (integer(row[columns['uv']]), number(row[columns['amount']]))
                require(total[day][1] >= 0, 'Negative total amount')
            require(set(total) == set(days), 'Independent totals must cover all 7 days')
            data, sums, records = {}, defaultdict(Decimal), 0
            for source in month['details']:
                for row in read_csv(source):
                    records += 1
                    day = integer(row[columns['day']])
                    key = tuple(row[columns[k]] for k in ('category', 'name', 'price'))
                    require(day in days and (key, day) not in data, 'Duplicate product/day or unexpected day')
                    uv, amount = integer(row[columns['uv']]), number(row[columns['amount']])
                    require(uv <= total[day][0] and amount >= 0, 'Product UV exceeds total or amount is negative')
                    data[key, day] = (uv, amount)
                    sums[day] += amount
                    keys.add(key)
            require(records == month['expected_rows'], 'Export row count differs from native UI count')
            require(all(sums[day] == total[day][1] for day in days),
                    'Product amounts do not reconcile; possible truncated export or different filters')
            datasets.append(data)
            totals.append(total)
            qa.append(dict(channel=channel['filter_value'], cohort=month['label'], records=records,
                           day_uv=[total[d][0] for d in days],
                           day_amount=[str(total[d][1]) for d in days], amounts_reconciled=True))
        ordered = sorted(keys, key=lambda key: (
            -sum(data.get((key, day), (0, Decimal(0)))[1] for data in datasets for day in days), key))
        rows = [
            ['礼包小类', '礼包名', '源报表礼包价格', months[0]['label']] + [''] * 13 + [months[1]['label']] + [''] * 13,
            ['', '', ''] + (['去重付费角色数'] + [''] * 6 + ['总付费金额（含代币）'] + [''] * 6) * 2,
            ['', '', ''] + days * 4,
            ['当日汇总（人数独立去重）', '', ''] +
            [scalar(Decimal(total[day][metric])) for total in totals for metric in (0, 1) for day in days],
        ]
        displayed = set()
        for key in ordered:
            # Preserve source text; missing labels are distinguished from a literal '未匹配'.
            labels = list(key)
            visible = tuple(labels)
            require(visible not in displayed, 'Display identity collision')
            displayed.add(visible)
            rows.append(labels + [scalar(Decimal(data.get((key, day), (0, Decimal(0)))[metric]))
                                  for data in datasets for metric in (0, 1) for day in days])
        product_end = len(rows)
        notes = [
            '创角当天为第0日；各列为当日而非累计。人数按源报表主体去重；顶部人数来自独立全商品逐日查询，不能相加商品人数。',
            '来源：' + spec['source_report'] + '；主体：' + spec['subject'] + '；日龄：' + spec['age_property'],
            '首次激活渠道：' + channel['filter_value'] + '；其余筛选：' + spec.get('exclusions', '见取数清单'),
            '完整导出逐日金额已对账；无购买组合填0。未匹配的商品字段保留源文本，不推断价格或合并相似名称。',
        ]
        rows.extend([[text] + [''] * 30 for text in notes])
        require(all(len(row) == 31 for row in rows), 'Plan is not rectangular')
        sheets.append(dict(title=channel['title'], rows=rows,
                           layout=dict(kind='payment_items', product_end=product_end)))
    require(sheets and len({s['title'] for s in sheets}) == len(sheets), 'Duplicate or empty sheet titles')
    return dict(schema_version=1, synthetic=spec.get('synthetic', False), through_date=str(through), sheets=sheets,
                qa=qa, source_files_sha256=inputs,
                configuration_evidence='Manifest is an operator record, not an automatic proof of native UI filters.')


def retention_check(path, date_column, base_column, day_columns, segment_columns, through_date, kind):
    through = dt.date.fromisoformat(through_date)
    require(day_columns and all(day >= 0 for day in day_columns.values()), 'Explicit nonnegative day mapping required')
    keys, records, stages = set(), [], 0
    for row in csv_rows(path):
        if row[date_column] == '阶段值':
            stages += 1
            continue
        date = dt.date.fromisoformat(row[date_column][:10])
        require(date <= through, 'Cohort is beyond the last fully observed date')
        key = (str(date), *(row[col] for col in segment_columns))
        require(key not in keys, 'Duplicate cohort/segment')
        keys.add(key)
        base = integer(row[base_column])
        cells = []
        for column, day in day_columns.items():
            raw = row[column]
            if kind == 'count':
                parsed = integer(raw)
                require(parsed <= base, 'Retention count exceeds initial cohort')
            else:
                parsed = number(raw[:-1]) / 100 if raw.endswith('%') else number(raw)
                require(0 <= parsed <= 1, 'Rate must be a fraction or an explicit percentage')
                parsed = scalar(parsed)
            cells.append(dict(column=column, day=day, raw=raw, value=parsed,
                              observed=date + dt.timedelta(days=day) <= through))
        records.append(dict(key=key, initial_users=base, cells=cells))
    require(records, 'No daily cohorts')
    return dict(records=records, stage_rows_skipped=stages, through_date=through_date,
                warning='An unobserved source 0 is preserved but is not evidence of zero retention. Stage totals need separate maturity-aware validation.')


def sample(directory):
    """Create synthetic, deliberately overlapping product UVs to demonstrate correct day totals."""
    directory = Path(directory)
    directory.mkdir(parents=True, exist_ok=True)
    channels = []
    for channel in ('抖小', '微小'):
        months = []
        for month in (10, 11):
            stem = f'{channel}-{month}'
            detail, total = [], []
            for day in range(7):
                detail += [[day, '示例', '礼包甲', '6', 6, '36.25'], [day, '示例', '礼包乙', '12', 5, '60.50']]
                total.append([day, 8, '96.75'])  # 6+5 is not the globally deduplicated 8.
            for suffix, header, data in [('detail', list(COLS.values()), detail),
                                         ('total', [COLS[k] for k in ('day', 'uv', 'amount')], total)]:
                with (directory / f'{stem}-{suffix}.csv').open('w', encoding='utf-8-sig', newline='') as file:
                    writer = csv.writer(file)
                    writer.writerow(header)
                    writer.writerows(data)
            months.append(dict(label=f'2026年{month}月创角',
                               cohort_start=f'2026-{month:02}-01', cohort_end=f'2026-{month:02}-' + ('31' if month == 10 else '30'),
                               observation_start=f'2026-{month:02}-01', observation_end='2026-11-30' if month == 10 else '2026-12-31',
                               configuration_verified=True, expected_rows=14, details=[f'{stem}-detail.csv'], totals=f'{stem}-total.csv'))
        channels.append(dict(title=f'示例【{channel}】创角付费项', filter_value=channel, months=months))
    spec = dict(schema_version=1, synthetic=True, through_date='2026-12-07', days=list(range(7)), subject='#user_id',
                age_property='#vp@active_days_create', channel_property='tag_20260907_1',
                source_report='SYNTHETIC example (not business data)', channels=channels)
    save(directory / 'manifest.json', spec)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='command', required=True)
    cmd = sub.add_parser('sample'); cmd.add_argument('--out', type=Path, required=True)
    cmd = sub.add_parser('items'); cmd.add_argument('--manifest', type=Path, required=True); cmd.add_argument('--out', type=Path, required=True)
    cmd = sub.add_parser('retention')
    for name in ('csv', 'date-column', 'base-column', 'through-date', 'out'):
        cmd.add_argument('--' + name, required=True)
    cmd.add_argument('--segment-column', action='append', default=[])
    cmd.add_argument('--day-column', action='append', required=True, help='COLUMN=zero-based-day')
    cmd.add_argument('--value-kind', choices=['count', 'rate'], required=True)
    args = parser.parse_args()
    if args.command == 'sample':
        sample(args.out)
    elif args.command == 'items':
        result = items_plan(args.manifest); save(args.out, result)
        print(json.dumps(dict(sheets=[dict(title=s['title'], rows=len(s['rows'])) for s in result['sheets']], checks='PASS'), ensure_ascii=False))
    else:
        mappings = [item.rsplit('=', 1) for item in args.day_column]
        require(len({item[0] for item in mappings}) == len(mappings), 'Duplicate day column')
        result = retention_check(args.csv, args.date_column, args.base_column,
                                 {name: int(day) for name, day in mappings}, args.segment_column,
                                 args.through_date, args.value_kind)
        save(args.out, result)
        print(json.dumps(dict(cohorts=len(result['records']), checks='PASS'), ensure_ascii=False))


if __name__ == '__main__':
    try:
        main()
    except (ValueError, KeyError, OSError) as error:
        sys.exit(str(error))
