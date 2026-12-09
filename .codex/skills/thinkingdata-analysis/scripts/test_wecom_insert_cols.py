#!/usr/bin/env python3
"""Offline unit tests for wecom_insert_cols.py."""

import unittest

from wecom_insert_cols import (
    align_rows,
    build_lookup,
    col_to_index,
    index_to_col,
    norm_date,
    parse_cell_value,
)


class WeComInsertColsTests(unittest.TestCase):
    def test_norm_date(self) -> None:
        self.assertEqual(norm_date("2026/12/7"), "2026-12-07")
        self.assertEqual(norm_date("2026-9-20"), "2026-09-20")
        self.assertEqual(norm_date("2026-10-20"), "2026-10-20")

    def test_parse_percent_to_float(self) -> None:
        self.assertEqual(parse_cell_value("12.34%", parse_percent=True), 0.1234)
        self.assertEqual(parse_cell_value("0.00%", parse_percent=True), 0.0)
        self.assertEqual(parse_cell_value("12.34%", parse_percent=False), "12.34%")

    def test_col_helpers(self) -> None:
        self.assertEqual(col_to_index("A"), 1)
        self.assertEqual(col_to_index("Y"), 25)
        self.assertEqual(index_to_col(25 + 8 - 1), "AF")

    def test_composite_key_alignment(self) -> None:
        src = [
            ["新增日期", "R", "22留", "23留"],
            ["2026-12-07", "a_free", "10.50%", "9.25%"],
            ["2026-12-07", "b_(0,6]", "25.00%", "20.00%"],
        ]
        lookup = build_lookup(src, key_indices=[0, 1], target_cols=["22留", "23留"], parse_percent=True)
        existing = [
            ["新增日期", "R"],
            ["2026/12/7", "b_(0,6]"],
            ["2026/12/7", "a_free"],
            ["2026/12/6", "a_free"],
        ]
        out, matched, missing = align_rows(existing, lookup, ["22留", "23留"], include_header=True)
        self.assertEqual(matched, 2)
        self.assertEqual(missing, 1)
        self.assertEqual(out[0], ["22留", "23留"])
        self.assertEqual(out[1], [0.25, 0.2])
        self.assertEqual(out[2], [0.105, 0.0925])
        self.assertEqual(out[3], ["", ""])


if __name__ == "__main__":
    unittest.main()
