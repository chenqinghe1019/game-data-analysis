-- 一步两步（项目 22，ta.v_event_22）
-- 口径说明：
-- 1. 活跃赛季归属：取 log_in_out 中每个角色每天最后一条非空 season_id 与 region_id。
-- 2. 赛季前/中/后期划分：按（区服 region_id + 赛季 season_id）各自活跃总天数三等分（剔除不足 3 天的异常段），分别取前期最后一天、中期最后一天、后期最后一天。
-- 3. 英雄上阵来源：取 battle_log（全部 battle_type），优先从 heroobject 提取英雄ID（兼容 "Id"/"HeroId"/"hero_id"），若 heroobject 为空则回退到 hero_id / hero_name，并关联英雄映射维表。
-- 4. 上阵率口径：该赛季该阶段最后一天上阵该英雄的去重角色数 / 当天有战斗上阵记录的去重总角色数（保留 4 位小数）。
-- 5. 日期筛选：${PartDate:date} 建议覆盖目标赛季完整周期。

SELECT
    h.season AS "赛季",
    h.season_stage AS "赛季阶段",
    ROW_NUMBER() OVER (
        PARTITION BY h.season, h.stage_order
        ORDER BY ROUND(h.hero_users * 1.0000 / NULLIF(d.battle_users, 0), 4) DESC, h.hero_users DESC, h.hero_key ASC
    ) AS "上阵率排行",
    h.hero_key AS "英雄ID",
    COALESCE(m.hero_name, '未映射(' || h.hero_key || ')') AS "英雄名称",
    COALESCE(m.hero_attr, '未获取') AS "属性",
    COALESCE(m.quality_name, '未获取') AS "品质名",
    COALESCE(NULLIF(m.card_category, ''), '未获取') AS "卡分类",
    h.hero_users AS "英雄上阵人数",
    d.battle_users AS "当天战斗总人数",
    ROUND(h.hero_users * 1.0000 / NULLIF(d.battle_users, 0), 4) AS "英雄上阵率"
