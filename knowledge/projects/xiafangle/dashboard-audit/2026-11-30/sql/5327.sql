SELECT  
    "日期",  
    "channel_id",  
    "包体",  
    "优化师",  
    "媒体平台",  
    "消耗",  
    "激活数",  
    "首日付费人数",  
    "首日付费金额",  
    "再归因首日付费人数",  
    "再归因首日付费金额",  
  
    if(  
        coalesce("首日付费人数", 0) = 0,  
        0,  
        round( 
            "首日付费金额" * 1.0000  
            / "首日付费人数",  
            2 
        )  
    ) AS "新增首日arppu",  
  
    if(  
        coalesce("首日付费人数", 0) = 0,  
        0,  
        round( 
            "消耗" * 1.0000  
            / "首日付费人数",  
            2 
        )  
    ) AS "付费成本",  
  
    if(  
        coalesce("激活数", 0) = 0,  
        0,  
        round( 
            "消耗" * 1.0000  
            / "激活数",  
            2 
        )  
    ) AS "激活成本",  
  
    "首日ROI",  
    ROI2,  
    ROI3,  
    ROI4,  
    ROI5,  
    ROI6,  
    ROI7,  
    ROI10,  
    ROI14,  
    ROI21,  
    ROI30,  
    ROI45,  
    ROI60,  
    ROI75,  
    ROI90,  
    ROI105,  
    ROI120,  
    ROI135,  
    ROI150,  
    ROI180,  
    "总roi"  
  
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
                    )  
                    AS bigint  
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
                e."ge_operator"  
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
  
        e."ge_ap_show" AS "平台_展示数",  
        e."ge_ap_avg_showcost" AS "平台_千次展现均价",  
        e."ge_ap_click" AS "平台_点击数",  
        e."ge_ap_click_rate" AS "平台_点击率",  
        e."ge_ap_click_cost" AS "平台_点击均价",  
  
        e."ge_app_activate_standard" AS "激活数",  
  
        e."ge_reattribution_1day_standard_pay_uv"  
            AS "再归因首日付费人数",  
  
        e."ge_reattribution_1day_standard_pay_amount"  
            AS "再归因首日付费金额",  
  
        e."ge_app_first_day_oay_user_cnt_standard"  
            AS "首日付费人数",  
  
        e."ge_app_first_day_pay_amount_standard"  
            AS "首日付费金额",  
  
        e."ge_app_activate_cost_standard"  
            AS "平台激活成本",  
  
        e."ge_app_game_pay_roi"  
            AS "总roi",  
  
        e."ge_app_first_day_pay_roi_reco"  
            AS "首日ROI",  
  
        e."ge_app_multi_day_game_pay_roi_buried_2" AS ROI2,  
        e."ge_app_multi_day_game_pay_roi_buried_3" AS ROI3,  
        e."ge_app_multi_day_game_pay_roi_buried_4" AS ROI4,  
        e."ge_app_multi_day_game_pay_roi_buried_5" AS ROI5,  
        e."ge_app_multi_day_game_pay_roi_buried_6" AS ROI6,  
        e."ge_app_multi_day_game_pay_roi_buried_7" AS ROI7,  
        e."ge_app_multi_day_game_pay_roi_buried_10" AS ROI10,  
        e."ge_app_multi_day_game_pay_roi_buried_14" AS ROI14,  
        e."ge_app_multi_day_game_pay_roi_buried_21" AS ROI21,  
        e."ge_app_multi_day_game_pay_roi_buried_30" AS ROI30,  
        e."ge_app_multi_day_game_pay_roi_buried_45" AS ROI45,  
        e."ge_app_multi_day_game_pay_roi_buried_60" AS ROI60,  
        e."ge_app_multi_day_game_pay_roi_buried_75" AS ROI75,  
        e."ge_app_multi_day_game_pay_roi_buried_90" AS ROI90,  
        e."ge_app_multi_day_game_pay_roi_buried_105" AS ROI105,  
        e."ge_app_multi_day_game_pay_roi_buried_120" AS ROI120,  
        e."ge_app_multi_day_game_pay_roi_buried_135" AS ROI135,  
        e."ge_app_multi_day_game_pay_roi_buried_150" AS ROI150,  
        e."ge_app_multi_day_game_pay_roi_buried_180" AS ROI180  
  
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
 
    WHERE e."$part_event" = 'roi_operator'  
      AND e."$part_date" >= '2025-03-13'  
) t 
 
WHERE "paixu" = 1  
  
-- AND "channel_id" = '3056214'  
-- AND "媒体平台" = 'bytedance'  
-- AND "优化师" = 'xxx'  
  
ORDER BY  
    "日期",  
    "channel_id",  
    "包体",  
    "优化师",  
    "媒体平台";