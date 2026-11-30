SELECT
    a.role_id AS "#account_id",
    u.ad_platform,
    u.region_id,
    date(u.create_role_time) AS create_time,
    a.end_time,
    a.battle_type,
    a.map_id,
    a.battle_result,
    date(a.paytime) AS paydate,
    a.paytime,
    a.product_id,
    a.product_name,
    a.product_type,
    a.payment,
    date_diff('second', a.end_time, a.paytime) AS longtime,
    1 AS first_pay
FROM
(
    SELECT
        p.role_id,
        p.paytime,
        p.product_id,
        p.product_name,
        p.product_type,
        p.payment,
        b."#event_time" AS end_time,
        coalesce(cast(b.battle_type AS varchar), b.battle_type_name) AS battle_type,
        b.map_id,
        b.battle_result,
        row_number() OVER
        (
            PARTITION BY p.role_id
            ORDER BY b."#event_time" DESC, b.battle_uid DESC
        ) AS battle_rank
    FROM
    (
        SELECT
            role_id,
            paytime,
            product_id,
            product_name,
            product_type,
            payment
        FROM
        (
            SELECT
                "#account_id" AS role_id,
                "#event_time" AS paytime,
                product_id,
                product_name,
                product_type,
                payment,
                row_number() OVER
                (
                    PARTITION BY "#account_id"
                    ORDER BY "#event_time", order_id, product_id
                ) AS pay_rank
            FROM ta.v_event_51
            WHERE "$part_date" >= '2026-11-16'
              AND "$part_event" = 'pay_log'
              AND domain = 'release'
              AND payment_method = '现金购买'
              AND payment > 0
              AND "#account_id" IS NOT NULL
        ) payments
        WHERE pay_rank = 1
    ) p
    LEFT JOIN ta.v_event_51 b
        ON p.role_id = b."#account_id"
       AND b."$part_date" >= '2026-11-16'
       AND b."$part_event" = 'battle_result'
       AND b.domain = 'release'
       AND b."#event_time" <= p.paytime
) a
INNER JOIN
(
    SELECT
        "#account_id",
        region_id,
        create_role_time,
        coalesce(nullif(trim(ad_platform), ''), '自然量') AS ad_platform
    FROM ta.v_user_51
    WHERE domain = 'release'
      AND create_role_time >= timestamp '2026-11-16 00:00:00'
) u
    ON a.role_id = u."#account_id"
WHERE a.battle_rank = 1
  AND date(u.create_role_time)${Time:time1}
ORDER BY create_time DESC, a.paytime DESC, a.role_id
