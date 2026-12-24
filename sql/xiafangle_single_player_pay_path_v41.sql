-- 下方了（项目 41）单玩家付费路径明细
-- 所属空间：游戏行为（参考看板 41_1968_0）
-- 目标看板：单玩家付费路径与分天最终阵容
-- 动态参数：
--   1. ${PartDate:date}  分区日期范围（建议默认近 90 天）
--   2. ${account_id}    单玩家 #account_id（可变内容/Variable 参数，默认测试值 NYCLIOPT99DZ）

SELECT
    row_number() OVER (
        ORDER BY
            t."付费时间" ASC,
            t."订单排序键" ASC
    ) AS "付费序号",
    t."角色ID",
    t."角色昵称",
    t."区服ID",
    t."创角日期",
    t."付费时间",
    t."付费日期",
    t."新增后第N天",
    t."赛季",
    t."商品ID",
    t."付费大类",
    t."付费小类",
    t."商品名称",
    t."支付方式",
    t."现金金额_元",
    t."代币金额_元",
    t."实付金额_元",
    round(
        sum(t."现金金额_元") OVER (
            ORDER BY
                t."付费时间" ASC,
                t."订单排序键" ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS "累计现金金额_元"
FROM
(
    SELECT
        cast(e."#account_id" AS varchar) AS "角色ID",
        coalesce(nullif(trim(cast(u."nick_name" AS varchar)), ''), '未获取') AS "角色昵称",
        coalesce(nullif(trim(cast(u."region_id" AS varchar)), ''), '未获取') AS "区服ID",
        date(u."create_role_time") AS "创角日期",
        e."#event_time" AS "付费时间",
        date(e."#event_time") AS "付费日期",
        CASE
            WHEN u."create_role_time" IS NOT NULL
                THEN date_diff('day', date(u."create_role_time"), date(e."#event_time")) + 1
            ELSE NULL
        END AS "新增后第N天",
        coalesce(nullif(trim(cast(e."season" AS varchar)), ''), '未获取') AS "赛季",
        coalesce(nullif(trim(cast(e."product_id" AS varchar)), ''), '未获取') AS "商品ID",
        coalesce(nullif(trim(p."product_type_one"), ''), '未获取') AS "付费大类",
        coalesce(nullif(trim(p."product_type_two"), ''), '未获取') AS "付费小类",
        coalesce(nullif(trim(cast(e."product_name" AS varchar)), ''), nullif(trim(cast(e."product_id" AS varchar)), ''), '未获取') AS "商品名称",
        CASE
            WHEN coalesce(try_cast(e."payment" AS double), 0) > 0
                THEN '现金'
            WHEN coalesce(try_cast(e."token_payment" AS double), 0) > 0
                THEN '代金券'
            ELSE '其他'
        END AS "支付方式",
        round(coalesce(try_cast(e."payment" AS double), 0) / 100.0, 2) AS "现金金额_元",
        round(coalesce(try_cast(e."token_payment" AS double), 0) / 100.0, 2) AS "代币金额_元",
        round(
            CASE
                WHEN coalesce(try_cast(e."payment" AS double), 0) > 0
                    THEN try_cast(e."payment" AS double)
                ELSE coalesce(try_cast(e."token_payment" AS double), 0)
            END / 100.0,
            2
        ) AS "实付金额_元",
        coalesce(cast(e."order_id" AS varchar), '') AS "订单排序键"
    FROM ta.v_event_41 e
    LEFT JOIN
    (
        SELECT
            cast(u0."#account_id" AS varchar) AS "account_id",
            max(u0."nick_name") AS "nick_name",
            max(u0."region_id") AS "region_id",
            min(u0."create_role_time") AS "create_role_time"
        FROM ta.v_user_41 u0
        WHERE u0."domain" = 'release'
          AND u0."#account_id" IS NOT NULL
        GROUP BY cast(u0."#account_id" AS varchar)
    ) u
        ON cast(e."#account_id" AS varchar) = u."account_id"
    LEFT JOIN
    (
        SELECT
            try_cast(p0."product_id" AS bigint) AS "product_id",
            cast(p0."product_name" AS varchar) AS "product_name",
            max(cast(p0."product_type_one" AS varchar)) AS "product_type_one",
            max(cast(p0."product_type_two" AS varchar)) AS "product_type_two"
        FROM ta_ext.product_id_name_41 p0
        WHERE p0."product_id" IS NOT NULL
          AND p0."product_name" IS NOT NULL
        GROUP BY
            try_cast(p0."product_id" AS bigint),
            cast(p0."product_name" AS varchar)
    ) p
        ON try_cast(e."product_id" AS bigint) = p."product_id"
       AND cast(e."product_name" AS varchar) = p."product_name"
    WHERE ${PartDate:date}
      AND e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND cast(e."#account_id" AS varchar) = trim('${account_id}')
) t
ORDER BY
    "付费序号" ASC
