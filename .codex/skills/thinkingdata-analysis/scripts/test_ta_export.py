import csv
import json
import tempfile
import unittest
from pathlib import Path

from ta_export import COLS, csv_rows, items_plan, retention_check, sample, save


class ExportTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        sample(self.root)
        self.manifest = self.root / 'manifest.json'

    def edit_csv(self, filename, transform):
        path = self.root / filename
        rows = csv_rows(path)
        transform(rows)
        with path.open('w', encoding='utf-8-sig', newline='') as file:
            writer = csv.DictWriter(file, fieldnames=list(rows[0]))
            writer.writeheader(); writer.writerows(rows)

    def test_independent_uv_and_exact_decimal_totals(self):
        plan = items_plan(self.manifest)
        self.assertTrue(plan['synthetic'])
        self.assertEqual(plan['sheets'][0]['rows'][3][3], 8)
        self.assertEqual(plan['sheets'][0]['rows'][3][10], 96.75)
        self.assertEqual(sum(row[3] for row in plan['sheets'][0]['rows'][4:6]), 11)
        self.assertTrue(all(len(row) == 31 for sheet in plan['sheets'] for row in sheet['rows']))

    def test_duplicate_segment_exports_are_rejected(self):
        spec = json.loads(self.manifest.read_text(encoding='utf-8'))
        month = spec['channels'][0]['months'][0]
        month['details'] *= 2
        month['expected_rows'] *= 2
        save(self.manifest, spec)
        with self.assertRaisesRegex(ValueError, 'Duplicate product'):
            items_plan(self.manifest)

    def test_truncation_and_wrong_totals_fail_before_zero_fill(self):
        self.edit_csv('抖小-10-detail.csv', lambda rows: rows.pop())
        with self.assertRaisesRegex(ValueError, 'row count'):
            items_plan(self.manifest)
        sample(self.root)
        self.edit_csv('抖小-10-total.csv', lambda rows: rows[0].update({COLS['amount']: '97.75'}))
        with self.assertRaisesRegex(ValueError, 'reconcile'):
            items_plan(self.manifest)

    def test_uv_and_observation_boundaries(self):
        self.edit_csv('抖小-10-detail.csv', lambda rows: rows[0].update({COLS['uv']: '9'}))
        with self.assertRaisesRegex(ValueError, 'UV exceeds'):
            items_plan(self.manifest)
        sample(self.root)
        spec = json.loads(self.manifest.read_text(encoding='utf-8'))
        spec['channels'][0]['months'][0]['observation_end'] = '2026-11-05'
        save(self.manifest, spec)
        with self.assertRaisesRegex(ValueError, 'last cohort'):
            items_plan(self.manifest)

    def test_non_finite_and_negative_amounts_fail(self):
        for invalid in ('NaN', 'Infinity', '-1'):
            sample(self.root)
            self.edit_csv('抖小-10-detail.csv', lambda rows: rows[0].update({COLS['amount']: invalid}))
            with self.assertRaises(ValueError):
                items_plan(self.manifest)

    def test_future_cohort_is_rejected_despite_long_scan_window(self):
        spec = json.loads(self.manifest.read_text(encoding='utf-8'))
        spec['through_date'] = '2026-12-05'
        save(self.manifest, spec)
        with self.assertRaisesRegex(ValueError, 'not completed day 6'):
            items_plan(self.manifest)

    def test_retention_maturity_is_not_zero_filled(self):
        file = self.root / 'retention.csv'
        file.write_text('date,group,initial,day0,day1\n2026-12-07,A,10,100%,0%\n阶段值,A,10,100%,0%\n', encoding='utf-8-sig')
        result = retention_check(file, 'date', 'initial', {'day0': 0, 'day1': 1}, ['group'], '2026-12-07', 'rate')
        self.assertEqual(result['stage_rows_skipped'], 1)
        self.assertTrue(result['records'][0]['cells'][0]['observed'])
        self.assertFalse(result['records'][0]['cells'][1]['observed'])
        self.assertEqual(result['records'][0]['cells'][1]['raw'], '0%')
        file.write_text('date,initial,day0\n2026-12-07,10,11\n', encoding='utf-8-sig')
        with self.assertRaisesRegex(ValueError, 'exceeds'):
            retention_check(file, 'date', 'initial', {'day0': 0}, [], '2026-12-07', 'count')


if __name__ == '__main__':
    unittest.main()
