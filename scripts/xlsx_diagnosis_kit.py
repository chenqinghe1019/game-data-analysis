#!/usr/bin/env python3
"""Reusable Excel diagnosis workbook builder for 倍特工作室 (2026-12-15 standard).

Features (stdlib + openpyxl only, no pandas required):
1. DiagnosisTheme: clean sky-blue headers, minimalist good-green/bad-red highlights,
   muted gray reference group, zero zebra striping.
2. write_tree_conclusions(): 2-level tree rich-text bullets in Column A
   ("1、标题" + "    • 短要点", wrap_text=False, no merges/fills/borders).
3. safe_insert_rows(): shifts merged cells, formula row refs, and row heights safely.
4. build_node_contrib_sheet(): target-node mutually-exclusive activity contribution
   table (100% node sum assertions + raw CSV appendix).
5. build_hero_percentile_sheet(): side-by-side 2-hero VIP raw-level star percentile
   (P25/P50/P75/P90) and max-star saturation comparison sheet + raw CSV appendix.
6. build_timeline_gantt_sheet(): View 1 ("LTV&活动") unified day-axis timeline
   aligning retention decay diff + LTV/multiplier/step-multiplier diff + Gantt schedule.
7. build_mirrored_stage_matrix_sheet(): View 2 mirrored benchmark-vs-target stage
   payment heatmap anchored by step/cum multipliers & revenue, supporting 4 metric modes
   (share / ltv_delta / mult_delta / cum_mult_delta) + focus-stage sort & black box.

CLI usage:
    python scripts/xlsx_diagnosis_kit.py --self-test
    python scripts/xlsx_diagnosis_kit.py hero-compare \\
        --csv data.csv --xlsx report.xlsx --sheet "7_英雄星级评估" \\
        --hero-a "月神嫦娥" --hero-b "巫神瑶姬"
    python scripts/xlsx_diagnosis_kit.py node-contrib \\
        --csv stage_contrib.csv --config nodes.json --xlsx report.xlsx \\
        --sheet "6_排期活动倍率贡献拆解"
    python scripts/xlsx_diagnosis_kit.py timeline-gantt \\
        --config timeline.json --xlsx report.xlsx --sheet "LTV&活动"
    python scripts/xlsx_diagnosis_kit.py stage-matrix \\
        --config matrix.json --xlsx report.xlsx --sheet "步步VS下方了" --mode share
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import tempfile
from pathlib import Path
from typing import Any, Sequence

import openpyxl
from openpyxl.cell.rich_text import CellRichText, TextBlock
from openpyxl.cell.text import InlineFont
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.worksheet import Worksheet


class DiagnosisTheme:
    """Standard visual styles for 倍特工作室 diagnostic workbooks."""

    FONT_NAME = "Microsoft YaHei"

    BLUE_HDR = PatternFill("solid", fgColor="2B78E4")
    SUB_HDR = PatternFill("solid", fgColor="3C8CE7")
    WHITE_FILL = PatternFill("solid", fgColor="FFFFFF")
    MAIN_FILL = PatternFill("solid", fgColor="F2F6FC")
    SUB_FILL = PatternFill("solid", fgColor="EAF1FB")

    THIN_GRAY = Side(border_style="thin", color="D9D9D9")
    MED_DARK = Side(border_style="medium", color="595959")
    BDR = Border(left=THIN_GRAY, right=THIN_GRAY, top=THIN_GRAY, bottom=THIN_GRAY)
    BDR_TOP = Border(left=THIN_GRAY, right=THIN_GRAY, top=MED_DARK, bottom=THIN_GRAY)
    BDR_SUB = Border(left=THIN_GRAY, right=THIN_GRAY, top=THIN_GRAY, bottom=MED_DARK)

    F_TITLE = Font(name=FONT_NAME, size=14, bold=True, color="1F4E79")
    F_META = Font(name=FONT_NAME, size=9, color="595959")
    F_SEC = Font(name=FONT_NAME, size=11, bold=True, color="1F4E79")
    F_HDR = Font(name=FONT_NAME, size=10, bold=True, color="FFFFFF")
    F_DATA = Font(name=FONT_NAME, size=10, bold=False, color="000000")
    F_GRAY = Font(name=FONT_NAME, size=10, bold=False, color="7F7F7F")
    F_BOLD = Font(name=FONT_NAME, size=10, bold=True, color="000000")
    F_GOOD = Font(name=FONT_NAME, size=10, bold=True, color="008000")
    F_BAD = Font(name=FONT_NAME, size=10, bold=True, color="C00000")

    IF_MAP = {
        "n": InlineFont(rFont=FONT_NAME, sz=10, color="222222"),
        "b": InlineFont(rFont=FONT_NAME, sz=10, b=True, color="000000"),
        "r": InlineFont(rFont=FONT_NAME, sz=10, b=True, color="C00000"),
        "g": InlineFont(rFont=FONT_NAME, sz=10, b=True, color="008000"),
        "u": InlineFont(rFont=FONT_NAME, sz=10, b=True, color="1F4E79"),
    }


def load_or_create_workbook(xlsx_path: str | Path) -> openpyxl.Workbook:
    """Open an existing workbook preserving rich text, or create a new one."""
    path = Path(xlsx_path)
    if path.exists():
        return openpyxl.load_workbook(path, rich_text=True)
    wb = openpyxl.Workbook()
    if wb.active and wb.active.title == "Sheet":
        wb.remove(wb.active)
    return wb


def write_sheet_header(ws: Worksheet, title: str, meta: str) -> None:
    """Write sheet title (row 1) and analysis-subject metadata line (row 2)."""
    ws.views.sheetView[0].showGridLines = True
    ws.cell(1, 1, title).font = DiagnosisTheme.F_TITLE
    ws.row_dimensions[1].height = 26
    ws.cell(2, 1, meta).font = DiagnosisTheme.F_META
    ws.row_dimensions[2].height = 18


def write_rich_line(ws: Worksheet, row: int, parts: Sequence[tuple[str, str]], height: int = 20) -> None:
    """Write a single CellRichText line in Column A with no wrap/fill/merge."""
    blocks = [TextBlock(DiagnosisTheme.IF_MAP.get(style, DiagnosisTheme.IF_MAP["n"]), text) for text, style in parts]
    cell = ws.cell(row, 1, value=CellRichText(blocks))
    cell.alignment = Alignment(horizontal="left", vertical="center", wrap_text=False)
    ws.row_dimensions[row].height = height


def write_tree_conclusions(
    ws: Worksheet,
    sections: Sequence[tuple[str, Sequence[Sequence[tuple[str, str]]]]],
    start_row: int = 4,
) -> int:
    """Write 2-level tree bullet conclusions in Column A and return next row index.

    Each section is (bold_heading, [bullet_parts, ...]), where bullet_parts is a
    sequence of (text, style_code) tuples with style_code in {'n', 'b', 'r', 'g', 'u'}.
    """
    r = start_row
    for heading, bullets in sections:
        write_rich_line(ws, r, [(heading, "b")], height=21)
        r += 1
        for bullet_parts in bullets:
            write_rich_line(ws, r, [("    • ", "b"), *bullet_parts], height=20)
            r += 1
    return r


_CELL_REF_RE = re.compile(r"(\$?[A-Z]{1,3})(\$?)(\d+)")


def safe_insert_rows(ws: Worksheet, idx: int, amount: int = 1) -> None:
    """Insert rows while shifting merged ranges, formula row refs, and row heights."""
    if amount <= 0:
        return

    old_merges = [
        (rng.min_row, rng.min_col, rng.max_row, rng.max_col)
        for rng in list(ws.merged_cells.ranges)
    ]
    for min_r, min_c, max_r, max_c in old_merges:
        ws.unmerge_cells(start_row=min_r, start_column=min_c, end_row=max_r, end_column=max_c)

    old_heights = {
        r: dim.height
        for r, dim in ws.row_dimensions.items()
        if dim.height is not None
    }

    ws.insert_rows(idx, amount=amount)

    for min_r, min_c, max_r, max_c in old_merges:
        new_min_r = min_r + amount if min_r >= idx else min_r
        new_max_r = max_r + amount if max_r >= idx else max_r
        ws.merge_cells(start_row=new_min_r, start_column=min_c, end_row=new_max_r, end_column=max_c)

    def _shift_ref(match: re.Match[str]) -> str:
        col_part, abs_row, row_num = match.group(1), match.group(2), int(match.group(3))
        if row_num >= idx:
            row_num += amount
        return f"{col_part}{abs_row}{row_num}"

    for row in ws.iter_rows():
        for cell in row:
            if isinstance(cell.value, str) and cell.value.startswith("="):
                cell.value = _CELL_REF_RE.sub(_shift_ref, cell.value)

    for r in sorted(old_heights, reverse=True):
        target_r = r + amount if r >= idx else r
        ws.row_dimensions[target_r].height = old_heights[r]
        if r >= idx and r < idx + amount:
            ws.row_dimensions[r].height = None


def build_node_contrib_sheet(
    wb: openpyxl.Workbook,
    sheet_name: str,
    title: str,
    meta: str,
    conclusions: Sequence[tuple[str, Sequence[Sequence[tuple[str, str]]]]],
    csv_path: str | Path,
    node_blocks: Sequence[tuple[str, str, str, Sequence[tuple[str, str, Sequence[str], str]]]],
    main_group_keyword: str = "S2前置后",
    ref_group_keyword: str = "前置前",
    main_label: str = "S2前置后",
    ref_label: str = "前置前",
    sheet_index: int | None = None,
    table_a_title: str = "表A：各目标节点对应排期活动付费效果与阶梯倍率贡献（每个节点内活动互斥相加 = 100% 本段盘子）",
    table_b_title: str = "表B：全量付费小类各阶段原始底数",
) -> Worksheet:
    """Build a mutually-exclusive target-node schedule contribution sheet from SQL CSV output.

    Expected CSV columns (matching sql/xiafangle_schedule_event_stage_ltv_contrib_v41.sql):
      0:对比组, 1:付费小类, 2:D1_30_LTV, 3:D30总倍率贡献, 4:占D30总流水比例,
      5:D6_14阶梯贡献, 6:D15_21阶梯贡献, 7:D22_30阶梯贡献, 8:D31_60阶梯贡献, 9:D60总倍率贡献,
      10:D6_14金额, 11:D15_21金额, 12:D22_30金额, 13:D31_60金额(满60)
    """
    T = DiagnosisTheme
    after_map: dict[str, dict[str, float]] = {}
    before_map: dict[str, dict[str, float]] = {}
    raw_rows: list[list[str]] = []

    with open(csv_path, encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        raw_header = next(reader)
        for row in reader:
            raw_rows.append(row)
            rec = {
                "d6_14_c": float(row[5]),
                "d15_21_c": float(row[6]),
                "d22_30_c": float(row[7]),
                "d31_60_c": float(row[8]),
                "d6_14_a": float(row[10]),
                "d15_21_a": float(row[11]),
                "d22_30_a": float(row[12]),
                "d31_60_a": float(row[13]),
            }
            if main_group_keyword in row[0]:
                after_map[row[1]] = rec
            else:
                before_map[row[1]] = rec

    if sheet_name in wb.sheetnames:
        if sheet_index is None:
            sheet_index = wb.sheetnames.index(sheet_name)
        del wb[sheet_name]
    ws = wb.create_sheet(sheet_name, sheet_index)
    write_sheet_header(ws, title, meta)

    next_r = write_tree_conclusions(ws, conclusions, start_row=4)
    sec_r = next_r + 1
    ws.cell(sec_r, 1, table_a_title).font = T.F_SEC
    ws.row_dimensions[sec_r].height = 22

    hdr_r = sec_r + 1
    headers = [
        "目标节点", "节点对应目标活动", "活动类型",
        f"{main_label}\n本段消费(万)", f"{main_label}\n本段阶梯贡献", "占本段\n总流水%",
        f"{ref_label}\n本段阶梯贡献", "前后差值\n(后 - 前)",
    ]
    ws.row_dimensions[hdr_r].height = 30
    for ci, h in enumerate(headers, 1):
        c = ws.cell(hdr_r, ci, h)
        c.font = T.F_HDR
        c.fill = T.BLUE_HDR
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = T.BDR

    r = hdr_r + 1
    for node_label, c_key, a_key, items in node_blocks:
        tot_a = sum(v[a_key] for v in after_map.values())
        tot_c = sum(v[c_key] for v in after_map.values())
        tot_bc = sum(v[c_key] for v in before_map.values())
        start_r = r
        used_keys: set[str] = set()
        sub_r = start_r + len(items) + 1
        sum_a_check, sum_c_check, sum_bc_check = 0.0, 0.0, 0.0

        for idx_i, (disp, cat, keys, tag) in enumerate(items):
            overlap = used_keys.intersection(keys)
            if overlap:
                raise ValueError(f"Duplicate activity key(s) in {node_label}: {sorted(overlap)}")
            used_keys.update(keys)
            a_amt = sum(after_map.get(k, {}).get(a_key, 0.0) for k in keys)
            a_c = sum(after_map.get(k, {}).get(c_key, 0.0) for k in keys)
            b_c = sum(before_map.get(k, {}).get(c_key, 0.0) for k in keys)
            sum_a_check += a_amt
            sum_c_check += a_c
            sum_bc_check += b_c

            ws.row_dimensions[r].height = 21
            bdr = T.BDR_TOP if idx_i == 0 else T.BDR
            c1 = ws.cell(r, 1, node_label)
            c1.font = T.F_BOLD; c1.alignment = Alignment(horizontal="center", vertical="center"); c1.border = bdr; c1.fill = T.WHITE_FILL
            c2 = ws.cell(r, 2, disp)
            c2.font = T.F_BAD if tag == "weak" else (T.F_BOLD if tag == "core" else T.F_DATA)
            c2.alignment = Alignment(horizontal="left", vertical="center"); c2.border = bdr; c2.fill = T.WHITE_FILL
            c3 = ws.cell(r, 3, cat)
            c3.font = T.F_GRAY; c3.alignment = Alignment(horizontal="center", vertical="center"); c3.border = bdr; c3.fill = T.WHITE_FILL
            c4 = ws.cell(r, 4, a_amt / 10000.0)
            c4.font = T.F_BOLD if tag == "core" else T.F_DATA; c4.number_format = "0.0"; c4.alignment = Alignment(horizontal="right", vertical="center"); c4.border = bdr; c4.fill = T.MAIN_FILL
            c5 = ws.cell(r, 5, a_c)
            c5.font = T.F_BAD if tag == "weak" else (T.F_BOLD if tag == "core" else T.F_DATA)
            c5.number_format = "+0.000;-0.000;0.000"; c5.alignment = Alignment(horizontal="right", vertical="center"); c5.border = bdr; c5.fill = T.MAIN_FILL
            c6 = ws.cell(r, 6, f"=E{r}/$E${sub_r}")
            c6.font = T.F_BAD if tag == "weak" else (T.F_BOLD if tag == "core" else T.F_DATA)
            c6.number_format = "0.0%"; c6.alignment = Alignment(horizontal="right", vertical="center"); c6.border = bdr; c6.fill = T.MAIN_FILL
            c7 = ws.cell(r, 7, b_c)
            c7.font = T.F_GRAY; c7.number_format = "+0.000;-0.000;0.000"; c7.alignment = Alignment(horizontal="right", vertical="center"); c7.border = bdr; c7.fill = T.WHITE_FILL
            diff = a_c - b_c
            c8 = ws.cell(r, 8, f"=E{r}-G{r}")
            c8.font = T.F_GOOD if diff >= 0.008 else (T.F_BAD if diff <= -0.008 else T.F_DATA)
            c8.number_format = "+0.000;-0.000;0.000"; c8.alignment = Alignment(horizontal="right", vertical="center"); c8.border = bdr; c8.fill = T.WHITE_FILL
            r += 1

        other_a = tot_a - sum_a_check
        other_c = tot_c - sum_c_check
        other_bc = tot_bc - sum_bc_check
        if abs((sum_a_check + other_a) - tot_a) > 1e-6 or abs((sum_c_check + other_c) - tot_c) > 1e-6:
            raise AssertionError(f"Conservation check failed in node {node_label}")

        ws.row_dimensions[r].height = 20
        for ci, val, fmt, align in [
            (1, node_label, None, "center"),
            (2, "其余常规/特权/推送礼包合计", None, "left"),
            (3, "常规底盘", None, "center"),
            (4, other_a / 10000.0, "0.0", "right"),
            (5, other_c, "+0.000;-0.000;0.000", "right"),
            (6, f"=E{r}/$E${sub_r}", "0.0%", "right"),
            (7, other_bc, "+0.000;-0.000;0.000", "right"),
            (8, f"=E{r}-G{r}", "+0.000;-0.000;0.000", "right"),
        ]:
            cell = ws.cell(r, ci, val)
            cell.font = T.F_GRAY
            cell.alignment = Alignment(horizontal=align, vertical="center")
            cell.border = T.BDR
            cell.fill = T.WHITE_FILL
            if fmt:
                cell.number_format = fmt
        r += 1

        ws.row_dimensions[r].height = 22
        tot_diff = tot_c - tot_bc
        for ci, val, fmt, align, font in [
            (1, node_label, None, "center", T.F_BOLD),
            (2, f"{node_label} 节点合计", None, "left", T.F_BOLD),
            (3, "节点汇总", None, "center", T.F_BOLD),
            (4, f"=SUM(D{start_r}:D{r-1})", "0.0", "right", T.F_BOLD),
            (5, f"=SUM(E{start_r}:E{r-1})", "+0.000;-0.000;0.000", "right", T.F_BOLD),
            (6, f"=SUM(F{start_r}:F{r-1})", "0.0%", "right", T.F_BOLD),
            (7, f"=SUM(G{start_r}:G{r-1})", "+0.000;-0.000;0.000", "right", T.F_GRAY),
            (8, f"=E{r}-G{r}", "+0.000;-0.000;0.000", "right", T.F_GOOD if tot_diff >= 0.01 else (T.F_BAD if tot_diff <= -0.01 else T.F_BOLD)),
        ]:
            cell = ws.cell(r, ci, val)
            cell.font = font
            cell.alignment = Alignment(horizontal=align, vertical="center")
            cell.border = T.BDR_SUB
            cell.fill = T.SUB_FILL
            if fmt:
                cell.number_format = fmt
        ws.merge_cells(start_row=start_r, start_column=1, end_row=r, end_column=1)
        r += 1

    raw_start = r + 2
    ws.cell(raw_start, 1, table_b_title).font = T.F_SEC
    ws.row_dimensions[raw_start].height = 22
    raw_hdr_r = raw_start + 1
    ws.row_dimensions[raw_hdr_r].height = 26
    for ci, h in enumerate(raw_header, 1):
        c = ws.cell(raw_hdr_r, ci, h)
        c.font = T.F_HDR; c.fill = T.BLUE_HDR
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = T.BDR

    for ri, row in enumerate(raw_rows, raw_hdr_r + 1):
        ws.row_dimensions[ri].height = 19
        is_ref = ref_group_keyword in row[0]
        for ci, val in enumerate(row, 1):
            c = ws.cell(ri, ci)
            c.border = T.BDR; c.fill = T.WHITE_FILL
            c.font = T.F_GRAY if is_ref else T.F_DATA
            if ci in {1, 2}:
                c.value = main_label if main_group_keyword in val else (ref_label if ref_group_keyword in val else val)
                c.alignment = Alignment(horizontal="center" if ci == 1 else "left", vertical="center")
            else:
                c.value = float(val) if val != "" else 0.0
                c.alignment = Alignment(horizontal="right", vertical="center")
                if ci == 3:
                    c.number_format = "0.00"
                elif ci == 5:
                    c.number_format = "0.0%"
                elif ci in {4, 6, 7, 8, 9, 10}:
                    c.number_format = "0.0000"
                else:
                    c.number_format = "#,##0"

    for ci, w in [(1, 13), (2, 28), (3, 12), (4, 15), (5, 15), (6, 12), (7, 15), (8, 13), (9, 13), (10, 14), (11, 13), (12, 13), (13, 13), (14, 15)]:
        ws.column_dimensions[get_column_letter(ci)].width = w
    return ws


def build_hero_percentile_sheet(
    wb: openpyxl.Workbook,
    sheet_name: str,
    title: str,
    meta: str,
    conclusions: Sequence[tuple[str, Sequence[Sequence[tuple[str, str]]]]],
    csv_path: str | Path,
    hero_a: str,
    hero_b: str,
    sheet_index: int | None = None,
    max_star: int = 14,
) -> Worksheet:
    """Build a side-by-side 2-hero VIP raw-level star percentile & saturation sheet.

    Expected CSV columns (matching sql/xiafangle_hero_window_star_percentile_by_vip_v41.sql):
      0:英雄名称, 1:VIP等级, 2:活跃总人数, 3:已拥有人数, 4:拥有率, 5:满星人数, 6:满星占活跃%,
      7:已拥有平均星级, 8:已拥有_P25, 9:已拥有_P50, 10:已拥有_P75, 11:已拥有_P90, 12:已拥有_P95, ...
    """
    T = DiagnosisTheme
    by_hero_vip: dict[tuple[str, str], dict[str, float]] = {}
    vip_order: list[str] = []
    raw_rows: list[list[str]] = []

    with open(csv_path, encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        raw_header = next(reader)
        for row in reader:
            raw_rows.append(row)
            hero, vip = row[0], row[1]
            if vip not in vip_order:
                vip_order.append(vip)
            by_hero_vip[(hero, vip)] = {
                "act": int(float(row[2])),
                "own": int(float(row[3])),
                "own_r": float(row[4]),
                "full_cnt": int(float(row[5])),
                "full_r": float(row[6]),
                "avg": float(row[7]) if row[7] else 0.0,
                "p25": float(row[8]) if row[8] else 0.0,
                "p50": float(row[9]) if row[9] else 0.0,
                "p75": float(row[10]) if row[10] else 0.0,
                "p90": float(row[11]) if row[11] else 0.0,
                "p95": float(row[12]) if row[12] else 0.0,
            }

    if sheet_name in wb.sheetnames:
        if sheet_index is None:
            sheet_index = wb.sheetnames.index(sheet_name)
        del wb[sheet_name]
    ws = wb.create_sheet(sheet_name, sheet_index)
    write_sheet_header(ws, title, meta)

    next_r = write_tree_conclusions(ws, conclusions, start_row=4)
    sec_r = next_r + 1
    ws.cell(sec_r, 1, f"表A：{hero_a} vs {hero_b} 按 VIP 等级原值星级分位与满星({max_star}星)饱和度对标（已拥有人群口径）").font = T.F_SEC
    ws.row_dimensions[sec_r].height = 22

    hdr1_r, hdr2_r = sec_r + 1, sec_r + 2
    ws.row_dimensions[hdr1_r].height = 24
    ws.row_dimensions[hdr2_r].height = 26

    for c_start, c_end, label, fill in [
        (1, 2, "分层基准", T.BLUE_HDR),
        (3, 9, f"{hero_a}（已拥有星级分位 & 满星率）", T.BLUE_HDR),
        (10, 16, f"{hero_b}（已拥有星级分位 & 满星率）", T.SUB_HDR),
        (17, 17, "空间差值", T.BLUE_HDR),
    ]:
        ws.merge_cells(start_row=hdr1_r, start_column=c_start, end_row=hdr1_r, end_column=c_end)
        for ci in range(c_start, c_end + 1):
            cell = ws.cell(hdr1_r, ci, label if ci == c_start else None)
            cell.font = T.F_HDR; cell.fill = fill; cell.border = T.BDR
            cell.alignment = Alignment(horizontal="center", vertical="center")

    sub_headers = [
        "VIP等级", "活跃人数",
        "拥有率", "均星", "P25", "P50", "P75", "P90", f"满{max_star}星%",
        "拥有率", "均星", "P25", "P50", "P75", "P90", f"满{max_star}星%",
        f"满星率差\n({hero_b[:2]}-{hero_a[:2]})",
    ]
    for ci, h in enumerate(sub_headers, 1):
        c = ws.cell(hdr2_r, ci, h)
        c.font = T.F_HDR
        c.fill = T.SUB_HDR if 10 <= ci <= 16 else T.BLUE_HDR
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = T.BDR

    r = hdr2_r + 1
    for vip in vip_order:
        a = by_hero_vip.get((hero_a, vip))
        b = by_hero_vip.get((hero_b, vip))
        if not a or not b:
            continue
        is_sum = vip == "汇总"
        vip_num = int(vip[1:]) if vip.startswith("V") and vip[1:].isdigit() else -1
        is_high = vip_num >= 10
        ws.row_dimensions[r].height = 21 if is_sum or is_high else 20
        bdr = T.BDR_SUB if is_sum else (T.BDR_TOP if vip_num == 10 else T.BDR)
        fill_base = T.SUB_FILL if is_sum else (T.MAIN_FILL if is_high else T.WHITE_FILL)

        c1 = ws.cell(r, 1, vip)
        c1.font = T.F_BOLD if is_sum or is_high else T.F_DATA
        c1.alignment = Alignment(horizontal="center", vertical="center"); c1.border = bdr; c1.fill = fill_base
        c2 = ws.cell(r, 2, a["act"])
        c2.font = T.F_BOLD if is_sum or is_high else T.F_DATA; c2.number_format = "#,##0"
        c2.alignment = Alignment(horizontal="right", vertical="center"); c2.border = bdr; c2.fill = fill_base

        for offset, rec, is_second in [(3, a, False), (10, b, True)]:
            vals = [
                (rec["own_r"], "0.0%"),
                (rec["avg"], "0.00"),
                (rec["p25"], "0.0"),
                (rec["p50"], "0.0"),
                (rec["p75"], "0.0"),
                (rec["p90"], "0.0"),
                (rec["full_r"], "0.0%"),
            ]
            for j, (v, fmt) in enumerate(vals):
                cell = ws.cell(r, offset + j, v)
                cell.number_format = fmt
                cell.alignment = Alignment(horizontal="right", vertical="center")
                cell.border = bdr
                cell.fill = fill_base
                if j == 6:
                    if not is_second and v >= 0.35:
                        cell.font = T.F_BAD
                    elif is_second and is_high and v < 0.45:
                        cell.font = T.F_GOOD
                    elif is_sum or is_high:
                        cell.font = T.F_BOLD
                    else:
                        cell.font = T.F_DATA
                else:
                    cell.font = T.F_BOLD if (is_sum or (is_high and j == 3)) else T.F_DATA

        diff_val = b["full_r"] - a["full_r"]
        c17 = ws.cell(r, 17, f"=P{r}-I{r}")
        c17.number_format = "+0.0%;-0.0%;0.0%"
        c17.alignment = Alignment(horizontal="right", vertical="center")
        c17.border = bdr
        c17.fill = fill_base
        c17.font = T.F_GOOD if diff_val <= -0.25 else (T.F_BOLD if is_sum else T.F_DATA)
        r += 1

    raw_start = r + 2
    ws.cell(raw_start, 1, "表B：完整原始星级分位底数（含 P95 与全活跃口径分位）").font = T.F_SEC
    ws.row_dimensions[raw_start].height = 22
    raw_hdr_r = raw_start + 1
    ws.row_dimensions[raw_hdr_r].height = 26
    for ci, h in enumerate(raw_header, 1):
        c = ws.cell(raw_hdr_r, ci, h)
        c.font = T.F_HDR; c.fill = T.BLUE_HDR
        c.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        c.border = T.BDR

    for ri, row in enumerate(raw_rows, raw_hdr_r + 1):
        ws.row_dimensions[ri].height = 19
        for ci, val in enumerate(row, 1):
            c = ws.cell(ri, ci)
            c.border = T.BDR; c.fill = T.WHITE_FILL; c.font = T.F_DATA
            if ci in {1, 2}:
                c.value = val
                c.alignment = Alignment(horizontal="center" if ci == 2 else "left", vertical="center")
            else:
                c.value = float(val) if val != "" else 0.0
                c.alignment = Alignment(horizontal="right", vertical="center")
                if ci in {3, 4, 6}:
                    c.number_format = "#,##0"
                elif ci in {5, 7}:
                    c.number_format = "0.0%"
                elif ci == 8:
                    c.number_format = "0.00"
                else:
                    c.number_format = "0.0"

    for ci, w in [
        (1, 10), (2, 11),
        (3, 9), (4, 8), (5, 7), (6, 7), (7, 7), (8, 7), (9, 10),
        (10, 9), (11, 8), (12, 7), (13, 7), (14, 7), (15, 7), (16, 10),
        (17, 12), (18, 10),
    ]:
        ws.column_dimensions[get_column_letter(ci)].width = w
    return ws


def _blend_hex(target_hex: str, ratio: float, base_hex: str = "FFFFFF") -> str:
    """Linearly blend base_hex toward target_hex by ratio in [0, 1]."""
    t = max(0.0, min(1.0, float(ratio)))
    if t <= 0.0:
        return base_hex
    b_r, b_g, b_b = int(base_hex[0:2], 16), int(base_hex[2:4], 16), int(base_hex[4:6], 16)
    t_r, t_g, t_b = int(target_hex[0:2], 16), int(target_hex[2:4], 16), int(target_hex[4:6], 16)
    r = round(b_r + (t_r - b_r) * t)
    g = round(b_g + (t_g - b_g) * t)
    b = round(b_b + (t_b - b_b) * t)
    return f"{r:02X}{g:02X}{b:02X}"


def _diverging_style(val: float | None, max_abs: float) -> tuple[PatternFill, Font]:
    """Return solid red (negative) or blue (positive) diverging fill and legible font."""
    T = DiagnosisTheme
    if val is None or abs(val) < 1e-9 or max_abs <= 0:
        return T.WHITE_FILL, T.F_DATA
    intensity = min(1.0, abs(val) / max_abs)
    if val < 0:
        color = _blend_hex("E06666", 0.20 + 0.70 * intensity)
        font = Font(name=T.FONT_NAME, size=9, bold=intensity >= 0.45, color="7F0000" if intensity < 0.75 else "FFFFFF")
    else:
        color = _blend_hex("4472C4", 0.18 + 0.67 * intensity)
        font = Font(name=T.FONT_NAME, size=9, bold=intensity >= 0.45, color="1F4E79" if intensity < 0.75 else "FFFFFF")
    return PatternFill("solid", fgColor=color), font


def _normalize_day_map(raw: dict[Any, float]) -> dict[int, float]:
    """Convert JSON string keys or int keys into int day indices."""
    return {int(k): float(v) for k, v in raw.items() if v is not None}


def build_timeline_gantt_sheet(
    wb: openpyxl.Workbook,
    sheet_name: str,
    days: int,
    retention_blocks: Sequence[dict[str, Any]] = (),
    retention_diff: dict[str, str] | None = None,
    ltv_groups: Sequence[dict[str, Any]] = (),
    ltv_step_diff: dict[str, str] | None = None,
    day_headers: dict[int | str, str] | None = None,
    callouts: Sequence[dict[str, Any]] = (),
    gantt_rows: Sequence[dict[str, Any]] = (),
    sheet_index: int | None = None,
) -> Worksheet:
    """Build View 1 ('LTV&活动'): unified day-axis timeline aligning retention, LTV, and Gantt events.

    Structure (Columns C..{2+days} = Day 1..N):
      - Rows 1-2: Dark header bar (Day numbers + '第1天' / custom season labels like 'S2第1天').
      - Retention section: each cohort's paid retention & auto-formula daily decay + diverging diff row.
      - LTV section: per side (benchmark & target), 3 aligned blocks:
          LTV (absolute) -> LTV倍数 (=day/D1) -> LTV阶梯倍率 (=day/prev_day) + diverging step-diff row.
      - Callout row: concise 1-line notes placed right below anomalous day columns.
      - Gantt schedule section: color bars merged across exact start..end day columns.
    """
    T = DiagnosisTheme
    if sheet_name in wb.sheetnames:
        if sheet_index is None:
            sheet_index = wb.sheetnames.index(sheet_name)
        del wb[sheet_name]
    ws = wb.create_sheet(sheet_name, sheet_index)
    ws.views.sheetView[0].showGridLines = True

    dark_hdr = PatternFill("solid", fgColor="1F2937")
    ref_fill = PatternFill("solid", fgColor="EDF4FC")
    f_hdr_s = Font(name=T.FONT_NAME, size=9, bold=True, color="FFFFFF")
    f_lbl_s = Font(name=T.FONT_NAME, size=9, bold=True, color="1F2937")
    f_sub_s = Font(name=T.FONT_NAME, size=9, bold=False, color="333333")
    f_num_s = Font(name=T.FONT_NAME, size=9, bold=False, color="000000")
    f_step_s = Font(name=T.FONT_NAME, size=9, bold=True, color="000000")
    f_note_s = Font(name=T.FONT_NAME, size=9, bold=False, color="1F2937")

    norm_day_headers = {int(k): str(v) for k, v in (day_headers or {}).items()}

    # Rows 1-2: Unified day axis header
    ws.row_dimensions[1].height = 19
    ws.row_dimensions[2].height = 20
    for rr in (1, 2):
        for ci in (1, 2):
            c = ws.cell(rr, ci, "首日充值" if (rr == 2 and ci == 2) else None)
            c.fill = dark_hdr; c.font = f_hdr_s; c.border = T.BDR
            c.alignment = Alignment(horizontal="center", vertical="center")
    for d in range(1, days + 1):
        ci = 2 + d
        c1 = ws.cell(1, ci, d)
        c1.fill = dark_hdr; c1.font = f_hdr_s; c1.border = T.BDR
        c1.alignment = Alignment(horizontal="center", vertical="center")
        c2 = ws.cell(2, ci, norm_day_headers.get(d, f"第{d}天"))
        c2.fill = dark_hdr; c2.font = f_hdr_s; c2.border = T.BDR
        c2.alignment = Alignment(horizontal="center", vertical="center")

    r = 3

    # ================= Block 1: Retention & Daily Decay =================
    decay_row_by_label: dict[str, tuple[int, dict[int, float]]] = {}
    if retention_blocks:
        # Group by side (is_ref) so each side renders retention rows then decay rows cleanly
        ret_sides: list[tuple[bool, list[dict[str, Any]]]] = []
        for blk in retention_blocks:
            is_ref = bool(blk.get("is_ref", False))
            if not ret_sides or ret_sides[-1][0] != is_ref:
                ret_sides.append((is_ref, [blk]))
            else:
                ret_sides[-1][1].append(blk)

        for is_ref, side_blks in ret_sides:
            fill_row = ref_fill if is_ref else T.WHITE_FILL
            ret_rows: list[tuple[dict[str, Any], int, dict[int, float]]] = []
            ret_start = r
            for blk in side_blks:
                vals = _normalize_day_map(blk.get("values", {}))
                ws.row_dimensions[r].height = 19
                c1 = ws.cell(r, 1, blk.get("group", "付费留存"))
                c1.font = f_lbl_s; c1.fill = fill_row; c1.border = T.BDR; c1.alignment = Alignment(horizontal="left", vertical="center")
                c2 = ws.cell(r, 2, blk["label"])
                c2.font = f_sub_s; c2.fill = fill_row; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
                for d in range(1, days + 1):
                    c = ws.cell(r, 2 + d, vals.get(d))
                    c.font = f_num_s; c.fill = fill_row; c.border = T.BDR
                    c.alignment = Alignment(horizontal="right", vertical="center")
                    if d in vals:
                        c.number_format = "0.00%"
                ret_rows.append((blk, r, vals))
                r += 1
            if len(ret_rows) > 1:
                ws.merge_cells(start_row=ret_start, start_column=1, end_row=r - 1, end_column=1)

            decay_blks = [(blk, rr, vals) for blk, rr, vals in ret_rows if blk.get("show_decay", True)]
            if decay_blks:
                dec_start = r
                for blk, src_r, vals in decay_blks:
                    ws.row_dimensions[r].height = 19
                    dec_name = blk.get("decay_group", f"{blk.get('group', '付费留存')}衰减")
                    c1 = ws.cell(r, 1, dec_name)
                    c1.font = f_lbl_s; c1.fill = fill_row; c1.border = T.BDR; c1.alignment = Alignment(horizontal="left", vertical="center")
                    c2 = ws.cell(r, 2, blk["label"])
                    c2.font = f_sub_s; c2.fill = fill_row; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
                    decay_vals: dict[int, float] = {}
                    prev_d: int | None = None
                    for d in range(1, days + 1):
                        c = ws.cell(r, 2 + d)
                        c.font = f_num_s; c.fill = fill_row; c.border = T.BDR
                        c.alignment = Alignment(horizontal="right", vertical="center")
                        if d in vals:
                            if prev_d is not None:
                                col_cur = get_column_letter(2 + d)
                                col_prev = get_column_letter(2 + prev_d)
                                c.value = f"={col_cur}{src_r}-{col_prev}{src_r}"
                                c.number_format = "0.00%"
                                decay_vals[d] = vals[d] - vals[prev_d]
                            prev_d = d
                    decay_row_by_label[blk["label"]] = (r, decay_vals)
                    r += 1
                if len(decay_blks) > 1:
                    ws.merge_cells(start_row=dec_start, start_column=1, end_row=r - 1, end_column=1)

        if retention_diff and retention_diff["main"] in decay_row_by_label and retention_diff["ref"] in decay_row_by_label:
            m_r, m_vals = decay_row_by_label[retention_diff["main"]]
            ref_r, ref_vals = decay_row_by_label[retention_diff["ref"]]
            diffs = {d: m_vals[d] - ref_vals[d] for d in range(1, days + 1) if d in m_vals and d in ref_vals}
            max_abs = max((abs(v) for v in diffs.values()), default=0.05) or 0.05
            ws.row_dimensions[r].height = 19
            c1 = ws.cell(r, 1, retention_diff.get("title", "留存衰减差"))
            c1.font = f_lbl_s; c1.fill = T.WHITE_FILL; c1.border = T.BDR_SUB; c1.alignment = Alignment(horizontal="left", vertical="center")
            c2 = ws.cell(r, 2, f"{retention_diff['main']}-{retention_diff['ref']}")
            c2.font = T.F_GRAY; c2.fill = T.WHITE_FILL; c2.border = T.BDR_SUB; c2.alignment = Alignment(horizontal="center", vertical="center")
            for d in range(1, days + 1):
                col_l = get_column_letter(2 + d)
                c = ws.cell(r, 2 + d)
                c.border = T.BDR_SUB; c.alignment = Alignment(horizontal="right", vertical="center")
                if d in diffs:
                    c.value = f"={col_l}{m_r}-{col_l}{ref_r}"
                    c.number_format = "+0.00;-0.00;0.00"
                    fill_d, font_d = _diverging_style(diffs[d], max_abs)
                    c.fill = fill_d; c.font = font_d
                else:
                    c.fill = T.WHITE_FILL; c.font = f_num_s
            r += 1

    # ================= Block 2: LTV / Cumulative Mult / Step Mult =================
    step_row_by_label: dict[str, tuple[int, dict[int, float]]] = {}
    for grp in ltv_groups:
        side = grp.get("side", "")
        is_ref = bool(grp.get("is_ref", False))
        fill_row = ref_fill if is_ref else T.WHITE_FILL
        series_list = grp.get("series", [])
        if not series_list:
            continue

        ltv_meta: list[tuple[str, int, dict[int, float]]] = []
        # 2a. Absolute LTV
        ltv_start = r
        for s in series_list:
            vals = _normalize_day_map(s.get("values", {}))
            ws.row_dimensions[r].height = 19
            c1 = ws.cell(r, 1, f"LTV-{side}" if is_ref and side else "LTV")
            c1.font = f_lbl_s; c1.fill = fill_row; c1.border = T.BDR; c1.alignment = Alignment(horizontal="left", vertical="center")
            c2 = ws.cell(r, 2, s["label"])
            c2.font = f_sub_s; c2.fill = fill_row; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
            for d in range(1, days + 1):
                c = ws.cell(r, 2 + d, vals.get(d))
                c.font = f_num_s; c.fill = fill_row; c.border = T.BDR
                c.alignment = Alignment(horizontal="right", vertical="center")
                if d in vals:
                    c.number_format = "0.00"
            ltv_meta.append((s["label"], r, vals))
            r += 1
        if len(ltv_meta) > 1:
            ws.merge_cells(start_row=ltv_start, start_column=1, end_row=r - 1, end_column=1)

        # 2b. Cumulative Multiplier (Dn / D1)
        mult_start = r
        for label, src_r, vals in ltv_meta:
            ws.row_dimensions[r].height = 19
            c1 = ws.cell(r, 1, f"LTV倍数-{side}" if is_ref and side else "LTV倍数")
            c1.font = f_lbl_s; c1.fill = fill_row; c1.border = T.BDR; c1.alignment = Alignment(horizontal="left", vertical="center")
            c2 = ws.cell(r, 2, label)
            c2.font = f_sub_s; c2.fill = fill_row; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
            has_d1 = 1 in vals and vals[1] > 0
            for d in range(1, days + 1):
                col_l = get_column_letter(2 + d)
                c = ws.cell(r, 2 + d)
                c.font = f_num_s; c.fill = fill_row; c.border = T.BDR
                c.alignment = Alignment(horizontal="right", vertical="center")
                if has_d1 and d in vals:
                    c.value = f"={col_l}{src_r}/$C{src_r}"
                    c.number_format = "0.00"
            r += 1
        if len(ltv_meta) > 1:
            ws.merge_cells(start_row=mult_start, start_column=1, end_row=r - 1, end_column=1)

        # 2c. Step Multiplier (1.xx = Dn / D_{n-1})
        step_start = r
        for label, src_r, vals in ltv_meta:
            ws.row_dimensions[r].height = 19
            c1 = ws.cell(r, 1, f"LTV阶梯倍率-{side}" if is_ref and side else "LTV阶梯倍率")
            c1.font = f_lbl_s; c1.fill = fill_row; c1.border = T.BDR; c1.alignment = Alignment(horizontal="left", vertical="center")
            c2 = ws.cell(r, 2, label)
            c2.font = f_sub_s; c2.fill = fill_row; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
            step_vals: dict[int, float] = {}
            for d in range(1, days + 1):
                c = ws.cell(r, 2 + d)
                c.font = f_step_s; c.fill = fill_row; c.border = T.BDR
                c.alignment = Alignment(horizontal="right", vertical="center")
                if d >= 2 and d in vals and (d - 1) in vals and vals[d - 1] > 0:
                    col_cur = get_column_letter(2 + d)
                    col_prev = get_column_letter(2 + d - 1)
                    c.value = f"={col_cur}{src_r}/{col_prev}{src_r}"
                    c.number_format = "0.00"
                    step_vals[d] = vals[d] / vals[d - 1]
            step_row_by_label[label] = (r, step_vals)
            r += 1
        if len(ltv_meta) > 1:
            ws.merge_cells(start_row=step_start, start_column=1, end_row=r - 1, end_column=1)

    if ltv_step_diff and ltv_step_diff["main"] in step_row_by_label and ltv_step_diff["ref"] in step_row_by_label:
        m_r, m_vals = step_row_by_label[ltv_step_diff["main"]]
        ref_r, ref_vals = step_row_by_label[ltv_step_diff["ref"]]
        diffs = {d: m_vals[d] - ref_vals[d] for d in range(2, days + 1) if d in m_vals and d in ref_vals}
        max_abs = max((abs(v) for v in diffs.values()), default=0.05) or 0.05
        ws.row_dimensions[r].height = 20
        c1 = ws.cell(r, 1, ltv_step_diff.get("title", "阶梯倍率差"))
        c1.font = f_lbl_s; c1.fill = T.WHITE_FILL; c1.border = T.BDR_SUB; c1.alignment = Alignment(horizontal="left", vertical="center")
        c2 = ws.cell(r, 2, f"{ltv_step_diff['main']}-{ltv_step_diff['ref']}")
        c2.font = T.F_GRAY; c2.fill = T.WHITE_FILL; c2.border = T.BDR_SUB; c2.alignment = Alignment(horizontal="center", vertical="center")
        for d in range(1, days + 1):
            col_l = get_column_letter(2 + d)
            c = ws.cell(r, 2 + d)
            c.border = T.BDR_SUB; c.alignment = Alignment(horizontal="right", vertical="center")
            if d in diffs:
                c.value = f"={col_l}{m_r}-{col_l}{ref_r}"
                c.number_format = "+0.00;-0.00;0.00"
                fill_d, font_d = _diverging_style(diffs[d], max_abs)
                c.fill = fill_d; c.font = font_d
            else:
                c.fill = T.WHITE_FILL; c.font = f_num_s
        r += 1

    # ================= Inline Milestone Callouts =================
    if callouts:
        ws.row_dimensions[r].height = 20
        ws.cell(r, 1, "拐点批注").font = T.F_GRAY
        ws.cell(r, 1).alignment = Alignment(horizontal="left", vertical="center")
        tone_fills = {
            "good": PatternFill("solid", fgColor="E2EFDA"),
            "bad": PatternFill("solid", fgColor="FCE4D6"),
            "neutral": PatternFill("solid", fgColor="F2F6FC"),
        }
        for note in callouts:
            s_d = max(1, min(days, int(note["start_day"])))
            e_d = max(s_d, min(days, int(note["end_day"])))
            c_start, c_end = 2 + s_d, 2 + e_d
            if c_end > c_start:
                ws.merge_cells(start_row=r, start_column=c_start, end_row=r, end_column=c_end)
            fill_n = tone_fills.get(note.get("tone", "neutral"), tone_fills["neutral"])
            for ci in range(c_start, c_end + 1):
                cell = ws.cell(r, ci, note["text"] if ci == c_start else None)
                cell.fill = fill_n; cell.font = f_note_s; cell.border = T.BDR
                cell.alignment = Alignment(horizontal="left", vertical="center", wrap_text=False)
        r += 1

    # ================= Block 3: Aligned Activity Gantt Schedule =================
    if gantt_rows:
        gantt_start = r
        cat_spans: list[tuple[str, int, int]] = []
        for g_row in gantt_rows:
            ws.row_dimensions[r].height = 19
            cat = str(g_row.get("category", ""))
            if cat_spans and cat_spans[-1][0] == cat:
                cat_spans[-1] = (cat, cat_spans[-1][1], r)
            else:
                cat_spans.append((cat, r, r))

            c1 = ws.cell(r, 1, "活动")
            c1.font = f_lbl_s; c1.fill = T.WHITE_FILL; c1.border = T.BDR; c1.alignment = Alignment(horizontal="center", vertical="center")
            c2 = ws.cell(r, 2, cat)
            c2.font = f_sub_s; c2.fill = T.WHITE_FILL; c2.border = T.BDR; c2.alignment = Alignment(horizontal="center", vertical="center")
            for d in range(1, days + 1):
                c = ws.cell(r, 2 + d)
                c.fill = T.WHITE_FILL; c.border = T.BDR

            for bar in g_row.get("bars", []):
                s_d = max(1, min(days, int(bar["start"])))
                e_d = max(s_d, min(days, int(bar["end"])))
                c_start, c_end = 2 + s_d, 2 + e_d
                if c_end > c_start:
                    ws.merge_cells(start_row=r, start_column=c_start, end_row=r, end_column=c_end)
                bar_fill = PatternFill("solid", fgColor=str(bar.get("color", "BDD7EE")).lstrip("#"))
                bar_font = Font(name=T.FONT_NAME, size=9, bold=bool(bar.get("bold", False)), color="1F2937")
                for ci in range(c_start, c_end + 1):
                    cell = ws.cell(r, ci, bar["name"] if ci == c_start else None)
                    cell.fill = bar_fill; cell.font = bar_font; cell.border = T.BDR
                    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=False)
            r += 1

        if r - 1 > gantt_start:
            ws.merge_cells(start_row=gantt_start, start_column=1, end_row=r - 1, end_column=1)
        for cat, s_r, e_r in cat_spans:
            if cat and e_r > s_r:
                ws.merge_cells(start_row=s_r, start_column=2, end_row=e_r, end_column=2)

    ws.column_dimensions["A"].width = 16
    ws.column_dimensions["B"].width = 12
    for d in range(1, days + 1):
        ws.column_dimensions[get_column_letter(2 + d)].width = 8.2
    ws.freeze_panes = "C3"
    return ws


def build_mirrored_stage_matrix_sheet(
    wb: openpyxl.Workbook,
    sheet_name: str,
    stages: Sequence[str],
    left_side: dict[str, Any],
    right_side: dict[str, Any],
    focus_stage: str | None = None,
    metric_mode: str = "share",
    sheet_index: int | None = None,
) -> Worksheet:
    """Build View 2: mirrored benchmark-vs-target stage payment heatmap matrix.

    Top 3 macro anchor rows on BOTH sides:
      - Row 4 '倍率' (stage step multiplier 1.xx, live Excel formula)
      - Row 5 '倍数' (cumulative multiplier Dn/D1, live Excel formula)
      - Row 6 '总计' (stage total revenue #,##0)
    Rows 7+: payment items sorted descending by focus_stage (boxed with dark frame).

    metric_mode choices (all computed cleanly from raw stage revenue dicts):
      - 'share'          : 付费金额占比 (item_amt / stage_total, 0.00%)
      - 'ltv_delta'      : LTV增量(元) (item_amt / cohort_users, 0.00)
      - 'mult_delta'     : LTV倍率增量(阶梯) (stage j>=1: item_amt / prev_cum_total; stage 0: item_amt / d1_total)
      - 'cum_mult_delta' : LTV累计倍数增量 (item_amt / d1_total, sums vertically to stage cumulative delta)
    """
    T = DiagnosisTheme
    mode_meta = {
        "share": ("付费金额占比", "0.00%"),
        "ltv_delta": ("LTV增量(元)", "0.00"),
        "mult_delta": ("LTV倍率增量(阶梯)", "+0.000;-0.000;0.000"),
        "cum_mult_delta": ("LTV累计倍数增量", "+0.000;-0.000;0.000"),
    }
    if metric_mode not in mode_meta:
        raise ValueError(f"Unsupported metric_mode: {metric_mode}. Choose from {list(mode_meta)}")
    mode_title, val_fmt = mode_meta[metric_mode]

    if sheet_name in wb.sheetnames:
        if sheet_index is None:
            sheet_index = wb.sheetnames.index(sheet_name)
        del wb[sheet_name]
    ws = wb.create_sheet(sheet_name, sheet_index)
    ws.views.sheetView[0].showGridLines = True

    n_stages = len(stages)
    if n_stages == 0:
        raise ValueError("stages must be non-empty")
    focus_idx = stages.index(focus_stage) if focus_stage in stages else n_stages - 1

    f_blk = Font(name=T.FONT_NAME, size=10, bold=True, color="1F2937")
    f_hdr = Font(name=T.FONT_NAME, size=9, bold=True, color="1F2937")
    f_num = Font(name=T.FONT_NAME, size=9, bold=False, color="000000")
    f_bold = Font(name=T.FONT_NAME, size=9, bold=True, color="000000")
    f_red = Font(name=T.FONT_NAME, size=9, bold=True, color="C00000")

    box_side = Side(border_style="medium", color="262626")
    left_hdr_fill = PatternFill("solid", fgColor="D9E1F2")
    right_hdr_fill = PatternFill("solid", fgColor="FCE4D6")
    top_band_fill = PatternFill("solid", fgColor="F8FAFC")

    ws.row_dimensions[1].height = 22
    ws.row_dimensions[2].height = 19
    ws.row_dimensions[3].height = 20
    ws.row_dimensions[4].height = 19
    ws.row_dimensions[5].height = 19
    ws.row_dimensions[6].height = 20

    def _render_side(side_cfg: dict[str, Any], col_offset: int, stage_hex: str, sum_hex: str, title_fill: PatternFill) -> int:
        name = str(side_cfg["name"])
        notes: dict[str, str] = side_cfg.get("stage_notes", {})
        items_raw: dict[str, dict[str, float]] = side_cfg.get("items", {})
        cohort_users = float(side_cfg.get("cohort_users", 0) or 0)
        if metric_mode == "ltv_delta" and cohort_users <= 0:
            raise ValueError(f"cohort_users > 0 required for metric_mode='ltv_delta' on side '{name}'")

        stage_totals = [sum(float(m.get(st, 0.0)) for m in items_raw.values()) for st in stages]
        grand_total = sum(stage_totals)
        d1_total = stage_totals[0] if stage_totals else 0.0
        cum_totals: list[float] = []
        running = 0.0
        for st_tot in stage_totals:
            running += st_tot
            cum_totals.append(running)

        lbl_col = col_offset
        first_st_col = col_offset + 1
        last_st_col = col_offset + n_stages
        sum_col = col_offset + n_stages + 1
        focus_col = first_st_col + focus_idx

        # Row 1: Side title & metric title banner
        c_name = ws.cell(1, lbl_col, f"【{name}】")
        c_name.font = f_blk; c_name.fill = title_fill; c_name.border = T.BDR
        c_name.alignment = Alignment(horizontal="left", vertical="center")
        ws.merge_cells(start_row=1, start_column=first_st_col, end_row=1, end_column=sum_col)
        for ci in range(first_st_col, sum_col + 1):
            c = ws.cell(1, ci, mode_title if ci == first_st_col else None)
            c.font = f_blk; c.fill = title_fill; c.border = T.BDR
            c.alignment = Alignment(horizontal="center", vertical="center")

        # Row 2: Notes
        c_n = ws.cell(2, lbl_col, "备注")
        c_n.font = f_hdr; c_n.fill = top_band_fill; c_n.border = T.BDR; c_n.alignment = Alignment(horizontal="left", vertical="center")
        for idx_s, st in enumerate(stages):
            c = ws.cell(2, first_st_col + idx_s, notes.get(st, ""))
            c.font = f_hdr; c.fill = top_band_fill; c.border = T.BDR; c.alignment = Alignment(horizontal="center", vertical="center")
        ws.cell(2, sum_col, "").fill = top_band_fill; ws.cell(2, sum_col).border = T.BDR

        # Row 3: Stage headers
        c_t = ws.cell(3, lbl_col, "类型")
        c_t.font = f_hdr; c_t.fill = top_band_fill; c_t.border = T.BDR; c_t.alignment = Alignment(horizontal="left", vertical="center")
        for idx_s, st in enumerate(stages):
            c = ws.cell(3, first_st_col + idx_s, st)
            c.font = f_hdr; c.fill = top_band_fill; c.border = T.BDR; c.alignment = Alignment(horizontal="center", vertical="center")
        c_sh = ws.cell(3, sum_col, "汇总")
        c_sh.font = f_hdr; c_sh.fill = top_band_fill; c_sh.border = T.BDR; c_sh.alignment = Alignment(horizontal="center", vertical="center")

        # Row 4: 倍率 (step multiplier 1.xx), Row 5: 倍数 (cum multiplier Dn/D1), Row 6: 总计 (stage revenue)
        first_l = get_column_letter(first_st_col)
        last_l = get_column_letter(last_st_col)
        for rr, lbl in [(4, "倍率"), (5, "倍数"), (6, "总计")]:
            c = ws.cell(rr, lbl_col, lbl)
            c.font = f_bold; c.fill = top_band_fill if rr < 6 else T.SUB_FILL
            c.border = T.BDR_SUB if rr == 6 else T.BDR
            c.alignment = Alignment(horizontal="left", vertical="center")

        for idx_s, st_tot in enumerate(stage_totals):
            ci = first_st_col + idx_s
            col_l = get_column_letter(ci)
            prev_l = get_column_letter(ci - 1)

            # Row 4: step multiplier
            c4 = ws.cell(4, ci)
            c4.fill = top_band_fill; c4.border = T.BDR; c4.alignment = Alignment(horizontal="right", vertical="center")
            if idx_s >= 1 and cum_totals[idx_s - 1] > 0:
                c4.value = f"=SUM(${first_l}$6:{col_l}6)/SUM(${first_l}$6:{prev_l}6)"
                c4.number_format = "0.00"
                c4.font = f_red if idx_s == focus_idx else f_bold
            else:
                c4.font = f_num

            # Row 5: cumulative multiplier
            c5 = ws.cell(5, ci)
            c5.fill = top_band_fill; c5.border = T.BDR; c5.alignment = Alignment(horizontal="right", vertical="center")
            if d1_total > 0:
                c5.value = f"=SUM(${first_l}$6:{col_l}6)/${first_l}$6"
                c5.number_format = "0.00"
                c5.font = f_red if idx_s == focus_idx else f_bold
            else:
                c5.font = f_num

            # Row 6: stage total revenue
            c6 = ws.cell(6, ci, st_tot)
            c6.fill = T.SUB_FILL; c6.font = f_bold; c6.number_format = "#,##0"
            c6.border = T.BDR_SUB; c6.alignment = Alignment(horizontal="right", vertical="center")

        # Summary column on Rows 4-6
        for rr in (4, 5):
            ws.cell(rr, sum_col, "").fill = top_band_fill; ws.cell(rr, sum_col).border = T.BDR
        c6_sum = ws.cell(6, sum_col, f"=SUM({first_l}6:{last_l}6)")
        c6_sum.fill = T.SUB_FILL; c6_sum.font = f_bold; c6_sum.number_format = "#,##0"
        c6_sum.border = T.BDR_SUB; c6_sum.alignment = Alignment(horizontal="right", vertical="center")

        # Compute display values for all items
        computed_rows: list[tuple[str, list[float], float]] = []
        for item_name, st_map in items_raw.items():
            raw_amts = [float(st_map.get(st, 0.0)) for st in stages]
            item_tot = sum(raw_amts)
            if metric_mode == "share":
                vals = [raw_amts[i] / stage_totals[i] if stage_totals[i] > 0 else 0.0 for i in range(n_stages)]
                s_val = item_tot / grand_total if grand_total > 0 else 0.0
            elif metric_mode == "ltv_delta":
                vals = [raw_amts[i] / cohort_users for i in range(n_stages)]
                s_val = item_tot / cohort_users
            elif metric_mode == "mult_delta":
                vals = [
                    (raw_amts[0] / d1_total if d1_total > 0 else 0.0)
                    if i == 0
                    else (raw_amts[i] / cum_totals[i - 1] if cum_totals[i - 1] > 0 else 0.0)
                    for i in range(n_stages)
                ]
                s_val = item_tot / d1_total if d1_total > 0 else 0.0
            else:  # cum_mult_delta
                vals = [raw_amts[i] / d1_total if d1_total > 0 else 0.0 for i in range(n_stages)]
                s_val = item_tot / d1_total if d1_total > 0 else 0.0
            computed_rows.append((item_name, vals, s_val))

        # Sort descending by focus_stage value, then summary value
        computed_rows.sort(key=lambda x: (x[1][focus_idx], x[2]), reverse=True)

        max_stage_val = max((v for _, vals, _ in computed_rows for v in vals), default=1.0) or 1.0
        max_sum_val = max((sv for _, _, sv in computed_rows), default=1.0) or 1.0

        last_r = 6
        for idx_r, (item_name, vals, s_val) in enumerate(computed_rows, start=7):
            last_r = idx_r
            ws.row_dimensions[idx_r].height = 19
            c_lbl = ws.cell(idx_r, lbl_col, item_name)
            c_lbl.font = f_bold if s_val >= max_sum_val * 0.5 else f_num
            c_lbl.fill = T.WHITE_FILL; c_lbl.border = T.BDR
            c_lbl.alignment = Alignment(horizontal="left", vertical="center")

            for idx_s, v in enumerate(vals):
                ci = first_st_col + idx_s
                c = ws.cell(idx_r, ci, v)
                c.number_format = val_fmt
                c.alignment = Alignment(horizontal="right", vertical="center")
                c.border = T.BDR
                ratio = (v / max_stage_val) if v > 0 else 0.0
                c.fill = PatternFill("solid", fgColor=_blend_hex(stage_hex, 0.12 + 0.88 * ratio if ratio > 0 else 0.0))
                c.font = f_bold if ratio >= 0.45 else f_num

            c_sv = ws.cell(idx_r, sum_col)
            if metric_mode in {"ltv_delta", "cum_mult_delta"}:
                c_sv.value = f"=SUM({first_l}{idx_r}:{last_l}{idx_r})"
            else:
                c_sv.value = s_val
            c_sv.number_format = val_fmt
            c_sv.alignment = Alignment(horizontal="right", vertical="center")
            c_sv.border = T.BDR
            s_ratio = (s_val / max_sum_val) if s_val > 0 else 0.0
            c_sv.fill = PatternFill("solid", fgColor=_blend_hex(sum_hex, 0.12 + 0.85 * s_ratio if s_ratio > 0 else 0.0))
            c_sv.font = f_bold if s_ratio >= 0.45 else f_num

        # Draw crisp black box frame around focus_stage column (Row 6..last_r)
        for rr in range(6, last_r + 1):
            cell = ws.cell(rr, focus_col)
            cell.border = Border(
                left=box_side,
                right=box_side,
                top=box_side if rr == 6 else cell.border.top,
                bottom=box_side if rr == last_r else cell.border.bottom,
            )

        ws.column_dimensions[get_column_letter(lbl_col)].width = 16
        for ci in range(first_st_col, sum_col + 1):
            ws.column_dimensions[get_column_letter(ci)].width = 10.0
        return last_r

    _render_side(left_side, col_offset=1, stage_hex="63BE7B", sum_hex="5B9BD5", title_fill=left_hdr_fill)
    spacer_col = n_stages + 3
    ws.column_dimensions[get_column_letter(spacer_col)].width = 3.5
    _render_side(right_side, col_offset=spacer_col + 1, stage_hex="E67C73", sum_hex="F4B183", title_fill=right_hdr_fill)

    ws.freeze_panes = "A7"
    return ws


def _self_test() -> None:
    """Offline synthetic smoke test verifying all helpers and formula integrity."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)

        # 1. Test node-contrib builder
        node_csv = tmp_dir / "node.csv"
        with open(node_csv, "w", encoding="utf-8-sig", newline="") as f:
            w = csv.writer(f)
            w.writerow([
                "对比组", "付费小类", "D1_30_LTV", "D30总倍率贡献", "占D30总流水比例",
                "D6_14阶梯贡献", "D15_21阶梯贡献", "D22_30阶梯贡献", "D31_60阶梯贡献", "D60总倍率贡献",
                "D6_14金额", "D15_21金额", "D22_30金额", "D31_60金额(满60)",
            ])
            w.writerow(["S2前置后", "核心活动A", "10", "0.20", "0.50", "0.0800", "0.0500", "0.0300", "0.0200", "0.22", "800000", "500000", "300000", "200000"])
            w.writerow(["S2前置后", "常规底盘B", "10", "0.20", "0.50", "0.0200", "0.0500", "0.0700", "0.0800", "0.28", "200000", "500000", "700000", "800000"])
            w.writerow(["前置前", "核心活动A", "8", "0.18", "0.45", "0.0700", "0.0400", "0.0100", "0.0300", "0.20", "70000", "40000", "10000", "30000"])
            w.writerow(["前置前", "常规底盘B", "10", "0.22", "0.55", "0.0300", "0.0600", "0.0600", "0.0700", "0.30", "30000", "60000", "60000", "70000"])

        wb = load_or_create_workbook(tmp_dir / "test.xlsx")
        ws_n = build_node_contrib_sheet(
            wb=wb,
            sheet_name="6_测试节点拆解",
            title="测试节点拆解",
            meta="分析主体：角色维度（#user_id）",
            conclusions=[("1、测试结论", [[("核心活动贡献 ", "n"), ("+0.080", "g")]])],
            csv_path=node_csv,
            node_blocks=[("D6 ~ D14", "d6_14_c", "d6_14_a", [("核心活动A", "排期", ["核心活动A"], "core")])],
        )
        assert len(ws_n.merged_cells.ranges) == 1
        assert ws_n.cell(11, 4).value == "=SUM(D9:D10)"

        # 2. Test safe_insert_rows
        safe_insert_rows(ws_n, 9, amount=2)
        assert ws_n.cell(13, 4).value == "=SUM(D11:D12)"
        assert str(list(ws_n.merged_cells.ranges)[0]) == "A11:A13"

        # 3. Test hero-compare builder
        hero_csv = tmp_dir / "hero.csv"
        with open(hero_csv, "w", encoding="utf-8-sig", newline="") as f:
            w = csv.writer(f)
            w.writerow([
                "英雄名称", "VIP等级(进S2前)", "活跃总人数", "已拥有人数", "拥有率",
                "满星(14星)人数", "满星占活跃%", "已拥有平均星级",
                "已拥有_P25", "已拥有_P50", "已拥有_P75", "已拥有_P90", "已拥有_P95",
            ])
            w.writerow(["英雄甲", "汇总", "100", "80", "0.8000", "40", "0.4000", "11.50", "9.0", "12.0", "14.0", "14.0", "14.0"])
            w.writerow(["英雄甲", "V10", "10", "10", "1.0000", "8", "0.8000", "13.50", "13.0", "14.0", "14.0", "14.0", "14.0"])
            w.writerow(["英雄乙", "汇总", "100", "70", "0.7000", "10", "0.1000", "9.50", "8.0", "10.0", "11.0", "12.0", "13.0"])
            w.writerow(["英雄乙", "V10", "10", "10", "1.0000", "1", "0.1000", "11.80", "11.0", "12.0", "13.0", "13.0", "13.0"])

        ws_h = build_hero_percentile_sheet(
            wb=wb,
            sheet_name="7_测试英雄对比",
            title="测试英雄对比",
            meta="分析主体：角色维度（#user_id）",
            conclusions=[("1、英雄乙空间充裕", [[("V10 满星率仅 ", "n"), ("10.0%", "g")]])],
            csv_path=hero_csv,
            hero_a="英雄甲",
            hero_b="英雄乙",
        )
        assert ws_h.cell(10, 17).value == "=P10-I10"

        # 4. Test View 1: unified day-axis timeline + Gantt schedule
        ws_t = build_timeline_gantt_sheet(
            wb=wb,
            sheet_name="LTV&活动",
            days=6,
            day_headers={5: "S2第1天", 6: "第2天"},
            retention_blocks=[
                {"group": "付费留存-步步", "label": "2024-11", "values": {2: 0.82, 3: 0.68, 4: 0.63, 5: 0.58}, "is_ref": True},
                {"group": "付费留存", "label": "2026-11", "values": {2: 0.78, 3: 0.62, 4: 0.54, 5: 0.48}, "is_ref": False},
            ],
            retention_diff={"main": "2026-11", "ref": "2024-11"},
            ltv_groups=[
                {"side": "步步", "is_ref": True, "series": [{"label": "2024-11", "values": {1: 1.5, 2: 2.9, 3: 4.1, 4: 5.2, 5: 6.0, 6: 7.0}}]},
                {"side": "下方了", "is_ref": False, "series": [{"label": "2026-11", "values": {1: 1.6, 2: 3.1, 3: 4.3, 4: 5.4, 5: 6.1, 6: 6.7}}]},
            ],
            ltv_step_diff={"main": "2026-11", "ref": "2024-11"},
            callouts=[{"start_day": 5, "end_day": 6, "text": "S2开启后增速放缓", "tone": "bad"}],
            gantt_rows=[
                {"category": "开服比拼", "bars": [{"name": "图鉴比拼", "start": 2, "end": 3, "color": "BDD7EE"}, {"name": "S2赛季", "start": 5, "end": 6, "color": "F8CBAD"}]},
                {"category": "开服比拼", "bars": [{"name": "调整项", "start": 3, "end": 4, "color": "FFFF00", "bold": True}]},
            ],
        )
        assert ws_t.cell(2, 7).value == "S2第1天"
        assert ws_t.freeze_panes == "C3"

        # 5. Test View 2: mirrored stage payment heatmap matrix across share / ltv_delta / mult_delta
        stages = ["D1", "D2-7", "D8-14", "D25~38"]
        left_cfg = {
            "name": "步步",
            "cohort_users": 10000,
            "stage_notes": {"D25~38": "S2妮妮"},
            "items": {
                "赛季英雄": {"D1": 0, "D2-7": 100, "D8-14": 0, "D25~38": 4200},
                "探宝": {"D1": 0, "D2-7": 300, "D8-14": 2400, "D25~38": 300},
                "新人特惠": {"D1": 1800, "D2-7": 400, "D8-14": 100, "D25~38": 20},
            },
        }
        right_cfg = {
            "name": "下方了",
            "cohort_users": 10000,
            "stage_notes": {"D25~38": "S2雅典娜&萱萱"},
            "items": {
                "赛季英雄雅典娜": {"D1": 0, "D2-7": 0, "D8-14": 0, "D25~38": 3400},
                "新人特惠": {"D1": 4600, "D2-7": 3200, "D8-14": 980, "D25~38": 200},
                "抓小诡": {"D1": 0, "D2-7": 400, "D8-14": 1600, "D25~38": 50},
            },
        }
        ws_m_share = build_mirrored_stage_matrix_sheet(wb, "矩阵_占比", stages, left_cfg, right_cfg, focus_stage="D25~38", metric_mode="share")
        assert ws_m_share.cell(7, 1).value == "赛季英雄"
        assert ws_m_share.cell(7, 8).value == "赛季英雄雅典娜"
        assert ws_m_share.cell(4, 3).value == "=SUM($B$6:C6)/SUM($B$6:B6)"
        ws_m_ltv = build_mirrored_stage_matrix_sheet(wb, "矩阵_LTV增量", stages, left_cfg, right_cfg, focus_stage="D25~38", metric_mode="ltv_delta")
        assert ws_m_ltv.cell(7, 6).value == "=SUM(B7:E7)"
        ws_m_mult = build_mirrored_stage_matrix_sheet(wb, "矩阵_倍率增量", stages, left_cfg, right_cfg, focus_stage="D25~38", metric_mode="mult_delta")
        # Verify stage D25~38 mult_delta column sums cleanly to (step_mult - 1)
        left_d25_mult_sum = sum(ws_m_mult.cell(r_i, 5).value for r_i in range(7, 10))
        expected_step_inc = (4200 + 300 + 20) / (1800 + 800 + 2500)
        assert abs(left_d25_mult_sum - expected_step_inc) < 1e-9

        out_path = tmp_dir / "out.xlsx"
        wb.save(out_path)
        reloaded = openpyxl.load_workbook(out_path, rich_text=True)
        assert set(reloaded.sheetnames) == {
            "6_测试节点拆解", "7_测试英雄对比", "LTV&活动", "矩阵_占比", "矩阵_LTV增量", "矩阵_倍率增量"
        }
    print("xlsx_diagnosis_kit self-test PASSED")


def main(argv: Sequence[str] | None = None) -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test", action="store_true", help="Run offline synthetic self-test")
    sub = parser.add_subparsers(dest="cmd")

    p_hero = sub.add_parser("hero-compare", help="Build side-by-side 2-hero VIP percentile sheet")
    p_hero.add_argument("--csv", required=True)
    p_hero.add_argument("--xlsx", required=True)
    p_hero.add_argument("--sheet", required=True)
    p_hero.add_argument("--hero-a", required=True)
    p_hero.add_argument("--hero-b", required=True)
    p_hero.add_argument("--title", default="")
    p_hero.add_argument("--meta", default="分析主体：角色维度（#user_id，剔除内充账号）")
    p_hero.add_argument("--max-star", type=int, default=14)

    p_node = sub.add_parser("node-contrib", help="Build target-node mutually-exclusive contribution sheet")
    p_node.add_argument("--csv", required=True)
    p_node.add_argument("--config", required=True, help="JSON file defining node_blocks")
    p_node.add_argument("--xlsx", required=True)
    p_node.add_argument("--sheet", required=True)
    p_node.add_argument("--title", default="各目标节点对应排期活动付费效果拆解")
    p_node.add_argument("--meta", default="分析主体：角色维度（#user_id） | 消费口径（现金+代金券消费，剔除买代金券）")

    p_tl = sub.add_parser("timeline-gantt", help="Build View 1: unified day-axis retention/LTV/Gantt sheet")
    p_tl.add_argument("--config", required=True, help="JSON file defining timeline/Gantt series")
    p_tl.add_argument("--xlsx", required=True)
    p_tl.add_argument("--sheet", default="LTV&活动")

    p_sm = sub.add_parser("stage-matrix", help="Build View 2: mirrored stage payment heatmap matrix")
    p_sm.add_argument("--config", required=True, help="JSON file defining stages, left_side, right_side")
    p_sm.add_argument("--xlsx", required=True)
    p_sm.add_argument("--sheet", required=True)
    p_sm.add_argument("--mode", choices=["share", "ltv_delta", "mult_delta", "cum_mult_delta"], default="share")
    p_sm.add_argument("--focus-stage", default=None)

    args = parser.parse_args(argv)
    if args.self_test:
        _self_test()
        return

    if args.cmd == "hero-compare":
        wb = load_or_create_workbook(args.xlsx)
        title = args.title or f"{args.hero_a} vs {args.hero_b} VIP 星级分位与饱和度对标"
        build_hero_percentile_sheet(
            wb=wb,
            sheet_name=args.sheet,
            title=title,
            meta=args.meta,
            conclusions=[],
            csv_path=args.csv,
            hero_a=args.hero_a,
            hero_b=args.hero_b,
            max_star=args.max_star,
        )
        wb.save(args.xlsx)
        print(f"Saved hero comparison sheet '{args.sheet}' to {args.xlsx}")
    elif args.cmd == "node-contrib":
        cfg: dict[str, Any] = json.loads(Path(args.config).read_text(encoding="utf-8"))
        wb = load_or_create_workbook(args.xlsx)
        build_node_contrib_sheet(
            wb=wb,
            sheet_name=args.sheet,
            title=cfg.get("title", args.title),
            meta=cfg.get("meta", args.meta),
            conclusions=cfg.get("conclusions", []),
            csv_path=args.csv,
            node_blocks=cfg["node_blocks"],
        )
        wb.save(args.xlsx)
        print(f"Saved node contribution sheet '{args.sheet}' to {args.xlsx}")
    elif args.cmd == "timeline-gantt":
        cfg = json.loads(Path(args.config).read_text(encoding="utf-8"))
        wb = load_or_create_workbook(args.xlsx)
        build_timeline_gantt_sheet(
            wb=wb,
            sheet_name=args.sheet,
            days=int(cfg["days"]),
            retention_blocks=cfg.get("retention_blocks", ()),
            retention_diff=cfg.get("retention_diff"),
            ltv_groups=cfg.get("ltv_groups", ()),
            ltv_step_diff=cfg.get("ltv_step_diff"),
            day_headers=cfg.get("day_headers"),
            callouts=cfg.get("callouts", ()),
            gantt_rows=cfg.get("gantt_rows", ()),
        )
        wb.save(args.xlsx)
        print(f"Saved timeline-gantt sheet '{args.sheet}' to {args.xlsx}")
    elif args.cmd == "stage-matrix":
        cfg = json.loads(Path(args.config).read_text(encoding="utf-8"))
        wb = load_or_create_workbook(args.xlsx)
        build_mirrored_stage_matrix_sheet(
            wb=wb,
            sheet_name=args.sheet,
            stages=cfg["stages"],
            left_side=cfg["left_side"],
            right_side=cfg["right_side"],
            focus_stage=args.focus_stage or cfg.get("focus_stage"),
            metric_mode=args.mode,
        )
        wb.save(args.xlsx)
        print(f"Saved stage-matrix sheet '{args.sheet}' ({args.mode}) to {args.xlsx}")
    else:
        parser.print_help()


if __name__ == "__main__":
    main()
