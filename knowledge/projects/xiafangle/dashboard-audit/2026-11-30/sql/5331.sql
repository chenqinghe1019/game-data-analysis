SELECT 
    "日期", 
    "channel_id", 
    "包体", 
    "优化师", 
    "媒体平台", 
    "消耗", 
    "再归因_标准_注册数", 
    "再归因_标准_首日付费人数", 
    "再归因_标准_首日付费金额", 
 
    if( 
        coalesce("再归因_标准_首日付费人数",0)=0, 
        0, 
        round( 
            "再归因_标准_首日付费金额"*1.0000 
            /"再归因_标准_首日付费人数", 
            2 
        ) 
    ) AS "再归因_新增首日arppu", 
 
    if( 
        coalesce("再归因_标准_首日付费人数",0)=0, 
        0, 
        round( 
            "消耗"*1.0000 
            /"再归因_标准_首日付费人数", 
            2 
        ) 
    ) AS "再归因_付费成本", 
 
    if( 
        coalesce("再归因_标准_注册数",0)=0, 
        0, 
        round( 
            "消耗"*1.0000 
            /"再归因_标准_注册数", 
            2 
        ) 
    ) AS "再归因_注册成本", 
 
    "再归因_首日ROI", 
    "再归因_ROI2", 
    "再归因_ROI3", 
    "再归因_ROI4", 
    "再归因_ROI5", 
    "再归因_ROI6", 
    "再归因_ROI7", 
    "再归因_ROI10", 
    "再归因_ROI14", 
    "再归因_ROI21", 
    "再归因_ROI30", 
    "再归因_ROI45", 
    "再归因_ROI60", 
    "再归因_ROI75", 
    "再归因_ROI90", 
    "再归因_ROI105", 
    "再归因_ROI120", 
    "再归因_ROI135", 
    "再归因_ROI150", 
    "再归因_ROI180" 
 
FROM 
( 
    SELECT 
        e."$part_date" AS "更新日期", 
 
        rank() over( 
            partition by 
                e."ge_date", 
                cast( 
                    try_cast( 
                        trim(
                            cast(
                                e."ge_app_id" 
                                AS varchar
                            )
                        ) 
                        AS double 
                    ) AS bigint 
                ), 
                coalesce( 
                    nullif(
                        trim(
                            cast(
                                e."ge_ad_platform" 
                                AS varchar
                            )
                        ),
                        ''
                    ), 
                    'natural' 
                ), 
                e."ge_advertiser_id" 
            ORDER BY 
                e."#event_time" DESC 
        ) AS "paixu", 
 
        e."#event_time" AS "更新时间", 
        e."ge_date" AS "日期", 
 
        cast(
            channel_cfg."channel_id"
            AS varchar
        ) AS "channel_id", 
 
        coalesce(
            cast(
                channel_cfg."channel_name"
                AS varchar
            ),
            '未配置APPID'
        ) AS "包体", 
 
        coalesce( 
            nullif(
                trim(
                    cast(
                        e."ge_ad_platform" 
                        AS varchar
                    )
                ),
                ''
            ), 
            'natural' 
        ) AS "媒体平台", 
 
        e."ge_advertiser_id" AS "广告主账号", 
        e."ge_operator" AS "优化师", 
        e."ge_ad_cost" AS "消耗", 
 
        e."ge_app_re_attribution_register_standard" 
            AS "再归因_标准_注册数", 
 
        e."ge_app_first_day_pay_user_cnt_standard_re_attributed" 
            AS "再归因_标准_首日付费人数", 
 
        e."ge_app_first_day_pay_amount_standard_re_attributed" 
            AS "再归因_标准_首日付费金额", 
 
        e."ge_app_first_day_pay_roi_all" 
            AS "再归因_首日ROI", 
 
        e."ge_app_multi_day_revenue_roi_all_2" 
            AS "再归因_ROI2", 
 
        e."ge_app_multi_day_revenue_roi_all_3" 
            AS "再归因_ROI3", 
 
        e."ge_app_multi_day_revenue_roi_all_4" 
            AS "再归因_ROI4", 
 
        e."ge_app_multi_day_revenue_roi_all_5" 
            AS "再归因_ROI5", 
 
        e."ge_app_multi_day_revenue_roi_all_6" 
            AS "再归因_ROI6", 
 
        e."ge_app_multi_day_revenue_roi_all_7" 
            AS "再归因_ROI7", 
 
        e."ge_app_multi_day_revenue_roi_all_10" 
            AS "再归因_ROI10", 
 
        e."ge_app_multi_day_revenue_roi_all_14" 
            AS "再归因_ROI14", 
 
        e."ge_app_multi_day_revenue_roi_all_21" 
            AS "再归因_ROI21", 
 
        e."ge_app_multi_day_revenue_roi_all_30" 
            AS "再归因_ROI30", 
 
        e."ge_app_multi_day_revenue_roi_all_45" 
            AS "再归因_ROI45", 
 
        e."ge_app_multi_day_revenue_roi_all_60" 
            AS "再归因_ROI60", 
 
        e."ge_app_multi_day_revenue_roi_all_75" 
            AS "再归因_ROI75", 
 
        e."ge_app_multi_day_revenue_roi_all_90" 
            AS "再归因_ROI90", 
 
        e."ge_app_multi_day_revenue_roi_all_105" 
            AS "再归因_ROI105", 
 
        e."ge_app_multi_day_revenue_roi_all_120" 
            AS "再归因_ROI120", 
 
        e."ge_app_multi_day_revenue_roi_all_135" 
            AS "再归因_ROI135", 
 
        e."ge_app_multi_day_revenue_roi_all_150" 
            AS "再归因_ROI150", 
 
        e."ge_app_multi_day_revenue_roi_all_180" 
            AS "再归因_ROI180" 
 
    FROM ta.v_event_41 e

    LEFT JOIN
    (
        SELECT
            cast(
                "channel_id"
                AS varchar
            ) AS "channel_id",

            cast(
                "channel_type"
                AS varchar
            ) AS "channel_type",

            cast(
                "channel_name"
                AS varchar
            ) AS "channel_name",

            cast(
                try_cast(
                    trim(
                        cast(
                            "gravity_app_id"
                            AS varchar
                        )
                    )
                    AS double
                )
                AS bigint
            ) AS "gravity_app_id"

        FROM ta_ext.channel_id_41

        WHERE "gravity_app_id" IS NOT NULL

          AND
          (
              cast(
                  try_cast(
                      trim(
                          cast(
                              "gravity_app_id"
                              AS varchar
                          )
                      )
                      AS double
                  )
                  AS bigint
              ) <> 25437280

              OR cast(
                  "channel_name"
                  AS varchar
              ) = '官方Android渠道'
          )

        GROUP BY
            1,
            2,
            3,
            4
    ) channel_cfg

        ON cast(
            try_cast(
                trim(
                    cast(
                        e."ge_app_id"
                        AS varchar
                    )
                )
                AS double
            )
            AS bigint
           ) = channel_cfg."gravity_app_id"
 
    WHERE e."$part_event" = 'roi_advertiser_id' 
      AND e."$part_date" >= '2025-03-13' 
) t
 
WHERE "paixu" = 1

  AND "channel_id" ${Text:text2} 
  AND "媒体平台" ${Text:text3} 
 
ORDER BY 
    "日期", 
    "channel_id", 
    "包体", 
    "优化师", 
    "媒体平台";