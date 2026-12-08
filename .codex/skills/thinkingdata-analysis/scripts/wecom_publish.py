#!/usr/bin/env python3
"""Publish a reviewed scalar-cell plan into new WeCom sheets; stdlib only.

This program neither signs in nor queries TA. State and snapshots contain local
document data: keep --state-dir outside the repository. No mutation is retried.
"""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import subprocess
import sys
import time


class PublishError(RuntimeError):
    pass


def require(condition, message):
    if not condition:
        raise PublishError(message)


def json_text(data):
    return json.dumps(data, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def save(path, data):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(path.name + ".tmp")
    temporary.write_text(json.dumps(data, ensure_ascii=False, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    temporary.replace(path)


def load(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))


def column(number):
    result = ""
    while number:
        number, digit = divmod(number - 1, 26)
        result = chr(65 + digit) + result
    return result


def canonical_cell(cell):
    if isinstance(cell, dict):
        return {"value": cell.get("value"), "formula": cell.get("formula") or None}
    return {"value": cell, "formula": None}


def normalized_value(cell):
    cell = canonical_cell(cell)
    require(not cell["formula"], "Unexpected formula in a new sheet")
    return "" if cell["value"] is None else cell["value"]


def validate_plan(plan):
    require(plan.get("schema_version") == 1, "Expected plan schema_version=1")
    require(plan.get("synthetic") is False, "Publishing requires synthetic=false; sample plans are offline only")
    sheets = plan.get("sheets")
    require(isinstance(sheets, list) and bool(sheets), "Plan requires sheets")
    titles = set()
    for sheet in sheets:
        title, rows = sheet.get("title"), sheet.get("rows")
        require(isinstance(title, str) and bool(title.strip()) and title not in titles, "Sheet titles must be nonempty and unique")
        titles.add(title)
        require(isinstance(rows, list) and rows and isinstance(rows[0], list) and rows[0], "Sheet requires rectangular rows")
        width = len(rows[0])
        require(width <= 500, "A single row exceeds the batch cell limit")
        for row in rows:
            require(isinstance(row, list) and len(row) == width, "Ragged plan rows")
            for value in row:
                require(value is None or isinstance(value, (str, bool, int, float)), "Only scalar cells are supported")
                require(not isinstance(value, float) or math.isfinite(value), "Non-finite number")
        layout = sheet.get("layout", {})
        if layout.get("kind") == "payment_items":
            require(width == 31 and isinstance(layout.get("product_end"), int) and 4 <= layout["product_end"] <= len(rows), "Invalid payment_items layout")
            merged_tail = [(ri, ci) for ri in (1, 2) for ci in range(3)]
            merged_tail += [(0, ci) for left, right in [(3, 17), (17, 31)] for ci in range(left + 1, right)]
            merged_tail += [(1, ci) for left, right in [(3, 10), (10, 17), (17, 24), (24, 31)] for ci in range(left + 1, right)]
            merged_tail += [(3, 1), (3, 2)]
            merged_tail += [(ri, ci) for ri in range(layout["product_end"], len(rows)) for ci in range(1, 31)]
            require(all(rows[ri][ci] in (None, "") for ri, ci in merged_tail), "Merged non-anchor cells must be empty")
    return hashlib.sha256(json_text(plan).encode("utf-8")).hexdigest()


class WeComCLI:
    """Use the existing authorized installation; never read credential files."""
    def __init__(self, cli=None, delay=2.0, runner=subprocess.run):
        self.cli = Path(cli) if cli else Path(os.environ.get("LOCALAPPDATA", "")) / "GravityWeComReport/wecom-cli/node_modules/@wecom/cli/bin/wecom.js"
        self.delay, self.runner = delay, runner
        self.last_call = 0.0

    def arguments(self, command, payload):
        return ["node", str(self.cli), "sheet", *command, "--json", json_text(payload)]

    def fits(self, command, payload):
        # Windows limit includes executable, full CLI path, spaces and quoting.
        line = subprocess.list2cmdline(self.arguments(command, payload))
        return len(line.encode("utf-16-le")) // 2 < 30000

    def call(self, command, payload):
        require(self.cli.is_file(), "WeCom CLI not found; pass --cli pointing to an authorized installation")
        require(self.fits(command, payload), "CLI command exceeds the conservative Windows command-line limit")
        time.sleep(max(0, self.delay - (time.monotonic() - self.last_call)))
        self.last_call = time.monotonic()
        result = self.runner(self.arguments(command, payload), shell=False, capture_output=True, encoding="utf-8", timeout=75)
        try:
            response = json.loads(result.stdout)
        except (ValueError, TypeError):
            raise PublishError("CLI returned invalid JSON; operation outcome may be unknown") from None
        require(isinstance(response, dict), "CLI returned a non-object JSON result; operation outcome may be unknown")
        error = response.get("error")
        code = error.get("code") if isinstance(error, dict) else response.get("errcode", result.returncode)
        require(result.returncode == 0 and response.get("errcode", 0) == 0 and not error,
                "WeCom CLI failed: " + str(code))
        response.pop("extra_identity_context", None)
        response.pop("security_notice", None)
        return response


def row_batches(client, docid, sid, rows, start=0):
    """Yield <=500-cell batches, also constrained by the actual CLI argument size."""
    width = len(rows[0])
    offset = start
    while offset < len(rows):
        count = min(500 // width, len(rows) - offset)
        require(count > 0, "A single row exceeds the batch cell limit")
        while count:
            payload = dict(docid=docid, sheet=sid, range="A" + str(offset + 1),
                           cells=[[dict(value=v) for v in row] for row in rows[offset:offset + count]], allow_overwrite=False)
            if client.fits(["cells", "batchset"], payload):
                break
            count //= 2
        require(count > 0, "One row cannot fit the Windows command-line limit")
        yield offset, count, payload
        offset += count


def canonical_range(area):
    return area.replace("$", "").strip().upper()


def read_cells(client, docid, sid, count, width, start=0, include=None):
    result = []
    step = min(1000, 5000 // width)
    require(step > 0, "Read width exceeds the cell limit")
    for first in range(start, start + count, step):
        last = min(first + step, start + count)
        requested = f"A{first + 1}:{column(width)}{last}"
        response = client.call(["cells", "get"], dict(docid=docid, sheet=sid,
                               range=requested, include=include or ["formula"]))
        require(not response.get("truncated") and not response.get("not_viewable") and not response.get("not_viewable_cells"), "Incomplete or non-viewable readback")
        actual_range = response.get("actual_range")
        require(isinstance(actual_range, str) and canonical_range(actual_range) == canonical_range(requested), "Readback actual_range does not match requested range")
        cells = response.get("cells")
        require(isinstance(cells, list) and len(cells) == last - first, "Unexpected readback row count")
        require(all(isinstance(row, list) and len(row) <= width for row in cells), "Unexpected readback columns")
        result.extend([row + [None] * (width - len(row)) for row in cells])
    return result


def compare_prefix(client, docid, sid, expected, count):
    if not count:
        return
    actual = read_cells(client, docid, sid, count, len(expected[0]))
    for ri, (row, target) in enumerate(zip(actual, expected[:count]), 1):
        for ci, (value, wanted) in enumerate(zip(row, target), 1):
            require(normalized_value(value) == ("" if wanted is None else wanted), f"New-sheet conflict at {sid}!{column(ci)}{ri}")


def snapshot(client, docid, metadata):
    return {s["sheet_id"]: dict(row_count=s["row_count"], cells=read_cells(client, docid, s["sheet_id"], s["row_count"], 2)) for s in metadata["sheets"]}


def old_differences(client, docid, before, metadata):
    current = {s["sheet_id"]: s for s in metadata["sheets"]}
    differences = []
    for sid, original in before.items():
        if sid not in current:
            differences.append(dict(sheet_id=sid, reason="missing_sheet"))
            continue
        size = current[sid]["row_count"]
        actual = read_cells(client, docid, sid, size, 2)
        old = original["cells"]
        changed, examples = 0, []
        for ri in range(max(len(old), len(actual))):
            for ci in range(2):
                a = canonical_cell(actual[ri][ci]) if ri < len(actual) else canonical_cell(None)
                b = canonical_cell(old[ri][ci]) if ri < len(old) else canonical_cell(None)
                # Empty/null storage representations do not imply an edit.
                for cell in (a, b):
                    if cell["value"] is None:
                        cell["value"] = ""
                if a != b:
                    changed += 1
                    if len(examples) < 10:
                        examples.append(f"{column(ci + 1)}{ri + 1}")
        if changed or size != original["row_count"]:
            differences.append(dict(sheet_id=sid, changed_cells=changed, examples=examples, before_rows=original["row_count"], after_rows=size))
    return differences


def assert_owned(state, entry, metadata):
    sid = entry["sheet_id"]
    require(sid not in state["old_ids"], "Refusing to mutate an original sheet ID")
    match = [s for s in metadata["sheets"] if s["sheet_id"] == sid]
    require(len(match) == 1 and match[0]["title"] == entry["title"], "Created sheet is missing or renamed; inspect before continuing")


def expected_merges(sheet):
    count = len(sheet["rows"])
    end = sheet["layout"]["product_end"]
    return ["A1:A3", "B1:B3", "C1:C3", "D1:Q1", "R1:AE1", "D2:J2", "K2:Q2", "R2:X2", "Y2:AE2", "A4:C4"] + [f"A{r}:AE{r}" for r in range(end + 1, count + 1)]


def format_operations(sheet):
    operations = []
    count, width = len(sheet["rows"]), len(sheet["rows"][0])
    def style(area, **kwargs):
        operations.append((["style", "set"], dict(range=area, **kwargs)))
    if sheet.get("layout", {}).get("kind") != "payment_items":
        style(f"A1:{column(width)}1", bold=True)
        return operations
    end = sheet["layout"]["product_end"]
    style(f"A1:AE{count}", font_size=11, vertical_align="center")
    style("D1:Q3", bold=True, font_color="FFFFFFFF", bg_color="FF17365D", horizontal_align="center")
    style("R1:AE3", bold=True, font_color="FFFFFFFF", bg_color="FF276A55", horizontal_align="center")
    style("A1:C3", bold=True, bg_color="FFDCE6F1", horizontal_align="center", wrap=True)
    style("A4:AE4", bold=True, bg_color="FFFFE699")
    for area in [f"D4:J{end}", f"R4:X{end}"]:
        style(area, number_format="#,##0", horizontal_align="right")
    for area in [f"K4:Q{end}", f"Y4:AE{end}"]:
        style(area, number_format="#,##0.00", horizontal_align="right")
    if end < count:
        style(f"A{end + 1}:AE{count}", font_color="FF666666", font_size=10, wrap=True)
    for area in expected_merges(sheet):
        operations.append((["merge", "set"], dict(range=area)))
    operations.append((["dims", "resize"], dict(range="A:AE", col_widths={"A": 170, "B": 250, "C": 125, "D:AE": 105})))
    heights = {"1:3": 27, "4": 32}
    if end >= 5:
        heights[f"5:{end}"] = 24
    if end < count:
        heights[f"{end + 1}:{count}"] = 42
    operations.append((["dims", "resize"], dict(range=f"1:{count}", row_heights=heights)))
    return operations


def format_sheet(client, docid, entry, sheet, state, journal_path):
    """Journal every format mutation separately; unknown outcomes are not replayed."""
    operations = format_operations(sheet)
    digest = hashlib.sha256(json_text(operations).encode("utf-8")).hexdigest()
    require(not entry.get("format_digest") or entry["format_digest"] == digest, "Formatting recipe changed; inspect before continuing")
    entry["format_digest"] = digest
    finished = entry.get("format_steps", 0)
    require(isinstance(finished, int) and 0 <= finished <= len(operations), "Invalid formatting progress")
    sid = entry["sheet_id"]
    for index in range(finished, len(operations)):
        command, payload = operations[index]
        require(sid not in state["old_ids"], "Refusing original-sheet format mutation")
        state["pending"] = dict(operation="format", action="/".join(command), sheet_id=sid, step=index, range=payload["range"])
        save(journal_path, state)
        client.call(command, dict(docid=docid, sheet=sid, **payload))
        entry["format_steps"], state["pending"] = index + 1, None
        save(journal_path, state)


def verify_format(client, docid, sid, sheet):
    payment = sheet.get("layout", {}).get("kind") == "payment_items"
    cells = read_cells(client, docid, sid, 4 if payment else 1, 31 if payment else 1, include=["formula", "style"])
    def check(row, col, **wanted):
        cell = cells[row - 1][col - 1]
        actual = cell.get("style", {}) if isinstance(cell, dict) else {}
        require(all(actual.get(key) == value for key, value in wanted.items()), f"Formatting conflict at {sid}!{column(col)}{row}")
    if not payment:
        check(1, 1, bold=True)
        return
    check(1, 4, bold=True, bg_color="FF17365D")
    check(1, 18, bold=True, bg_color="FF276A55")
    check(4, 1, bold=True, bg_color="FFFFE699")
    check(4, 4, number_format="#,##0")
    check(4, 11, number_format="#,##0.00")
    response = client.call(["merge", "get"], dict(docid=docid, sheet=sid, range=f'A1:AE{len(sheet["rows"])}'))
    merges = response.get("merges")
    require(isinstance(merges, list) and all(isinstance(area, str) for area in merges), "Invalid merge readback")
    require({canonical_range(area) for area in merges} == {canonical_range(area) for area in expected_merges(sheet)}, "Merged ranges differ from the reviewed plan")


def open_state(client, plan, docid, directory, create):
    digest = validate_plan(plan)
    directory = Path(directory)
    path = directory / "journal.json"
    metadata = client.call(["get"], dict(docid=docid))
    if path.exists():
        state = load(path)
        require(state.get("docid") == docid and state.get("plan_digest") == digest, "State belongs to a different document or plan")
        require(not state.get("pending"), "Previous mutation outcome is unknown; inspect journal and online sheet before recovery")
        require((directory / "original-ab.json").is_file(), "Original A/B snapshot is missing")
        for entry in state["created"].values():
            assert_owned(state, entry, metadata)
        return state, metadata
    require(create, "No journal exists; publish first")
    existing = {s["title"] for s in metadata["sheets"]}
    require(not any(s["title"] in existing for s in plan["sheets"]), "A requested title already exists; refusing duplicate or overwrite")
    before = snapshot(client, docid, metadata)
    save(directory / "original-ab.json", before)
    save(directory / "original-metadata.json", metadata)
    state = dict(schema_version=1, docid=docid, plan_digest=digest, old_ids=list(before), created={}, pending=None)
    save(path, state)
    return state, metadata


def publish(client, plan, docid, directory):
    validate_plan(plan)
    # Fail before creating a sheet if even a single planned row is too large.
    for sheet in plan["sheets"]:
        for _ in row_batches(client, docid, "x" * 128, sheet["rows"]):
            pass
    state, metadata = open_state(client, plan, docid, directory, create=True)
    path = Path(directory) / "journal.json"
    # Validate every already-written prefix before any further mutation.
    for sheet in plan["sheets"]:
        entry = state["created"].get(sheet["title"])
        if entry:
            compare_prefix(client, docid, entry["sheet_id"], sheet["rows"], entry["written_rows"])
    for sheet in plan["sheets"]:
        title, rows = sheet["title"], sheet["rows"]
        width, count = len(rows[0]), len(rows)
        if title not in state["created"]:
            metadata = client.call(["get"], dict(docid=docid))
            require(not any(s["title"] == title for s in metadata["sheets"]), "Target title appeared after snapshot")
            state["pending"] = dict(operation="create", title=title)
            save(path, state)
            initial = min(count, 200, 10000 // width)
            response = client.call(["subsheets", "add"], dict(docid=docid, sheet=dict(title=title, row_count=initial, column_count=width)))
            sid = response["sheet"]["sheet_id"]
            require(sid not in state["old_ids"] and sid not in [x["sheet_id"] for x in state["created"].values()], "Create returned an existing sheet ID")
            state["created"][title] = dict(title=title, sheet_id=sid, allocated_rows=initial, written_rows=0, formatted=False, format_steps=0)
            state["pending"] = None
            save(path, state)
        entry = state["created"][title]
        metadata = client.call(["get"], dict(docid=docid))
        assert_owned(state, entry, metadata)
        sid = entry["sheet_id"]
        if entry["allocated_rows"] < count:
            state["pending"] = dict(operation="expand", sheet_id=sid)
            save(path, state)
            client.call(["dims", "insert"], dict(docid=docid, sheet=sid, position=str(entry["allocated_rows"]), count=count - entry["allocated_rows"], direction="after"))
            entry["allocated_rows"], state["pending"] = count, None
            save(path, state)
        for offset, size, payload in row_batches(client, docid, sid, rows, entry["written_rows"]):
            require(sid not in state["old_ids"], "Refusing original-sheet write")
            state["pending"] = dict(operation="write", sheet_id=sid, start=offset, rows=size)
            save(path, state)
            response = client.call(["cells", "batchset"], payload)
            require(response.get("written_count") == width * size, "Unexpected written cell count; inspect pending state")
            entry["written_rows"], state["pending"] = offset + size, None
            save(path, state)
        compare_prefix(client, docid, sid, rows, count)
        if not entry["formatted"]:
            format_sheet(client, docid, entry, sheet, state, path)
            entry["formatted"] = True
            save(path, state)
    return verify(client, plan, docid, directory)


def verify(client, plan, docid, directory):
    state, metadata = open_state(client, plan, docid, directory, create=False)
    outputs = []
    for sheet in plan["sheets"]:
        entry = state["created"].get(sheet["title"])
        require(entry and entry["written_rows"] == len(sheet["rows"]) and entry["formatted"], "Publication is incomplete")
        compare_prefix(client, docid, entry["sheet_id"], sheet["rows"], len(sheet["rows"]))
        verify_format(client, docid, entry["sheet_id"], sheet)
        outputs.append(dict(title=sheet["title"], sheet_id=entry["sheet_id"], all_cells_match=True, formatting_match=True))
    changes = old_differences(client, docid, load(Path(directory) / "original-ab.json"), metadata)
    result = dict(sheets=outputs, old_ab_changes=changes, old_changes_action="reported_only_no_restore", new_sheet_mutations_only=True)
    save(Path(directory) / "validation.json", result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["publish", "verify"])
    parser.add_argument("--plan", required=True, type=Path)
    parser.add_argument("--docid", required=True)
    parser.add_argument("--state-dir", required=True, type=Path)
    parser.add_argument("--cli", type=Path)
    args = parser.parse_args()
    try:
        result = globals()[args.command](WeComCLI(args.cli), load(args.plan), args.docid, args.state_dir)
    except (PublishError, OSError, subprocess.SubprocessError, ValueError, KeyError) as error:
        parser.exit(1, str(error) + "\n")
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
