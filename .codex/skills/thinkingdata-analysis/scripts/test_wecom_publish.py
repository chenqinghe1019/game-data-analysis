"""Offline safety tests. No authorized installation or network is used."""
import copy
import json
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

import wecom_publish as p


class FakeCLI:
    def __init__(self, old_rows=2):
        self.tables = {"old": [[dict(value="old", formula="=1+1"), 2]] + [[None, None] for _ in range(old_rows - 1)]}
        self.titles = {"old": "Existing"}
        self.widths = {"old": 2}
        self.calls = []
        self.reject_create = False
        self.create_sid = "new"
        self.styles = {}
        self.merges = {}
        self.fail_format_at = None
        self.format_count = 0
        self.read_fault = None

    def fits(self, command, payload):
        return p.WeComCLI("x").fits(command, payload)

    def call(self, command, payload):
        self.calls.append((tuple(command), copy.deepcopy(payload)))
        if command == ["get"]:
            return dict(sheets=[dict(sheet_id=sid, title=title, row_count=len(self.tables[sid]), column_count=self.widths[sid]) for sid, title in self.titles.items()])
        if command == ["cells", "get"]:
            first, letters, last = re.fullmatch(r"A(\d+):([A-Z]+)(\d+)", payload["range"]).groups()
            width = 0
            for letter in letters:
                width = width * 26 + ord(letter) - 64
            rows = self.tables[payload["sheet"]][int(first) - 1:int(last)]
            cells = [row[:width] for row in copy.deepcopy(rows)]
            if "style" in payload.get("include", []):
                for ri, row in enumerate(cells, int(first) - 1):
                    for ci, cell in enumerate(row):
                        wrapped = cell if isinstance(cell, dict) else dict(value=cell)
                        wrapped["style"] = copy.deepcopy(self.styles.get((payload["sheet"], ri, ci), {}))
                        row[ci] = wrapped
            response = dict(cells=cells, actual_range=payload["range"])
            if self.read_fault:
                self.read_fault(response)
            return response
        if command == ["subsheets", "add"]:
            if self.reject_create:
                raise p.PublishError("Unknown result after disconnected create")
            spec = payload["sheet"]
            sid = self.create_sid
            if sid not in self.tables:
                self.titles[sid] = spec["title"]
                self.widths[sid] = spec["column_count"]
                self.tables[sid] = [[None] * spec["column_count"] for _ in range(spec["row_count"])]
            return dict(sheet=dict(sheet_id=sid))
        if command == ["dims", "insert"]:
            sid = payload["sheet"]
            self.tables[sid] += [[None] * self.widths[sid] for _ in range(payload["count"])]
            return {}
        if command == ["cells", "batchset"]:
            sid = payload["sheet"]
            start = int(payload["range"][1:]) - 1
            assert sid != "old"
            assert not payload["allow_overwrite"]
            for ri, row in enumerate(payload["cells"], start):
                assert all(c in [None, ""] for c in self.tables[sid][ri]), "Refuse overwrite"
                self.tables[sid][ri] = [c["value"] for c in row]
            return dict(written_count=sum(map(len, payload["cells"])))
        if command == ["merge", "get"]:
            return dict(merges=sorted(self.merges.get(payload["sheet"], set())))
        if command in [["style", "set"], ["merge", "set"], ["dims", "resize"]]:
            assert payload["sheet"] != "old"
            self.format_count += 1
            if command == ["style", "set"]:
                a, b = payload["range"].split(":")
                def point(cell):
                    letters, row = re.fullmatch(r"([A-Z]+)(\d+)", cell).groups()
                    column = 0
                    for letter in letters:
                        column = column * 26 + ord(letter) - 64
                    return int(row) - 1, column - 1
                (r1, c1), (r2, c2) = point(a), point(b)
                style = {key: value for key, value in payload.items() if key not in ["docid", "sheet", "range"]}
                for ri in range(r1, r2 + 1):
                    for ci in range(c1, c2 + 1):
                        self.styles.setdefault((payload["sheet"], ri, ci), {}).update(style)
            if command == ["merge", "set"]:
                self.merges.setdefault(payload["sheet"], set()).add(payload["range"])
            if self.fail_format_at == self.format_count:
                raise p.PublishError("Unknown format result after timeout")
            return {}
        raise AssertionError(command)