FROM (
    SELECT
        t.season,
        t.stage_order,
        t.season_stage,
        t.hero_key,
        COUNT(DISTINCT t.account_id) AS hero_users
    FROM (
        SELECT DISTINCT
            a.season,
            s.stage_order,
            s.season_stage,
            a.account_id,
            b.hero_key
        FROM (
            SELECT
                "#account_id" AS account_id,
                DATE("$part_date") AS event_date,
                COALESCE(MAX_BY(CAST("region_id" AS VARCHAR), "#event_time"), '未知') AS region_id,
                MAX_BY(TRY_CAST("season_id" AS BIGINT), "#event_time") AS season
            FROM ta.v_event_22
            WHERE "$part_event" = 'log_in_out'
              AND ${PartDate:date}
              AND TRY_CAST("season_id" AS BIGINT) IS NOT NULL
            GROUP BY 1, 2
        ) a
        INNER JOIN (
            SELECT
                rs.region_id,
                rs.season,
                st.stage_order,
                st.season_stage,
                st.stage_last_date
            FROM (
                SELECT
                    COALESCE(CAST("region_id" AS VARCHAR), '未知') AS region_id,
                    TRY_CAST("season_id" AS BIGINT) AS season,
                    MIN(DATE("$part_date")) AS min_date,
                    MAX(DATE("$part_date")) AS max_date,
                    DATE_DIFF('day', MIN(DATE("$part_date")), MAX(DATE("$part_date"))) + 1 AS season_days
                FROM ta.v_event_22
                WHERE "$part_event" = 'log_in_out'
                  AND ${PartDate:date}
                  AND TRY_CAST("season_id" AS BIGINT) IS NOT NULL
                GROUP BY 1, 2
                HAVING DATE_DIFF('day', MIN(DATE("$part_date")), MAX(DATE("$part_date"))) + 1 >= 3
            ) rs
            CROSS JOIN UNNEST(
                ARRAY[
                    CAST(ROW(1, '前期', DATE_ADD('day', CAST(FLOOR(rs.season_days / 3.0) AS BIGINT) - 1, rs.min_date)) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE)),
                    CAST(ROW(2, '中期', DATE_ADD('day', CAST(FLOOR(rs.season_days * 2.0 / 3.0) AS BIGINT) - 1, rs.min_date)) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE)),
                    CAST(ROW(3, '后期', rs.max_date) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE))
                ]
            ) AS st(stage_order, season_stage, stage_last_date)
        ) s
            ON a.region_id = s.region_id
           AND a.season = s.season
           AND a.event_date = s.stage_last_date
        INNER JOIN (
            SELECT DISTINCT
                e."#account_id" AS account_id,
                DATE(e."$part_date") AS event_date,
                COALESCE(CAST(CAST(TRY_CAST(TRIM(u.hero_key) AS DOUBLE) AS BIGINT) AS VARCHAR), TRIM(u.hero_key)) AS hero_key
            FROM ta.v_event_22 e
            CROSS JOIN UNNEST(
                CASE
                    WHEN e.heroobject IS NOT NULL
                     AND CARDINALITY(REGEXP_EXTRACT_ALL(CAST(e.heroobject AS VARCHAR), '"(?:HeroId|hero_id|Id|id)"\s*:\s*"?([A-Za-z0-9_]+)"?', 1)) > 0
                    THEN REGEXP_EXTRACT_ALL(CAST(e.heroobject AS VARCHAR), '"(?:HeroId|hero_id|Id|id)"\s*:\s*"?([A-Za-z0-9_]+)"?', 1)
                    WHEN NULLIF(TRIM(CAST(e.hero_id AS VARCHAR)), '') IS NOT NULL
                    THEN ARRAY[TRIM(CAST(e.hero_id AS VARCHAR))]
                    WHEN NULLIF(TRIM(CAST(e.hero_name AS VARCHAR)), '') IS NOT NULL
                    THEN ARRAY[TRIM(CAST(e.hero_name AS VARCHAR))]
                    ELSE ARRAY[]
                END
            ) AS u(hero_key)
            WHERE e."$part_event" = 'battle_log'
              AND ${PartDate:date}
              AND TRIM(u.hero_key) <> ''
        ) b
            ON a.account_id = b.account_id
           AND a.event_date = b.event_date
    ) t
    GROUP BY 1, 2, 3, 4
) h
INNER JOIN (
    SELECT
        t.season,
        t.stage_order,
        t.season_stage,
        COUNT(DISTINCT t.account_id) AS battle_users
    FROM (
        SELECT DISTINCT
            a.season,
            s.stage_order,
            s.season_stage,
            a.account_id
        FROM (
            SELECT
                "#account_id" AS account_id,
                DATE("$part_date") AS event_date,
                COALESCE(MAX_BY(CAST("region_id" AS VARCHAR), "#event_time"), '未知') AS region_id,
                MAX_BY(TRY_CAST("season_id" AS BIGINT), "#event_time") AS season
            FROM ta.v_event_22
            WHERE "$part_event" = 'log_in_out'
              AND ${PartDate:date}
              AND TRY_CAST("season_id" AS BIGINT) IS NOT NULL
            GROUP BY 1, 2
        ) a
        INNER JOIN (
            SELECT
                rs.region_id,
                rs.season,
                st.stage_order,
                st.season_stage,
                st.stage_last_date
            FROM (
                SELECT
                    COALESCE(CAST("region_id" AS VARCHAR), '未知') AS region_id,
                    TRY_CAST("season_id" AS BIGINT) AS season,
                    MIN(DATE("$part_date")) AS min_date,
                    MAX(DATE("$part_date")) AS max_date,
                    DATE_DIFF('day', MIN(DATE("$part_date")), MAX(DATE("$part_date"))) + 1 AS season_days
                FROM ta.v_event_22
                WHERE "$part_event" = 'log_in_out'
                  AND ${PartDate:date}
                  AND TRY_CAST("season_id" AS BIGINT) IS NOT NULL
                GROUP BY 1, 2
                HAVING DATE_DIFF('day', MIN(DATE("$part_date")), MAX(DATE("$part_date"))) + 1 >= 3
            ) rs
            CROSS JOIN UNNEST(
                ARRAY[
                    CAST(ROW(1, '前期', DATE_ADD('day', CAST(FLOOR(rs.season_days / 3.0) AS BIGINT) - 1, rs.min_date)) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE)),
                    CAST(ROW(2, '中期', DATE_ADD('day', CAST(FLOOR(rs.season_days * 2.0 / 3.0) AS BIGINT) - 1, rs.min_date)) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE)),
                    CAST(ROW(3, '后期', rs.max_date) AS ROW(stage_order INTEGER, season_stage VARCHAR, stage_last_date DATE))
                ]
            ) AS st(stage_order, season_stage, stage_last_date)
        ) s
            ON a.region_id = s.region_id
           AND a.season = s.season
           AND a.event_date = s.stage_last_date
        INNER JOIN (
            SELECT DISTINCT
                e."#account_id" AS account_id,
                DATE(e."$part_date") AS event_date
            FROM ta.v_event_22 e
            WHERE e."$part_event" = 'battle_log'
              AND ${PartDate:date}
              AND (
                  (e.heroobject IS NOT NULL AND CARDINALITY(REGEXP_EXTRACT_ALL(CAST(e.heroobject AS VARCHAR), '"(?:HeroId|hero_id|Id|id)"\s*:\s*"?([A-Za-z0-9_]+)"?', 1)) > 0)
                  OR NULLIF(TRIM(CAST(e.hero_id AS VARCHAR)), '') IS NOT NULL
                  OR NULLIF(TRIM(CAST(e.hero_name AS VARCHAR)), '') IS NOT NULL
              )
        ) b
            ON a.account_id = b.account_id
           AND a.event_date = b.event_date
    ) t
    GROUP BY 1, 2, 3
) d
    ON h.season = d.season
   AND h.stage_order = d.stage_order
