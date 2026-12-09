#!/usr/bin/env python3
"""Generate reusable ThinkingData (TrinoSQL) CTE blocks for:
1. Last-level resident & next-day return metrics (with maturity guard).
2. Payment-before-last-level attribution metrics (with order dedup & MAX_BY).

Example:
    python scripts/generate_level_retention_pay_sql.py \\
        --project-id 37 \\
        --mode daily \\
        --level-events level_start,level_dead,level_revival,level_result \\
        --online-event ta_mg_show \\
        --pay-event order_finish \\
        --pay-amount-col pay_amount \\
        --pay-divisor 1
"""

from __future__ import annotations

import argparse
from pathlib import Path


def build_sql_snippet(
    project_id: int,
    mode: str,
    level_events: list[str],
    online_event: str,
    pay_event: str,
    pay_amount_col: str,
    pay_divisor: float,
    date_param: str,
    media_selector: str,
    user_type_selector: str,
) -> str:
    event_table = f"ta.v_event_{project_id}"
    events_sql = ",\n        ".join(f"'{e}'" for e in level_events)
    group_dim = "day" if mode == "daily" else "new_day"
    extra_pay_filter = (
        ""
        if mode == "daily"
        else '\n          AND e."$part_date" < CAST(CURRENT_DATE AS varchar)\n          AND e."$part_date" >= d.reg_day'
    )
    new_day_select = (
        ""
        if mode == "daily"
        else "\n            DATE_DIFF('day', DATE(d.reg_day), DATE(e.\"$part_date\")) + 1 AS new_day,"
    )
    new_day_outer = "" if mode == "daily" else "\n        new_day,"
    resident_new_day = "" if mode == "daily" else "\n        new_day,"
    amount_expr = (
        f"TRY_CAST(e.{pay_amount_col} AS double)"
        if pay_divisor == 1
        else f"TRY_CAST(e.{pay_amount_col} AS double) / {pay_divisor}"
    )

    return f"""-- Reusable CTEs for project {project_id} ({mode} mode)
-- Prerequisites in caller SQL:
--   - `user_dim`: columns ("#user_id", reg_day, media_name)
--   - `filtered`: columns (day{", new_day" if mode == "new_day" else ""}, "#user_id", event_time, level_name, level_major, level_minor)

-- 1. 当日驻留用户：每人当日最后一条关卡记录对应的关卡
daily_resident AS (
    SELECT
        day,{resident_new_day}
        "#user_id",
        level_name
    FROM (
        SELECT
            day,{resident_new_day}
            "#user_id",
            level_name,
            ROW_NUMBER() OVER (
                PARTITION BY day, "#user_id"
                ORDER BY event_time DESC, level_major DESC, level_minor DESC, level_name DESC
            ) AS rn
        FROM filtered
        WHERE level_name IS NOT NULL
    ) t
    WHERE rn = 1
),

-- 2. 次日上线记录（分区日期前移一天以适配 {date_param}；不重复施加新老用户筛选）
next_day_online AS (
    SELECT DISTINCT
        "$part_date" AS prev_day,
        "#user_id"
    FROM (
        SELECT
            CAST(DATE_ADD('day', -1, DATE(e."$part_date")) AS varchar) AS "$part_date",
            e."#user_id"
        FROM {event_table} e
        INNER JOIN user_dim d
            ON e."#user_id" = d."#user_id"
        WHERE e."$part_event" = '{online_event}'
          AND e."#user_id" IS NOT NULL
    ) s
    WHERE {date_param}
),

-- 3. 驻留与次日回流聚合（含成熟窗保护）
resident_agg AS (
    SELECT
        r.{group_dim},
        GROUPING(r.{group_dim}) AS is_total,
        r.level_name,
        COUNT(DISTINCT r."#user_id") AS resident_users,
        COUNT(
            DISTINCT CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                THEN r."#user_id"
            END
        ) AS mature_resident_users,
        COUNT(
            DISTINCT CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                 AND n."#user_id" IS NOT NULL
                THEN r."#user_id"
            END
        ) AS return_users,
        MAX(
            CASE
                WHEN DATE_ADD('day', 1, DATE(r.day)) < CURRENT_DATE
                THEN 1
                ELSE 0
            END
        ) AS has_mature_day
    FROM daily_resident r
    LEFT JOIN next_day_online n
        ON r.day = n.prev_day
       AND r."#user_id" = n."#user_id"
    GROUP BY GROUPING SETS (
        (r.{group_dim}, r.level_name),
        (r.level_name)
    )
),

-- 4. 有效完成订单（按用户+订单号去重）
valid_orders AS (
    SELECT
        day,{new_day_outer}
        "#user_id",
        order_key,
        pay_amount,
        pay_time,
        reg_day,
        media_name
    FROM (
        SELECT
            e."$part_date" AS day,{new_day_select}
            e."#user_id",
            COALESCE(
                NULLIF(TRIM(CAST(e.order_id AS varchar)), ''),
                CONCAT(
                    '__missing__|',
                    CAST(e."#event_time" AS varchar), '|',
                    COALESCE(CAST(e.product_id AS varchar), ''), '|',
                    CAST(e.{pay_amount_col} AS varchar)
                )
            ) AS order_key,
            {amount_expr} AS pay_amount,
            CAST(e."#event_time" AS timestamp) AS pay_time,
            d.reg_day,
            d.media_name,
            ROW_NUMBER() OVER (
                PARTITION BY
                    e."#user_id",
                    COALESCE(
                        NULLIF(TRIM(CAST(e.order_id AS varchar)), ''),
                        CONCAT(
                            '__missing__|',
                            CAST(e."#event_time" AS varchar), '|',
                            COALESCE(CAST(e.product_id AS varchar), ''), '|',
                            CAST(e.{pay_amount_col} AS varchar)
                        )
                    )
                ORDER BY CAST(e."#event_time" AS timestamp), {amount_expr}
            ) AS order_rn
        FROM {event_table} e
        INNER JOIN user_dim d
            ON e."#user_id" = d."#user_id"
        WHERE e."$part_event" = '{pay_event}'
          AND {date_param}{extra_pay_filter}
          AND e."#user_id" IS NOT NULL
          AND e."#event_time" IS NOT NULL
          AND {amount_expr} > 0
    ) o
    WHERE order_rn = 1
      AND {media_selector}
      AND {user_type_selector}
),

-- 5. 付费用户历史关卡记录（仅扫描付费用户）
pay_user_levels AS (
    SELECT
        e."#user_id",
        CAST(e."#event_time" AS timestamp) AS level_time,
        CAST(e.level_id AS varchar) AS level_name,
        TRY_CAST(SPLIT_PART(CAST(e.level_id AS varchar), '.', 1) AS integer) AS level_major,
        COALESCE(TRY_CAST(SPLIT_PART(CAST(e.level_id AS varchar), '.', 2) AS integer), 0) AS level_minor
    FROM {event_table} e
    INNER JOIN (
        SELECT DISTINCT "#user_id"
        FROM valid_orders
    ) pu
        ON e."#user_id" = pu."#user_id"
    WHERE e."$part_event" IN (
        {events_sql}
    )
      AND e."#event_time" IS NOT NULL
      AND e.level_id IS NOT NULL
),

-- 6. 每笔订单归因到付费前最后一条关卡记录
order_with_level AS (
    SELECT
        o.{group_dim},
        o."#user_id",
        o.order_key,
        o.pay_amount,
        MAX_BY(
            l.level_name,
            ROW(l.level_time, l.level_major, l.level_minor, l.level_name)
        ) AS level_name
    FROM valid_orders o
    LEFT JOIN pay_user_levels l
        ON o."#user_id" = l."#user_id"
       AND l.level_time <= o.pay_time
    GROUP BY
        o.{group_dim},
        o."#user_id",
        o.order_key,
        o.pay_amount
),

-- 7. 关卡付费聚合
pay_agg AS (
    SELECT
        {group_dim},
        GROUPING({group_dim}) AS is_total,
        level_name,
        COUNT(DISTINCT "#user_id") AS pay_users,
        SUM(pay_amount) AS pay_amount
    FROM order_with_level
    WHERE level_name IS NOT NULL
    GROUP BY GROUPING SETS (
        ({group_dim}, level_name),
        (level_name)
    )
)
"""


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate reusable ThinkingData SQL CTEs for level resident/return & payment attribution."
    )
    parser.add_argument("--project-id", type=int, required=True, help="ThinkingData project ID (e.g. 37)")
    parser.add_argument("--mode", choices=("daily", "new_day"), default="daily", help="Aggregation grain")
    parser.add_argument(
        "--level-events",
        default="level_start,level_dead,level_revival,level_result",
        help="Comma-separated level event names",
    )
    parser.add_argument("--online-event", default="ta_mg_show", help="Next-day online event name")
    parser.add_argument("--pay-event", default="order_finish", help="Payment event name")
    parser.add_argument("--pay-amount-col", default="pay_amount", help="Payment amount column")
    parser.add_argument("--pay-divisor", type=float, default=1.0, help="Divisor to convert to CNY (1 or 100)")
    parser.add_argument("--date-param", default="${PartDate:date1}", help="Date parameter placeholder")
    parser.add_argument("--media-selector", default="${Selector:selector3}", help="Media selector placeholder")
    parser.add_argument(
        "--user-type-selector", default="${Selector:selector4}", help="New/old user selector placeholder"
    )
    parser.add_argument("--output", type=Path, default=None, help="Optional output .sql file path")
    args = parser.parse_args()

    sql = build_sql_snippet(
        project_id=args.project_id,
        mode=args.mode,
        level_events=[e.strip() for e in args.level_events.split(",") if e.strip()],
        online_event=args.online_event,
        pay_event=args.pay_event,
        pay_amount_col=args.pay_amount_col,
        pay_divisor=args.pay_divisor,
        date_param=args.date_param,
        media_selector=args.media_selector,
        user_type_selector=args.user_type_selector,
    )

    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(sql, encoding="utf-8")
        print(f"Wrote SQL snippet to {args.output}")
    else:
        print(sql)


if __name__ == "__main__":
    main()
