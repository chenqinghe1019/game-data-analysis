SELECT 
    active_channel,
    "项目",
    "APPID",
    "日期",
    "媒体平台",
    "消耗"
FROM (
    SELECT 
        row_number() OVER (
            PARTITION BY 
                e."ge_date",
                e."ge_app_id",
                e."ge_ad_platform"
            ORDER BY e."#event_time" DESC
        ) AS paixu,

        cast(c."channel_id" AS varchar) AS active_channel,

        CASE
            WHEN c."channel_name" LIKE '%抖音%' THEN '抖音小游戏'
            WHEN c."channel_name" LIKE '%微信%' THEN '微信小游戏'
            ELSE coalesce(c."channel_name", '未获取')
        END AS "项目",

        e."ge_app_id" AS "APPID",
        e."ge_date" AS "日期",
        coalesce(e."ge_ad_platform", '未知媒体') AS "媒体平台",
        e."ge_ad_cost" AS "消耗"

    FROM ta.v_event_41 e

    LEFT JOIN ta_ext.channel_id_41 c
        ON try_cast(e."ge_app_id" AS bigint)
         = try_cast(c."gravity_app_id" AS bigint)

    WHERE e."$part_event" = 'roi_ad_platform'
      AND e."$part_date" >= '2025-03-13'
) t

WHERE paixu = 1
  AND "媒体平台" <> 'natural'

ORDER BY 
    "日期",
    "项目",
    "媒体平台"