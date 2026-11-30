SELECT
    e."#account_id" AS "账号ID",

    e.change_reason AS "变化原因ID",
    COALESCE(d."change_reason@reason_name", e.change_reason) AS "变化原因",

    count(*) AS "战力变化次数",

    sum(
        try_cast(e."after" AS double) - try_cast(e."before" AS double)
    ) AS "战力净变化",

    avg(
        try_cast(e."after" AS double) - try_cast(e."before" AS double)
    ) AS "单次平均战力变化",

    max(
        try_cast(e."after" AS double) - try_cast(e."before" AS double)
    ) AS "单次最大战力变化",

    min(e."#event_time") AS "首次变化时间",
    max(e."#event_time") AS "最后变化时间"

FROM ta.v_event_41 e

LEFT JOIN ta_dim.dim_41_0_16734 d
    ON cast(e.change_reason AS varchar) = d."change_reason@change_reson"

WHERE e."$part_event" = 'change_power_log'
  AND ${PartDate:date1}
  AND (
        e."#account_id" ${Text:text}
      )

GROUP BY
    e."#account_id",
    e.change_reason,
    COALESCE(d."change_reason@reason_name", e.change_reason)

ORDER BY
    "账号ID",
    "战力净变化" DESC;