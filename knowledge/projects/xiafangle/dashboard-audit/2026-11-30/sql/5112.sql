SELECT
    row_number() OVER
    (
        ORDER BY
            t."日期排序",
            try_cast(t."新增日期" AS date) DESC,
            t.day_n,
            t."分层排序",
            t."资源排序"
    ) AS "序号",
    t."新增日期",
    concat('D', cast(t.day_n AS varchar)) AS "累计天数",
    t."首日付费分层",
    t."资源ID",
    t."资源名称",
    t."分层新增人数",
    t."当日有记录人数",
    t."记录覆盖率",
    t."人均日终存量",
    t."日终存量中位数",
    t."日终存量合计"
FROM
(
    SELECT
        CASE
            WHEN GROUPING(q."新增日期") = 1
                THEN '日期汇总'
            ELSE cast(q."新增日期" AS varchar)
        END AS "新增日期",

        CASE
            WHEN GROUPING(q."新增日期") = 1 THEN 0
            ELSE 1
        END AS "日期排序",

        q.day_n,
        q."首日付费分层",
        q."分层排序",
        q."资源ID",

        CASE
            WHEN q."资源ID" = 1 THEN '钻石'
            WHEN q."资源ID" = 3 THEN '能量饮料'
            WHEN q."资源ID" = 20 THEN '巴士票'
            WHEN q."资源ID" = 1000006 THEN '高级灵签'
            WHEN q."资源ID" = 1000103 THEN '铁锭'
            WHEN q."资源ID" = 24 THEN '天赋石'
        END AS "资源名称",

        CASE
            WHEN q."资源ID" = 1 THEN 1
            WHEN q."资源ID" = 3 THEN 2
            WHEN q."资源ID" = 20 THEN 3
            WHEN q."资源ID" = 1000006 THEN 4
            WHEN q."资源ID" = 1000103 THEN 5
            WHEN q."资源ID" = 24 THEN 6
        END AS "资源排序",

        CASE
            WHEN GROUPING(q."新增日期") = 1
                THEN max(q."日期汇总分层新增人数")
            ELSE max(q."分层新增人数")
        END AS "分层新增人数",

        count(DISTINCT q."#account_id") AS "当日有记录人数",

        round(
            count(DISTINCT q."#account_id") * 1.0000
            / nullif(
                CASE
                    WHEN GROUPING(q."新增日期") = 1
                        THEN max(q."日期汇总分层新增人数")
                    ELSE max(q."分层新增人数")
                END,
                0
            ),
            4
        ) AS "记录覆盖率",

        round(avg(q."日终存量"), 2) AS "人均日终存量",

        round(
            approx_percentile(q."日终存量", 0.5),
            2
        ) AS "日终存量中位数",

        round(sum(q."日终存量"), 2) AS "日终存量合计"

    FROM
    (
        SELECT
            p."#account_id",
            p."新增日期",
            p."首日付费分层",
            p."分层排序",
            p."分层新增人数",
            p."日期汇总分层新增人数",

            date_diff(
                'day',
                p."新增日期",
                r."资源日期"
            ) + 1 AS day_n,

            r."资源ID",
            r."日终存量"

        FROM
        (
            SELECT
                c."#account_id",
                c."新增日期",
                c."首日付费分层",
                c."分层排序",

                count(*) OVER
                (
                    PARTITION BY
                        c."新增日期",
                        c."首日付费分层",
                        c."分层排序"
                ) AS "分层新增人数",

                count(*) OVER
                (
                    PARTITION BY
                        c."首日付费分层",
                        c."分层排序"
                ) AS "日期汇总分层新增人数"

            FROM
            (
                SELECT DISTINCT
                    b."#account_id",
                    b."新增日期",

                    CASE
                        WHEN coalesce(b.first_day_pay, 0) = 0
                            THEN 'a_free'
                        WHEN coalesce(b.first_day_pay, 0) > 0
                            AND coalesce(b.first_day_pay, 0) <= 6
                            THEN 'b_(0,6]'
                        WHEN coalesce(b.first_day_pay, 0) > 6
                            AND coalesce(b.first_day_pay, 0) <= 30
                            THEN 'c_(6,30]'
                        WHEN coalesce(b.first_day_pay, 0) > 30
                            AND coalesce(b.first_day_pay, 0) <= 100
                            THEN 'd_(30,100]'
                        WHEN coalesce(b.first_day_pay, 0) > 100
                            AND coalesce(b.first_day_pay, 0) <= 300
                            THEN 'e_(100,300]'
                        WHEN coalesce(b.first_day_pay, 0) > 300
                            AND coalesce(b.first_day_pay, 0) <= 500
                            THEN 'f_(300,500]'
                        WHEN coalesce(b.first_day_pay, 0) > 500
                            AND coalesce(b.first_day_pay, 0) <= 1000
                            THEN 'g_(500,1000]'
                        WHEN coalesce(b.first_day_pay, 0) > 1000
                            THEN 'h_(1000,+)'
                    END AS "首日付费分层",

                    CASE
                        WHEN coalesce(b.first_day_pay, 0) = 0 THEN 1
                        WHEN coalesce(b.first_day_pay, 0) > 0
                            AND coalesce(b.first_day_pay, 0) <= 6
                            THEN 2
                        WHEN coalesce(b.first_day_pay, 0) > 6
                            AND coalesce(b.first_day_pay, 0) <= 30
                            THEN 3
                        WHEN coalesce(b.first_day_pay, 0) > 30
                            AND coalesce(b.first_day_pay, 0) <= 100
                            THEN 4
                        WHEN coalesce(b.first_day_pay, 0) > 100
                            AND coalesce(b.first_day_pay, 0) <= 300
                            THEN 5
                        WHEN coalesce(b.first_day_pay, 0) > 300
                            AND coalesce(b.first_day_pay, 0) <= 500
                            THEN 6
                        WHEN coalesce(b.first_day_pay, 0) > 500
                            AND coalesce(b.first_day_pay, 0) <= 1000
                            THEN 7
                        WHEN coalesce(b.first_day_pay, 0) > 1000
                            THEN 8
                    END AS "分层排序"

                FROM
                (
                    SELECT
                        u."#account_id",
                        u."新增日期",
                        fp.first_day_pay

                    FROM
                    (
                        SELECT DISTINCT
                            "#account_id",
                            try_cast("$part_date" AS date) AS "新增日期"
                        FROM
                        (
                            SELECT
                                "#account_id",
                                cast(
                                    date(create_role_time) AS varchar
                                ) AS "$part_date"
                            FROM ta.v_user_41
                            WHERE "domain" = 'release'
                                AND create_role_time IS NOT NULL
                        ) user_src
                        WHERE ${PartDate:date}
                    ) u

                    INNER JOIN
                    (
                        SELECT DISTINCT
                            "#account_id",
                            "$part_date"
                        FROM ta.v_event_41
                        WHERE ${PartDate:date}
                            AND "#event_name" = 'in_out_log'
                    ) active
                        ON u."#account_id" = active."#account_id"
                        AND cast(u."新增日期" AS varchar) = active."$part_date"

                    LEFT JOIN
                    (
                        SELECT
                            "#account_id",
                            "$part_date",

                            round(
                                sum(
                                    coalesce(
                                        try_cast(payment AS double),
                                        0
                                    )
                                ) / 100.0000,
                                2
                            ) AS first_day_pay

                        FROM ta.v_event_41
                        WHERE ${PartDate:date}
                            AND "#event_name" = 'pay_log'
                        GROUP BY
                            "#account_id",
                            "$part_date"
                    ) fp
                        ON u."#account_id" = fp."#account_id"
                        AND cast(u."新增日期" AS varchar) = fp."$part_date"
                ) b
            ) c
        ) p

        INNER JOIN
        (
            SELECT
                "#account_id",
                try_cast("$part_date" AS date) AS "资源日期",
                cast(item_id AS bigint) AS "资源ID",

                max_by(
                    item_result,
                    "#event_time"
                ) AS "日终存量"

            FROM ta.v_event_41
            WHERE ${PartDate:date1}
                AND
                (
                    (
                        "#event_name" = 'money_log'
                        AND cast(item_id AS bigint) IN (1, 3)
                    )
                    OR
                    (
                        "#event_name" = 'item_log'
                        AND cast(item_id AS bigint) IN
                        (
                            20,
                            1000006,
                            1000103,
                            24
                        )
                    )
                )
                AND item_result IS NOT NULL
            GROUP BY
                "#account_id",
                try_cast("$part_date" AS date),
                cast(item_id AS bigint)
        ) r
            ON p."#account_id" = r."#account_id"
            AND date_diff(
                'day',
                p."新增日期",
                r."资源日期"
            ) BETWEEN 0 AND 6
    ) q

    GROUP BY GROUPING SETS
    (
        (
            q."新增日期",
            q.day_n,
            q."首日付费分层",
            q."分层排序",
            q."资源ID"
        ),
        (
            q.day_n,
            q."首日付费分层",
            q."分层排序",
            q."资源ID"
        )
    )
) t
ORDER BY
    t."日期排序",
    try_cast(t."新增日期" AS date) DESC,
    t.day_n,
    t."分层排序",
    t."资源排序"