def plan(rows=None):
    return dict(schema_version=1, synthetic=False, sheets=[dict(title="New report", rows=rows or [["A", "B"], [1, 2], [3, 4]], layout={})])


def payment_plan():
    rows = [[""] * 31 for _ in range(5)]
    rows[0][:3] = ["Type", "Name", "Price"]
    rows[0][3], rows[0][17] = "Month A", "Month B"
    for ci in [3, 10, 17, 24]:
        rows[1][ci] = "Metric"
    rows[2][3:] = list(range(7)) * 4
    rows[3][0] = "Total"
    rows[3][3:] = [1] * 28
    rows[4][0] = "Source note"
    target = plan(rows)
    target["sheets"][0]["layout"] = dict(kind="payment_items", product_end=4)
    return target


class PublisherTests(unittest.TestCase):
    def test_cli_uses_structured_json_and_no_shell(self):
        with tempfile.TemporaryDirectory() as directory:
            cli_path = Path(directory) / "CLI with spaces.js"
            cli_path.touch()
            observed = []
            def runner(args, **kwargs):
                observed.append((args, kwargs))
                return subprocess.CompletedProcess(args, 0, '{"errcode":0,"written_count":1}', '')
            client = p.WeComCLI(cli_path, delay=0, runner=runner)
            client.call(["cells", "batchset"], dict(cells=[[dict(value="literal `$(text)汉字")]]))
            args, kwargs = observed[0]
            self.assertFalse(kwargs["shell"])
            self.assertEqual(args[1], str(cli_path))
            self.assertIsInstance(json.loads(args[-1])["cells"], list)
            self.assertEqual(json.loads(args[-1])["cells"][0][0]["value"], "literal `$(text)汉字")

    def test_batch_limits_include_quoted_actual_command_and_utf16(self):
        client = p.WeComCLI("C:/" + "long/" * 150 + "wecom.js")
        rows = [["汉字😀" * 150] * 31 for _ in range(24)]
        batches = list(p.row_batches(client, "document", "new", rows))
        self.assertEqual(sum(size for _, size, _ in batches), len(rows))
        for _, size, payload in batches:
            self.assertLessEqual(size * 31, 500)
            self.assertTrue(client.fits(["cells", "batchset"], payload))
        small = list(p.row_batches(client, "document", "new", [[1, 2]] * 600))
        self.assertEqual([size for _, size, _ in small], [250, 250, 100])
        with self.assertRaisesRegex(p.PublishError, "One row"):
            list(p.row_batches(client, "doc", "new", [["x" * 40000]]))

    def test_snapshot_reads_all_original_rows_in_bounded_chunks(self):
        client = FakeCLI(old_rows=3001)
        meta = client.call(["get"], {})
        result = p.snapshot(client, "doc", meta)
        self.assertEqual(len(result["old"]["cells"]), 3001)
        ranges = [payload["range"] for command, payload in client.calls if command == ("cells", "get")]
        self.assertEqual(ranges, ["A1:B1000", "A1001:B2000", "A2001:B3000", "A3001:B3001"])

    def test_publish_and_readback_only_mutate_new_sheet(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            before = copy.deepcopy(client.tables["old"])
            result = p.publish(client, plan(), "doc", directory)
            self.assertEqual(client.tables["old"], before)
            self.assertTrue(result["sheets"][0]["all_cells_match"])
            self.assertEqual(result["old_ab_changes"], [])
            self.assertTrue(Path(directory, "journal.json").is_file())

    def test_existing_title_or_old_id_never_receives_mutation(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            client.titles["old"] = "New report"
            with self.assertRaisesRegex(p.PublishError, "already exists"):
                p.publish(client, plan(), "doc", directory)
            self.assertFalse(any(c == ("subsheets", "add") for c, _ in client.calls))
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            client.create_sid = "old"
            with self.assertRaisesRegex(p.PublishError, "existing sheet ID"):
                p.publish(client, plan(), "doc", directory)
            self.assertFalse(any(c == ("cells", "batchset") for c, _ in client.calls))

    def test_resume_prefix_conflict_stops_before_any_mutation(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            p.publish(client, plan(), "doc", directory)
            client.tables["new"][1][0] = "someone edited"
            start = len(client.calls)
            with self.assertRaisesRegex(p.PublishError, "New-sheet conflict"):
                p.publish(client, plan(), "doc", directory)
            self.assertTrue(all(c in [("get",), ("cells", "get")] for c, _ in client.calls[start:]))

    def test_resume_known_prefix_only_writes_remaining_rows(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            target = plan()
            state, _ = p.open_state(client, target, "doc", directory, True)
            client.titles["new"], client.widths["new"] = "New report", 2
            client.tables["new"] = [["A", "B"], [1, 2], [None, None]]
            state["created"]["New report"] = dict(title="New report", sheet_id="new", allocated_rows=3, written_rows=2, formatted=False)
            p.save(Path(directory) / "journal.json", state)
            p.publish(client, target, "doc", directory)
            writes = [payload for command, payload in client.calls if command == ("cells", "batchset")]
            self.assertEqual([w["range"] for w in writes], ["A3"])

    def test_unknown_create_not_retried(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            client.reject_create = True
            with self.assertRaises(p.PublishError):
                p.publish(client, plan(), "doc", directory)
            with self.assertRaisesRegex(p.PublishError, "outcome is unknown"):
                p.publish(client, plan(), "doc", directory)
            self.assertEqual(sum(c == ("subsheets", "add") for c, _ in client.calls), 1)

    def test_old_formula_change_is_reported_without_restore(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            p.publish(client, plan(), "doc", directory)
            client.tables["old"][0][0] = dict(value="concurrent", formula="=2+2")
            before = len(client.calls)
            result = p.verify(client, plan(), "doc", directory)
            self.assertEqual(result["old_ab_changes"][0]["changed_cells"], 1)
            self.assertEqual(client.tables["old"][0][0]["formula"], "=2+2")
            self.assertTrue(all(c in [("get",), ("cells", "get")] for c, _ in client.calls[before:]))

    def test_payment_layout_resizes_columns_and_rows_separately(self):
        with tempfile.TemporaryDirectory() as directory:
            target = payment_plan()
            client = FakeCLI()
            p.publish(client, target, "doc", directory)
            sizes = [payload for command, payload in client.calls if command == ("dims", "resize")]
            self.assertEqual([s["range"] for s in sizes], ["A:AE", "1:5"])
            self.assertIn("col_widths", sizes[0])
            self.assertNotIn("row_heights", sizes[0])
            self.assertIn("row_heights", sizes[1])

    def test_unviewable_cells_and_short_actual_range_are_rejected(self):
        for fault in [lambda r: r.update(not_viewable_cells=["A1"]),
                      lambda r: r.update(not_viewable=True),
                      lambda r: r.update(actual_range="A1:A1"),
                      lambda r: r.pop("actual_range")]:
            with self.subTest(fault=fault):
                client = FakeCLI()
                client.read_fault = fault
                with self.assertRaises(p.PublishError):
                    p.read_cells(client, "doc", "old", 2, 2)

    def test_read_chunks_do_not_exceed_5000_cells(self):
        client = FakeCLI()
        client.tables["old"] = [[None] * 31 for _ in range(400)]
        client.widths["old"] = 31
        p.read_cells(client, "doc", "old", 400, 31)
        requested = [payload["range"] for command, payload in client.calls if command == ("cells", "get")]
        self.assertEqual(requested, ["A1:AE161", "A162:AE322", "A323:AE400"])

    def test_unknown_format_outcomes_stop_resume_for_each_mutation_kind(self):
        operations = p.format_operations(payment_plan()["sheets"][0])
        indices = [0, next(i for i, (c, _) in enumerate(operations) if c == ["merge", "set"]),
                   next(i for i, (c, _) in enumerate(operations) if c == ["dims", "resize"])]
        for index in indices:
            with self.subTest(index=index), tempfile.TemporaryDirectory() as directory:
                client = FakeCLI()
                client.fail_format_at = index + 1
                target = payment_plan()
                with self.assertRaisesRegex(p.PublishError, "Unknown format"):
                    p.publish(client, target, "doc", directory)
                state = p.load(Path(directory) / "journal.json")
                self.assertEqual(state["pending"]["operation"], "format")
                self.assertEqual(state["pending"]["step"], index)
                self.assertEqual(state["created"]["New report"]["format_steps"], index)
                count = client.format_count
                with self.assertRaisesRegex(p.PublishError, "outcome is unknown"):
                    p.publish(client, target, "doc", directory)
                self.assertEqual(client.format_count, count)

    def test_external_format_and_merge_changes_fail_verification(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            target = payment_plan()
            p.publish(client, target, "doc", directory)
            client.styles["new", 0, 3]["bg_color"] = "FFFFFFFF"
            with self.assertRaisesRegex(p.PublishError, "Formatting conflict"):
                p.verify(client, target, "doc", directory)
            client.styles["new", 0, 3]["bg_color"] = "FF17365D"
            client.merges["new"].remove("D1:Q1")
            with self.assertRaisesRegex(p.PublishError, "Merged ranges"):
                p.verify(client, target, "doc", directory)

    def test_generic_header_bold_is_read_back(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            p.publish(client, plan(), "doc", directory)
            client.styles["new", 0, 0]["bold"] = False
            with self.assertRaisesRegex(p.PublishError, "Formatting conflict"):
                p.verify(client, plan(), "doc", directory)

    def test_known_format_steps_resume_without_repeating(self):
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            target = payment_plan()
            p.publish(client, target, "doc", directory)
            state = p.load(Path(directory) / "journal.json")
            entry = state["created"]["New report"]
            entry["formatted"] = False
            entry["format_steps"] = len(p.format_operations(target["sheets"][0])) - 1
            p.save(Path(directory) / "journal.json", state)
            count = client.format_count
            p.publish(client, target, "doc", directory)
            self.assertEqual(client.format_count - count, 1)

    def test_invalid_shape_or_large_row_is_rejected_before_api_call(self):
        client = FakeCLI()
        with tempfile.TemporaryDirectory() as directory:
            with self.assertRaisesRegex(p.PublishError, "One row"):
                p.publish(client, plan([["x" * 40000]]), "doc", directory)
            self.assertEqual(client.calls, [])
        with self.assertRaisesRegex(p.PublishError, "batch cell limit"):
            p.validate_plan(plan([[0] * 501]))
        target = plan([["x"] * 31 for _ in range(4)])
        target["sheets"][0]["layout"] = dict(kind="payment_items", product_end=4)
        with self.assertRaisesRegex(p.PublishError, "non-anchor"):
            p.validate_plan(target)

    def test_synthetic_and_changed_plan_rejected_before_writes(self):
        target = plan()
        target["synthetic"] = True
        with self.assertRaisesRegex(p.PublishError, "offline only"):
            p.validate_plan(target)
        with tempfile.TemporaryDirectory() as directory:
            client = FakeCLI()
            p.publish(client, plan(), "doc", directory)
            changed = plan()
            changed["sheets"][0]["rows"][1][0] = 10
            with self.assertRaisesRegex(p.PublishError, "different document or plan"):
                p.publish(client, changed, "doc", directory)


if __name__ == "__main__":
    unittest.main()