LEFT JOIN (
    SELECT *
    FROM (
        VALUES
            ('1', '乌巴', '火', 2, '史诗', '狗粮卡'),
            ('2', '巨力艾斯', '火', 3, '传说', '传说卡'),
            ('3', '暴龙加加', '火', 4, '传说+', '传说+'),
            ('4', '鸣火小吉娜', '火', 4, '传说+', '传说+'),
            ('5', '托尔索', '火', 3, '传说', '传说卡'),
            ('6', '蛮锤塔利', '火', 3, '传说', '传说卡'),
            ('7', '达达', '火', 1, '精英', '狗粮卡'),
            ('8', '篮球基', '火', 2, '史诗', '狗粮卡'),
            ('9', '鬼火少女樱', '火', 3, '传说', '传说卡'),
            ('10', '红衣小舞', '火', 3, '传说', '传说卡'),
            ('11', '猎手芬恩', '水', 2, '史诗', '狗粮卡'),
            ('12', '人鱼玛丽娅', '水', 3, '传说', '传说卡'),
            ('13', '冰人萨米', '水', 3, '传说', '传说卡'),
            ('14', '雪女斯卡蒂', '水', 4, '传说+', '传说+'),
            ('15', '极寒洛洛', '水', 3, '传说', '传说卡'),
            ('16', '神盾阿克', '水', 4, '传说+', '传说+'),
            ('17', '阿奎', '水', 1, '精英', '狗粮卡'),
            ('18', '唱跳基', '水', 2, '史诗', '狗粮卡'),
            ('19', '菠萝仔', '水', 3, '传说', '传说卡'),
            ('20', '冰小月', '水', 3, '传说', '传说卡'),
            ('21', '旋风葵妮', '木', 2, '史诗', '狗粮卡'),
            ('22', '花仙阿黛拉', '木', 4, '传说+', '传说+'),
            ('23', '韦斯夫妇', '木', 3, '传说', '传说卡'),
            ('24', '百鸟神佩吉', '木', 4, '传说+', '传说+'),
            ('25', '剑圣奥利弗', '木', 3, '传说', '传说卡'),
            ('26', '小园丁莉莉', '木', 3, '传说', '传说卡'),
            ('27', '瓦兰', '木', 1, '精英', '狗粮卡'),
            ('28', '功夫基', '木', 2, '史诗', '狗粮卡'),
            ('29', '葱葱公主', '木', 3, '传说', '传说卡'),
            ('30', '嗨啦噜王子', '木', 3, '传说', '传说卡'),
            ('31', '酋长奥特', '光', 2, '史诗', '狗粮卡'),
            ('32', '大天使米勒', '光', 3, '传说', '传说卡'),
            ('33', '雷神左尔', '光', 3, '传说', '传说卡'),
            ('34', '月神露西亚', '光', 4, '传说+', '传说+'),
            ('35', '万伏小蓝星', '光', 4, '传说+', '传说+'),
            ('36', '太阳神夏夏', '光', 4, '传说+', '传说+'),
            ('37', '巴里奥', '光', 1, '精英', '狗粮卡'),
            ('38', '光之基', '光', 3, '传说', '传说卡'),
            ('39', '比利小琴', '光', 3, '传说', '传说卡'),
            ('40', '流光莱利', '光', 2, '史诗', '狗粮卡'),
            ('41', '爆破哈比', '暗', 2, '史诗', '狗粮卡'),
            ('42', '小甜心爱洛', '暗', 4, '传说+', '传说+'),
            ('43', '猩红塞拉斯', '暗', 4, '传说+', '传说+'),
            ('44', '时空主温温', '暗', 4, '传说+', '传说+'),
            ('45', '魔女法琳娜', '暗', 3, '传说', '传说卡'),
            ('46', '狐妖贝拉', '暗', 3, '传说', '传说卡'),
            ('47', '克特', '暗', 1, '精英', '狗粮卡'),
            ('48', '暗之基', '暗', 3, '传说', '传说卡'),
            ('49', '断月镰希芙', '暗', 3, '传说', '传说卡'),
            ('50', '蘑菇朵朵', '暗', 2, '史诗', '狗粮卡'),
            ('51', '天才刘昴星', '火', 4, '传说+', '传说+'),
            ('52', '波大侠', '木', 4, '传说+', '传说+'),
            ('54', '五娃', '水', 4, '传说+', '传说+'),
            ('55', '蛤蟆精', '火', 2, '史诗', '狗粮卡'),
            ('57', '哀木涕', '木', 4, '传说+', '传说+'),
            ('59', '奥特曼赛文', '光', 4, '传说+', '传说+'),
            ('60', '西格拉斯', '火', 2, '史诗', '狗粮卡'),
            ('61', '常山赵子龙', '水', 4, '传说+', '传说+'),
            ('71', '天权星奥拉', '永恒', 5, '远古', ''),
            ('72', '摇光星艾琪', '永恒', 5, '远古', ''),
            ('73', '天枢星娜娜', '永恒', 5, '远古', ''),
            ('74', '禄存星安安', '永恒', 5, '远古', ''),
            ('75', '武曲星琳琳', '永恒', 5, '远古', ''),
            ('76', '朱雀尊绯绯', '永恒', 5, '远古', ''),
            ('77', '白虎尊小满', '永恒', 5, '远古', ''),
            ('81', '神女轻音', '光', 4, '传说+', '传说+'),
            ('82', '精灵神鹿鹿', '光', 4, '传说+', '传说+'),
            ('83', '绘世神小悠', '光', 4, '传说+', '传说+'),
            ('84', '驭灵神陶陶', '光', 4, '传说+', '传说+'),
            ('91', '歌姬妮妮', '暗', 4, '传说+', '传说+'),
            ('92', '破坏神娜娜', '暗', 4, '传说+', '传说+'),
            ('93', '女皇伊琳娜', '暗', 4, '传说+', '传说+'),
            ('94', '黑暗神魅魅', '暗', 4, '传说+', '传说+'),
            ('95', '时空神娜娜', '暗', 4, '传说+', '传说+'),
            ('96', '冥神伊莉丝', '暗', 4, '传说+', '传说+'),
            ('102', '小鲁', '火', 0, '普通', '狗粮卡'),
            ('112', '小古', '水', 0, '普通', '狗粮卡'),
            ('122', '小荼', '木', 0, '普通', '狗粮卡'),
            ('132', '小光', '光', 0, '普通', '狗粮卡'),
            ('133', '小暗', '暗', 0, '普通', '狗粮卡'),
            ('134', '光', '暗', 0, '普通', '狗粮卡'),
            ('10001', '西格拉斯', '火', 2, '史诗', '狗粮卡'),
            ('10002', '猎手芬恩', '水', 2, '史诗', '狗粮卡'),
            ('10003', '旋风葵妮', '木', 2, '史诗', '狗粮卡'),
            ('10004', '篮球只因', '火', 2, '史诗', '狗粮卡')
    ) AS v(hero_id, hero_name, hero_attr, quality_code, quality_name, card_category)
) m
    ON h.hero_key = m.hero_id
ORDER BY
    h.season ASC,
    h.stage_order ASC,
    "上阵率排行" ASC
;
