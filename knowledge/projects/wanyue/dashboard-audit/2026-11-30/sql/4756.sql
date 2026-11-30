WITH user_base AS
(
    select  "#account_id","$part_date" "新增日期"
    from
    (
        SELECT
            "#account_id",
            cast(date(from_unixtime("create_role_time")) as varchar) AS "$part_date"
        FROM ta.v_user_44
        WHERE "create_role_time" IS NOT NULL
    )
    where       ${PartDate:date1} 
),

date_base AS
(
    SELECT DISTINCT
        "新增日期"
    FROM user_base
),

event_base AS
(
    SELECT
        u."新增日期",
        CAST(
            try_cast(try_cast(e."node_id" AS double) AS bigint)
            AS varchar
        ) AS "node_id",
        e."#account_id"
    FROM ta.v_event_44 e
    INNER JOIN user_base u
        ON e."#account_id" = u."#account_id"
    WHERE e."$part_event" = 'guide_log'
      AND ${PartDate:date1}
      AND e."node_id" IS NOT NULL
),

node_cnt AS
(
    SELECT
        "新增日期",
        "node_id",
        count(DISTINCT "#account_id") AS "触发账号数"
    FROM event_base
    GROUP BY
        "新增日期",
        "node_id"
),

denominator AS
(
    SELECT
        "新增日期",
        count(DISTINCT "#account_id") AS "分母账号数"
    FROM event_base
    WHERE "node_id" = '5001'
    GROUP BY
        "新增日期"
)

SELECT
    d."新增日期",
    row_number() over(
        PARTITION BY d."新增日期"
        ORDER BY try_cast(m."node_id@guide_id" AS bigint)
    ) AS "序号",
    m."node_id@guide_id" AS "node_id",
    m."node_id@guide_mark" AS "引导标识",
    m."node_id@guide_name" AS "引导名称",
    COALESCE(a."触发账号数", 0) AS "触发账号数",
    COALESCE(b."分母账号数", 0) AS "分母账号数",
    CASE 
        WHEN COALESCE(b."分母账号数", 0) = 0 THEN 0
        ELSE COALESCE(a."触发账号数", 0) * 1.0000 / b."分母账号数"
    END AS "转化率"
FROM date_base d
CROSS JOIN ta_dim.dim_44_0_19779 m
LEFT JOIN node_cnt a
    ON d."新增日期" = a."新增日期"
   AND m."node_id@guide_id" = a."node_id"
LEFT JOIN denominator b
    ON d."新增日期" = b."新增日期"
ORDER BY
    d."新增日期" DESC,
    "序号";