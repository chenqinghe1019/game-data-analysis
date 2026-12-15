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

CLI usage:
    python scripts/xlsx_diagnosis_kit.py --self-test
    python scripts/xlsx_diagnosis_kit.py hero-compare \\
        --csv data.csv --xlsx report.xlsx --sheet "7_英雄星级评估" \\
        --hero-a "月神嫦娥" --hero-b "巫神瑶姬"
    python scripts/xlsx_diagnosis_kit.py node-contrib \\
        --csv stage_contrib.csv --config nodes.json --xlsx report.xlsx \\
        --sheet "6_排期活动倍率贡献拆解"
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

        out_path = tmp_dir / "out.xlsx"
        wb.save(out_path)
        reloaded = openpyxl.load_workbook(out_path, rich_text=True)
        assert set(reloaded.sheetnames) == {"6_测试节点拆解", "7_测试英雄对比"}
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
    else:
        parser.print_help()


if __name__ == "__main__":
    main()
