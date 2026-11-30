SELECT
    CASE
        WHEN grouping(t."渠道新增日期")=1 THEN '汇总'
        ELSE cast(t."渠道新增日期" AS varchar)
    END "渠道新增日期",

    t."用户来源ID",
    t."微端包ID",
    t."微端包名称",
    t."新增类型",
    t."媒体平台",

    sum(t."渠道新增玩家数") "渠道新增玩家数",

    sum(t."D1付费人数") "D1付费人数",

    round(
        sum(
            if(
                date_add(
                    'day',
                    0,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第1日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        0,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存1",

    round(
        sum(
            if(
                date_add(
                    'day',
                    1,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第2日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        1,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存2",

    round(
        sum(
            if(
                date_add(
                    'day',
                    2,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第3日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        2,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存3",

    round(
        sum(
            if(
                date_add(
                    'day',
                    3,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第4日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        3,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存4",

    round(
        sum(
            if(
                date_add(
                    'day',
                    4,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第5日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        4,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存5",

    round(
        sum(
            if(
                date_add(
                    'day',
                    5,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第6日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        5,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存6",

    round(
        sum(
            if(
                date_add(
                    'day',
                    6,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第7日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        6,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存7",

    round(
        sum(
            if(
                date_add(
                    'day',
                    7,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第8日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        7,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存8",

    round(
        sum(
            if(
                date_add(
                    'day',
                    8,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第9日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        8,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存9",

    round(
        sum(
            if(
                date_add(
                    'day',
                    9,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第10日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        9,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存10",

    round(
        sum(
            if(
                date_add(
                    'day',
                    10,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第11日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        10,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存11",

    round(
        sum(
            if(
                date_add(
                    'day',
                    11,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第12日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        11,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存12",

    round(
        sum(
            if(
                date_add(
                    'day',
                    12,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第13日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        12,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存13",

    round(
        sum(
            if(
                date_add(
                    'day',
                    13,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第14日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        13,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存14",

    round(
        sum(
            if(
                date_add(
                    'day',
                    14,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第15日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        14,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存15",

    round(
        sum(
            if(
                date_add(
                    'day',
                    15,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第16日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        15,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存16",

    round(
        sum(
            if(
                date_add(
                    'day',
                    16,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第17日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        16,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存17",

    round(
        sum(
            if(
                date_add(
                    'day',
                    17,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第18日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        17,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存18",

    round(
        sum(
            if(
                date_add(
                    'day',
                    18,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第19日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        18,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存19",

    round(
        sum(
            if(
                date_add(
                    'day',
                    19,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第20日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        19,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存20",

    round(
        sum(
            if(
                date_add(
                    'day',
                    20,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第21日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        20,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存21",

    round(
        sum(
            if(
                date_add(
                    'day',
                    21,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第22日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        21,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存22",

    round(
        sum(
            if(
                date_add(
                    'day',
                    22,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第23日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        22,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存23",

    round(
        sum(
            if(
                date_add(
                    'day',
                    23,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第24日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        23,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存24",

    round(
        sum(
            if(
                date_add(
                    'day',
                    24,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第25日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        24,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存25",

    round(
        sum(
            if(
                date_add(
                    'day',
                    25,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第26日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        25,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存26",

    round(
        sum(
            if(
                date_add(
                    'day',
                    26,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第27日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        26,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存27",

    round(
        sum(
            if(
                date_add(
                    'day',
                    27,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第28日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        27,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存28",

    round(
        sum(
            if(
                date_add(
                    'day',
                    28,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第29日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        28,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存29",

    round(
        sum(
            if(
                date_add(
                    'day',
                    29,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第30日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        29,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存30",

    round(
        sum(
            if(
                date_add(
                    'day',
                    30,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第31日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        30,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存31",

    round(
        sum(
            if(
                date_add(
                    'day',
                    31,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第32日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        31,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存32",

    round(
        sum(
            if(
                date_add(
                    'day',
                    32,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第33日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        32,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存33",

    round(
        sum(
            if(
                date_add(
                    'day',
                    33,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第34日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        33,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存34",

    round(
        sum(
            if(
                date_add(
                    'day',
                    34,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第35日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        34,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存35",

    round(
        sum(
            if(
                date_add(
                    'day',
                    35,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第36日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        35,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存36",

    round(
        sum(
            if(
                date_add(
                    'day',
                    36,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第37日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        36,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存37",

    round(
        sum(
            if(
                date_add(
                    'day',
                    37,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第38日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        37,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存38",

    round(
        sum(
            if(
                date_add(
                    'day',
                    38,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第39日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        38,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存39",

    round(
        sum(
            if(
                date_add(
                    'day',
                    39,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第40日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        39,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存40",

    round(
        sum(
            if(
                date_add(
                    'day',
                    40,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第41日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        40,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存41",

    round(
        sum(
            if(
                date_add(
                    'day',
                    41,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第42日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        41,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存42",

    round(
        sum(
            if(
                date_add(
                    'day',
                    42,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第43日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        42,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存43",

    round(
        sum(
            if(
                date_add(
                    'day',
                    43,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第44日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        43,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存44",

    round(
        sum(
            if(
                date_add(
                    'day',
                    44,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第45日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        44,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存45",

    round(
        sum(
            if(
                date_add(
                    'day',
                    45,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第46日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        45,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存46",

    round(
        sum(
            if(
                date_add(
                    'day',
                    46,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第47日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        46,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存47",

    round(
        sum(
            if(
                date_add(
                    'day',
                    47,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第48日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        47,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存48",

    round(
        sum(
            if(
                date_add(
                    'day',
                    48,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第49日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        48,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存49",

    round(
        sum(
            if(
                date_add(
                    'day',
                    49,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第50日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        49,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存50",

    round(
        sum(
            if(
                date_add(
                    'day',
                    50,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第51日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        50,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存51",

    round(
        sum(
            if(
                date_add(
                    'day',
                    51,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第52日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        51,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存52",

    round(
        sum(
            if(
                date_add(
                    'day',
                    52,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第53日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        52,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存53",

    round(
        sum(
            if(
                date_add(
                    'day',
                    53,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第54日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        53,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存54",

    round(
        sum(
            if(
                date_add(
                    'day',
                    54,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第55日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        54,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存55",

    round(
        sum(
            if(
                date_add(
                    'day',
                    55,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第56日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        55,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存56",

    round(
        sum(
            if(
                date_add(
                    'day',
                    56,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第57日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        56,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存57",

    round(
        sum(
            if(
                date_add(
                    'day',
                    57,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第58日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        57,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存58",

    round(
        sum(
            if(
                date_add(
                    'day',
                    58,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第59日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        58,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存59",

    round(
        sum(
            if(
                date_add(
                    'day',
                    59,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第60日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        59,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存60",

    round(
        sum(
            if(
                date_add(
                    'day',
                    60,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第61日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        60,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存61",

    round(
        sum(
            if(
                date_add(
                    'day',
                    61,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第62日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        61,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存62",

    round(
        sum(
            if(
                date_add(
                    'day',
                    62,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第63日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        62,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存63",

    round(
        sum(
            if(
                date_add(
                    'day',
                    63,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第64日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        63,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存64",

    round(
        sum(
            if(
                date_add(
                    'day',
                    64,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第65日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        64,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存65",

    round(
        sum(
            if(
                date_add(
                    'day',
                    65,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第66日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        65,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存66",

    round(
        sum(
            if(
                date_add(
                    'day',
                    66,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第67日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        66,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存67",

    round(
        sum(
            if(
                date_add(
                    'day',
                    67,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第68日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        67,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存68",

    round(
        sum(
            if(
                date_add(
                    'day',
                    68,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第69日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        68,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存69",

    round(
        sum(
            if(
                date_add(
                    'day',
                    69,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第70日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        69,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存70",

    round(
        sum(
            if(
                date_add(
                    'day',
                    70,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第71日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        70,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存71",

    round(
        sum(
            if(
                date_add(
                    'day',
                    71,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第72日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        71,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存72",

    round(
        sum(
            if(
                date_add(
                    'day',
                    72,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第73日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        72,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存73",

    round(
        sum(
            if(
                date_add(
                    'day',
                    73,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第74日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        73,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存74",

    round(
        sum(
            if(
                date_add(
                    'day',
                    74,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第75日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        74,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存75",

    round(
        sum(
            if(
                date_add(
                    'day',
                    75,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第76日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        75,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存76",

    round(
        sum(
            if(
                date_add(
                    'day',
                    76,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第77日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        76,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存77",

    round(
        sum(
            if(
                date_add(
                    'day',
                    77,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第78日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        77,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存78",

    round(
        sum(
            if(
                date_add(
                    'day',
                    78,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第79日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        78,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存79",

    round(
        sum(
            if(
                date_add(
                    'day',
                    79,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第80日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        79,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存80",

    round(
        sum(
            if(
                date_add(
                    'day',
                    80,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第81日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        80,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存81",

    round(
        sum(
            if(
                date_add(
                    'day',
                    81,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第82日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        81,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存82",

    round(
        sum(
            if(
                date_add(
                    'day',
                    82,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第83日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        82,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存83",

    round(
        sum(
            if(
                date_add(
                    'day',
                    83,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第84日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        83,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存84",

    round(
        sum(
            if(
                date_add(
                    'day',
                    84,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第85日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        84,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存85",

    round(
        sum(
            if(
                date_add(
                    'day',
                    85,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第86日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        85,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存86",

    round(
        sum(
            if(
                date_add(
                    'day',
                    86,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第87日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        86,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存87",

    round(
        sum(
            if(
                date_add(
                    'day',
                    87,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第88日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        87,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存88",

    round(
        sum(
            if(
                date_add(
                    'day',
                    88,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第89日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        88,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存89",

    round(
        sum(
            if(
                date_add(
                    'day',
                    89,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第90日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        89,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存90",

    round(
        sum(
            if(
                date_add(
                    'day',
                    90,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第91日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        90,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存91",

    round(
        sum(
            if(
                date_add(
                    'day',
                    91,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第92日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        91,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存92",

    round(
        sum(
            if(
                date_add(
                    'day',
                    92,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第93日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        92,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存93",

    round(
        sum(
            if(
                date_add(
                    'day',
                    93,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第94日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        93,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存94",

    round(
        sum(
            if(
                date_add(
                    'day',
                    94,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第95日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        94,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存95",

    round(
        sum(
            if(
                date_add(
                    'day',
                    95,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第96日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        95,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存96",

    round(
        sum(
            if(
                date_add(
                    'day',
                    96,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第97日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        96,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存97",

    round(
        sum(
            if(
                date_add(
                    'day',
                    97,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第98日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        97,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存98",

    round(
        sum(
            if(
                date_add(
                    'day',
                    98,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第99日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        98,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存99",

    round(
        sum(
            if(
                date_add(
                    'day',
                    99,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第100日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        99,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存100",

    round(
        sum(
            if(
                date_add(
                    'day',
                    100,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第101日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        100,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存101",

    round(
        sum(
            if(
                date_add(
                    'day',
                    101,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第102日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        101,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存102",

    round(
        sum(
            if(
                date_add(
                    'day',
                    102,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第103日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        102,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存103",

    round(
        sum(
            if(
                date_add(
                    'day',
                    103,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第104日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        103,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存104",

    round(
        sum(
            if(
                date_add(
                    'day',
                    104,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第105日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        104,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存105",

    round(
        sum(
            if(
                date_add(
                    'day',
                    105,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第106日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        105,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存106",

    round(
        sum(
            if(
                date_add(
                    'day',
                    106,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第107日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        106,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存107",

    round(
        sum(
            if(
                date_add(
                    'day',
                    107,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第108日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        107,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存108",

    round(
        sum(
            if(
                date_add(
                    'day',
                    108,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第109日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        108,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存109",

    round(
        sum(
            if(
                date_add(
                    'day',
                    109,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第110日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        109,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存110",

    round(
        sum(
            if(
                date_add(
                    'day',
                    110,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第111日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        110,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存111",

    round(
        sum(
            if(
                date_add(
                    'day',
                    111,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第112日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        111,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存112",

    round(
        sum(
            if(
                date_add(
                    'day',
                    112,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第113日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        112,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存113",

    round(
        sum(
            if(
                date_add(
                    'day',
                    113,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第114日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        113,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存114",

    round(
        sum(
            if(
                date_add(
                    'day',
                    114,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第115日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        114,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存115",

    round(
        sum(
            if(
                date_add(
                    'day',
                    115,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第116日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        115,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存116",

    round(
        sum(
            if(
                date_add(
                    'day',
                    116,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第117日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        116,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存117",

    round(
        sum(
            if(
                date_add(
                    'day',
                    117,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第118日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        117,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存118",

    round(
        sum(
            if(
                date_add(
                    'day',
                    118,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第119日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        118,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存119",

    round(
        sum(
            if(
                date_add(
                    'day',
                    119,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第120日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        119,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存120",

    round(
        sum(
            if(
                date_add(
                    'day',
                    120,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第121日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        120,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存121",

    round(
        sum(
            if(
                date_add(
                    'day',
                    121,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第122日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        121,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存122",

    round(
        sum(
            if(
                date_add(
                    'day',
                    122,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第123日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        122,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存123",

    round(
        sum(
            if(
                date_add(
                    'day',
                    123,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第124日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        123,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存124",

    round(
        sum(
            if(
                date_add(
                    'day',
                    124,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第125日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        124,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存125",

    round(
        sum(
            if(
                date_add(
                    'day',
                    125,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第126日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        125,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存126",

    round(
        sum(
            if(
                date_add(
                    'day',
                    126,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第127日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        126,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存127",

    round(
        sum(
            if(
                date_add(
                    'day',
                    127,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第128日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        127,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存128",

    round(
        sum(
            if(
                date_add(
                    'day',
                    128,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第129日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        128,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存129",

    round(
        sum(
            if(
                date_add(
                    'day',
                    129,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第130日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        129,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存130",

    round(
        sum(
            if(
                date_add(
                    'day',
                    130,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第131日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        130,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存131",

    round(
        sum(
            if(
                date_add(
                    'day',
                    131,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第132日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        131,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存132",

    round(
        sum(
            if(
                date_add(
                    'day',
                    132,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第133日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        132,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存133",

    round(
        sum(
            if(
                date_add(
                    'day',
                    133,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第134日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        133,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存134",

    round(
        sum(
            if(
                date_add(
                    'day',
                    134,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第135日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        134,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存135",

    round(
        sum(
            if(
                date_add(
                    'day',
                    135,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第136日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        135,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存136",

    round(
        sum(
            if(
                date_add(
                    'day',
                    136,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第137日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        136,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存137",

    round(
        sum(
            if(
                date_add(
                    'day',
                    137,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第138日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        137,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存138",

    round(
        sum(
            if(
                date_add(
                    'day',
                    138,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第139日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        138,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存139",

    round(
        sum(
            if(
                date_add(
                    'day',
                    139,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第140日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        139,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存140",

    round(
        sum(
            if(
                date_add(
                    'day',
                    140,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第141日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        140,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存141",

    round(
        sum(
            if(
                date_add(
                    'day',
                    141,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第142日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        141,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存142",

    round(
        sum(
            if(
                date_add(
                    'day',
                    142,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第143日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        142,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存143",

    round(
        sum(
            if(
                date_add(
                    'day',
                    143,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第144日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        143,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存144",

    round(
        sum(
            if(
                date_add(
                    'day',
                    144,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第145日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        144,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存145",

    round(
        sum(
            if(
                date_add(
                    'day',
                    145,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第146日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        145,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存146",

    round(
        sum(
            if(
                date_add(
                    'day',
                    146,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第147日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        146,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存147",

    round(
        sum(
            if(
                date_add(
                    'day',
                    147,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第148日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        147,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存148",

    round(
        sum(
            if(
                date_add(
                    'day',
                    148,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第149日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        148,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存149",

    round(
        sum(
            if(
                date_add(
                    'day',
                    149,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第150日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        149,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存150",

    round(
        sum(
            if(
                date_add(
                    'day',
                    150,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第151日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        150,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存151",

    round(
        sum(
            if(
                date_add(
                    'day',
                    151,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第152日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        151,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存152",

    round(
        sum(
            if(
                date_add(
                    'day',
                    152,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第153日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        152,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存153",

    round(
        sum(
            if(
                date_add(
                    'day',
                    153,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第154日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        153,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存154",

    round(
        sum(
            if(
                date_add(
                    'day',
                    154,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第155日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        154,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存155",

    round(
        sum(
            if(
                date_add(
                    'day',
                    155,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第156日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        155,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存156",

    round(
        sum(
            if(
                date_add(
                    'day',
                    156,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第157日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        156,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存157",

    round(
        sum(
            if(
                date_add(
                    'day',
                    157,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第158日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        157,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存158",

    round(
        sum(
            if(
                date_add(
                    'day',
                    158,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第159日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        158,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存159",

    round(
        sum(
            if(
                date_add(
                    'day',
                    159,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第160日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        159,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存160",

    round(
        sum(
            if(
                date_add(
                    'day',
                    160,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第161日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        160,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存161",

    round(
        sum(
            if(
                date_add(
                    'day',
                    161,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第162日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        161,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存162",

    round(
        sum(
            if(
                date_add(
                    'day',
                    162,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第163日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        162,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存163",

    round(
        sum(
            if(
                date_add(
                    'day',
                    163,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第164日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        163,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存164",

    round(
        sum(
            if(
                date_add(
                    'day',
                    164,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第165日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        164,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存165",

    round(
        sum(
            if(
                date_add(
                    'day',
                    165,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第166日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        165,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存166",

    round(
        sum(
            if(
                date_add(
                    'day',
                    166,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第167日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        166,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存167",

    round(
        sum(
            if(
                date_add(
                    'day',
                    167,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第168日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        167,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存168",

    round(
        sum(
            if(
                date_add(
                    'day',
                    168,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第169日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        168,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存169",

    round(
        sum(
            if(
                date_add(
                    'day',
                    169,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第170日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        169,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存170",

    round(
        sum(
            if(
                date_add(
                    'day',
                    170,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第171日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        170,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存171",

    round(
        sum(
            if(
                date_add(
                    'day',
                    171,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第172日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        171,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存172",

    round(
        sum(
            if(
                date_add(
                    'day',
                    172,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第173日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        172,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存173",

    round(
        sum(
            if(
                date_add(
                    'day',
                    173,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第174日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        173,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存174",

    round(
        sum(
            if(
                date_add(
                    'day',
                    174,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第175日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        174,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存175",

    round(
        sum(
            if(
                date_add(
                    'day',
                    175,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第176日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        175,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存176",

    round(
        sum(
            if(
                date_add(
                    'day',
                    176,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第177日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        176,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存177",

    round(
        sum(
            if(
                date_add(
                    'day',
                    177,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第178日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        177,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存178",

    round(
        sum(
            if(
                date_add(
                    'day',
                    178,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第179日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        178,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存179",

    round(
        sum(
            if(
                date_add(
                    'day',
                    179,
                    t."渠道新增日期"
                ) <= date_add('day',-1,current_date),
                t."第180日留存人数",
                0
            )
        ) * 1.0000
        / nullif(
            sum(
                if(
                    date_add(
                        'day',
                        179,
                        t."渠道新增日期"
                    ) <= date_add('day',-1,current_date),
                    t."D1付费人数",
                    0
                )
            ),
            0
        ),
        4
    ) "付费留存180"

FROM
(
    SELECT
        c."渠道新增日期",

        CASE
            WHEN grouping(c.active_channel)=1 THEN '汇总'
            ELSE c.active_channel
        END "用户来源ID",

        c.event_channel "微端包ID",
        c.channel_name "微端包名称",

        CASE
            WHEN grouping(c."新增类型")=1 THEN '汇总'
            ELSE c."新增类型"
        END "新增类型",

        CASE
            WHEN grouping(c.ad_platform)=1 THEN '汇总'
            ELSE c.ad_platform
        END "媒体平台",

        count(DISTINCT c."nb_open_id") "渠道新增玩家数",

        count(DISTINCT p0."nb_open_id") "D1付费人数",

        count(DISTINCT p0."nb_open_id") "第1日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=1,
                p0."nb_open_id",
                NULL
            )
        ) "第2日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=2,
                p0."nb_open_id",
                NULL
            )
        ) "第3日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=3,
                p0."nb_open_id",
                NULL
            )
        ) "第4日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=4,
                p0."nb_open_id",
                NULL
            )
        ) "第5日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=5,
                p0."nb_open_id",
                NULL
            )
        ) "第6日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=6,
                p0."nb_open_id",
                NULL
            )
        ) "第7日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=7,
                p0."nb_open_id",
                NULL
            )
        ) "第8日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=8,
                p0."nb_open_id",
                NULL
            )
        ) "第9日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=9,
                p0."nb_open_id",
                NULL
            )
        ) "第10日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=10,
                p0."nb_open_id",
                NULL
            )
        ) "第11日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=11,
                p0."nb_open_id",
                NULL
            )
        ) "第12日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=12,
                p0."nb_open_id",
                NULL
            )
        ) "第13日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=13,
                p0."nb_open_id",
                NULL
            )
        ) "第14日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=14,
                p0."nb_open_id",
                NULL
            )
        ) "第15日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=15,
                p0."nb_open_id",
                NULL
            )
        ) "第16日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=16,
                p0."nb_open_id",
                NULL
            )
        ) "第17日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=17,
                p0."nb_open_id",
                NULL
            )
        ) "第18日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=18,
                p0."nb_open_id",
                NULL
            )
        ) "第19日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=19,
                p0."nb_open_id",
                NULL
            )
        ) "第20日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=20,
                p0."nb_open_id",
                NULL
            )
        ) "第21日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=21,
                p0."nb_open_id",
                NULL
            )
        ) "第22日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=22,
                p0."nb_open_id",
                NULL
            )
        ) "第23日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=23,
                p0."nb_open_id",
                NULL
            )
        ) "第24日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=24,
                p0."nb_open_id",
                NULL
            )
        ) "第25日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=25,
                p0."nb_open_id",
                NULL
            )
        ) "第26日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=26,
                p0."nb_open_id",
                NULL
            )
        ) "第27日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=27,
                p0."nb_open_id",
                NULL
            )
        ) "第28日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=28,
                p0."nb_open_id",
                NULL
            )
        ) "第29日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=29,
                p0."nb_open_id",
                NULL
            )
        ) "第30日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=30,
                p0."nb_open_id",
                NULL
            )
        ) "第31日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=31,
                p0."nb_open_id",
                NULL
            )
        ) "第32日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=32,
                p0."nb_open_id",
                NULL
            )
        ) "第33日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=33,
                p0."nb_open_id",
                NULL
            )
        ) "第34日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=34,
                p0."nb_open_id",
                NULL
            )
        ) "第35日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=35,
                p0."nb_open_id",
                NULL
            )
        ) "第36日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=36,
                p0."nb_open_id",
                NULL
            )
        ) "第37日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=37,
                p0."nb_open_id",
                NULL
            )
        ) "第38日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=38,
                p0."nb_open_id",
                NULL
            )
        ) "第39日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=39,
                p0."nb_open_id",
                NULL
            )
        ) "第40日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=40,
                p0."nb_open_id",
                NULL
            )
        ) "第41日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=41,
                p0."nb_open_id",
                NULL
            )
        ) "第42日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=42,
                p0."nb_open_id",
                NULL
            )
        ) "第43日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=43,
                p0."nb_open_id",
                NULL
            )
        ) "第44日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=44,
                p0."nb_open_id",
                NULL
            )
        ) "第45日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=45,
                p0."nb_open_id",
                NULL
            )
        ) "第46日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=46,
                p0."nb_open_id",
                NULL
            )
        ) "第47日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=47,
                p0."nb_open_id",
                NULL
            )
        ) "第48日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=48,
                p0."nb_open_id",
                NULL
            )
        ) "第49日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=49,
                p0."nb_open_id",
                NULL
            )
        ) "第50日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=50,
                p0."nb_open_id",
                NULL
            )
        ) "第51日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=51,
                p0."nb_open_id",
                NULL
            )
        ) "第52日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=52,
                p0."nb_open_id",
                NULL
            )
        ) "第53日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=53,
                p0."nb_open_id",
                NULL
            )
        ) "第54日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=54,
                p0."nb_open_id",
                NULL
            )
        ) "第55日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=55,
                p0."nb_open_id",
                NULL
            )
        ) "第56日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=56,
                p0."nb_open_id",
                NULL
            )
        ) "第57日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=57,
                p0."nb_open_id",
                NULL
            )
        ) "第58日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=58,
                p0."nb_open_id",
                NULL
            )
        ) "第59日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=59,
                p0."nb_open_id",
                NULL
            )
        ) "第60日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=60,
                p0."nb_open_id",
                NULL
            )
        ) "第61日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=61,
                p0."nb_open_id",
                NULL
            )
        ) "第62日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=62,
                p0."nb_open_id",
                NULL
            )
        ) "第63日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=63,
                p0."nb_open_id",
                NULL
            )
        ) "第64日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=64,
                p0."nb_open_id",
                NULL
            )
        ) "第65日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=65,
                p0."nb_open_id",
                NULL
            )
        ) "第66日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=66,
                p0."nb_open_id",
                NULL
            )
        ) "第67日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=67,
                p0."nb_open_id",
                NULL
            )
        ) "第68日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=68,
                p0."nb_open_id",
                NULL
            )
        ) "第69日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=69,
                p0."nb_open_id",
                NULL
            )
        ) "第70日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=70,
                p0."nb_open_id",
                NULL
            )
        ) "第71日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=71,
                p0."nb_open_id",
                NULL
            )
        ) "第72日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=72,
                p0."nb_open_id",
                NULL
            )
        ) "第73日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=73,
                p0."nb_open_id",
                NULL
            )
        ) "第74日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=74,
                p0."nb_open_id",
                NULL
            )
        ) "第75日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=75,
                p0."nb_open_id",
                NULL
            )
        ) "第76日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=76,
                p0."nb_open_id",
                NULL
            )
        ) "第77日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=77,
                p0."nb_open_id",
                NULL
            )
        ) "第78日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=78,
                p0."nb_open_id",
                NULL
            )
        ) "第79日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=79,
                p0."nb_open_id",
                NULL
            )
        ) "第80日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=80,
                p0."nb_open_id",
                NULL
            )
        ) "第81日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=81,
                p0."nb_open_id",
                NULL
            )
        ) "第82日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=82,
                p0."nb_open_id",
                NULL
            )
        ) "第83日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=83,
                p0."nb_open_id",
                NULL
            )
        ) "第84日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=84,
                p0."nb_open_id",
                NULL
            )
        ) "第85日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=85,
                p0."nb_open_id",
                NULL
            )
        ) "第86日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=86,
                p0."nb_open_id",
                NULL
            )
        ) "第87日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=87,
                p0."nb_open_id",
                NULL
            )
        ) "第88日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=88,
                p0."nb_open_id",
                NULL
            )
        ) "第89日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=89,
                p0."nb_open_id",
                NULL
            )
        ) "第90日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=90,
                p0."nb_open_id",
                NULL
            )
        ) "第91日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=91,
                p0."nb_open_id",
                NULL
            )
        ) "第92日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=92,
                p0."nb_open_id",
                NULL
            )
        ) "第93日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=93,
                p0."nb_open_id",
                NULL
            )
        ) "第94日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=94,
                p0."nb_open_id",
                NULL
            )
        ) "第95日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=95,
                p0."nb_open_id",
                NULL
            )
        ) "第96日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=96,
                p0."nb_open_id",
                NULL
            )
        ) "第97日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=97,
                p0."nb_open_id",
                NULL
            )
        ) "第98日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=98,
                p0."nb_open_id",
                NULL
            )
        ) "第99日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=99,
                p0."nb_open_id",
                NULL
            )
        ) "第100日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=100,
                p0."nb_open_id",
                NULL
            )
        ) "第101日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=101,
                p0."nb_open_id",
                NULL
            )
        ) "第102日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=102,
                p0."nb_open_id",
                NULL
            )
        ) "第103日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=103,
                p0."nb_open_id",
                NULL
            )
        ) "第104日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=104,
                p0."nb_open_id",
                NULL
            )
        ) "第105日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=105,
                p0."nb_open_id",
                NULL
            )
        ) "第106日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=106,
                p0."nb_open_id",
                NULL
            )
        ) "第107日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=107,
                p0."nb_open_id",
                NULL
            )
        ) "第108日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=108,
                p0."nb_open_id",
                NULL
            )
        ) "第109日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=109,
                p0."nb_open_id",
                NULL
            )
        ) "第110日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=110,
                p0."nb_open_id",
                NULL
            )
        ) "第111日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=111,
                p0."nb_open_id",
                NULL
            )
        ) "第112日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=112,
                p0."nb_open_id",
                NULL
            )
        ) "第113日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=113,
                p0."nb_open_id",
                NULL
            )
        ) "第114日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=114,
                p0."nb_open_id",
                NULL
            )
        ) "第115日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=115,
                p0."nb_open_id",
                NULL
            )
        ) "第116日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=116,
                p0."nb_open_id",
                NULL
            )
        ) "第117日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=117,
                p0."nb_open_id",
                NULL
            )
        ) "第118日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=118,
                p0."nb_open_id",
                NULL
            )
        ) "第119日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=119,
                p0."nb_open_id",
                NULL
            )
        ) "第120日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=120,
                p0."nb_open_id",
                NULL
            )
        ) "第121日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=121,
                p0."nb_open_id",
                NULL
            )
        ) "第122日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=122,
                p0."nb_open_id",
                NULL
            )
        ) "第123日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=123,
                p0."nb_open_id",
                NULL
            )
        ) "第124日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=124,
                p0."nb_open_id",
                NULL
            )
        ) "第125日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=125,
                p0."nb_open_id",
                NULL
            )
        ) "第126日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=126,
                p0."nb_open_id",
                NULL
            )
        ) "第127日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=127,
                p0."nb_open_id",
                NULL
            )
        ) "第128日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=128,
                p0."nb_open_id",
                NULL
            )
        ) "第129日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=129,
                p0."nb_open_id",
                NULL
            )
        ) "第130日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=130,
                p0."nb_open_id",
                NULL
            )
        ) "第131日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=131,
                p0."nb_open_id",
                NULL
            )
        ) "第132日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=132,
                p0."nb_open_id",
                NULL
            )
        ) "第133日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=133,
                p0."nb_open_id",
                NULL
            )
        ) "第134日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=134,
                p0."nb_open_id",
                NULL
            )
        ) "第135日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=135,
                p0."nb_open_id",
                NULL
            )
        ) "第136日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=136,
                p0."nb_open_id",
                NULL
            )
        ) "第137日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=137,
                p0."nb_open_id",
                NULL
            )
        ) "第138日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=138,
                p0."nb_open_id",
                NULL
            )
        ) "第139日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=139,
                p0."nb_open_id",
                NULL
            )
        ) "第140日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=140,
                p0."nb_open_id",
                NULL
            )
        ) "第141日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=141,
                p0."nb_open_id",
                NULL
            )
        ) "第142日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=142,
                p0."nb_open_id",
                NULL
            )
        ) "第143日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=143,
                p0."nb_open_id",
                NULL
            )
        ) "第144日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=144,
                p0."nb_open_id",
                NULL
            )
        ) "第145日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=145,
                p0."nb_open_id",
                NULL
            )
        ) "第146日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=146,
                p0."nb_open_id",
                NULL
            )
        ) "第147日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=147,
                p0."nb_open_id",
                NULL
            )
        ) "第148日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=148,
                p0."nb_open_id",
                NULL
            )
        ) "第149日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=149,
                p0."nb_open_id",
                NULL
            )
        ) "第150日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=150,
                p0."nb_open_id",
                NULL
            )
        ) "第151日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=151,
                p0."nb_open_id",
                NULL
            )
        ) "第152日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=152,
                p0."nb_open_id",
                NULL
            )
        ) "第153日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=153,
                p0."nb_open_id",
                NULL
            )
        ) "第154日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=154,
                p0."nb_open_id",
                NULL
            )
        ) "第155日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=155,
                p0."nb_open_id",
                NULL
            )
        ) "第156日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=156,
                p0."nb_open_id",
                NULL
            )
        ) "第157日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=157,
                p0."nb_open_id",
                NULL
            )
        ) "第158日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=158,
                p0."nb_open_id",
                NULL
            )
        ) "第159日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=159,
                p0."nb_open_id",
                NULL
            )
        ) "第160日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=160,
                p0."nb_open_id",
                NULL
            )
        ) "第161日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=161,
                p0."nb_open_id",
                NULL
            )
        ) "第162日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=162,
                p0."nb_open_id",
                NULL
            )
        ) "第163日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=163,
                p0."nb_open_id",
                NULL
            )
        ) "第164日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=164,
                p0."nb_open_id",
                NULL
            )
        ) "第165日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=165,
                p0."nb_open_id",
                NULL
            )
        ) "第166日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=166,
                p0."nb_open_id",
                NULL
            )
        ) "第167日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=167,
                p0."nb_open_id",
                NULL
            )
        ) "第168日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=168,
                p0."nb_open_id",
                NULL
            )
        ) "第169日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=169,
                p0."nb_open_id",
                NULL
            )
        ) "第170日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=170,
                p0."nb_open_id",
                NULL
            )
        ) "第171日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=171,
                p0."nb_open_id",
                NULL
            )
        ) "第172日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=172,
                p0."nb_open_id",
                NULL
            )
        ) "第173日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=173,
                p0."nb_open_id",
                NULL
            )
        ) "第174日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=174,
                p0."nb_open_id",
                NULL
            )
        ) "第175日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=175,
                p0."nb_open_id",
                NULL
            )
        ) "第176日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=176,
                p0."nb_open_id",
                NULL
            )
        ) "第177日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=177,
                p0."nb_open_id",
                NULL
            )
        ) "第178日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=178,
                p0."nb_open_id",
                NULL
            )
        ) "第179日留存人数",

        count(
            DISTINCT if(
                date_diff(
                    'day',
                    c."渠道新增日期",
                    date(l.logindate)
                )=179,
                p0."nb_open_id",
                NULL
            )
        ) "第180日留存人数"

    FROM
    (
        SELECT
            z."nb_open_id",
            z.active_channel,
            z.ad_platform,
            z.event_channel,
            z."渠道新增日期",
            ch."channel_name",

            CASE
                WHEN z.active_channel IN ('3056211','3056214')
                THEN '转端用户'

                WHEN z.active_channel IN
                (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE
                        "channel_type" IN
                        (
                            '官方Android渠道',
                            '官方Apple渠道'
                        )
                )
                THEN '端包用户'
            END "新增类型"

        FROM
        (
            SELECT
                f."nb_open_id",
                f.event_channel,
                date(f.first_logindate_channel) "渠道新增日期",
                cast(date(f.first_logindate_channel) AS varchar) "$part_date",
                u.active_channel,
                u.ad_platform

            FROM
            (
                SELECT
                    "nb_open_id",

                    cast(
                        "channel_id" AS varchar
                    ) event_channel,

                    min("$part_date") first_logindate_channel

                FROM ta.v_event_41

                WHERE
                    "$part_date">='2025-10-16'

                    AND "$part_date"<=date_format(
                        current_date,
                        '%Y-%m-%d'
                    )

                    AND "$part_event"='in_out_log'

                    AND "domain"='release'

                    AND "nb_open_id" IS NOT NULL

                    AND trim(
                        cast(
                            "nb_open_id" AS varchar
                        )
                    )<>''

                    AND "channel_id" IS NOT NULL

                    AND cast(
                        "channel_id" AS varchar
                    ) IN
                    (
                        SELECT DISTINCT
                            cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE
                            "channel_type" IN
                            (
                                '官方Android渠道',
                                '官方Apple渠道'
                            )
                    )

                GROUP BY
                    "nb_open_id",
                    cast(
                        "channel_id" AS varchar
                    )
            ) f

            INNER JOIN
            (
                SELECT
                    s."nb_open_id",
                    s.active_channel,
                    s.ad_platform

                FROM
                (
                    SELECT
                        "nb_open_id",

                        min_by(
                            cast(
                                "channel_id" AS varchar
                            ),
                            "create_role_time"
                        ) active_channel,

                        min_by(
                            coalesce(
                                nullif(
                                    trim(
                                        cast(
                                            "ad_platform" AS varchar
                                        )
                                    ),
                                    ''
                                ),
                                'natural'
                            ),
                            "create_role_time"
                        ) ad_platform

                    FROM ta.v_user_41

                    WHERE
                        "domain"='release'

                        AND "nb_open_id" IS NOT NULL

                        AND trim(
                            cast(
                                "nb_open_id" AS varchar
                            )
                        )<>''

                        AND "channel_id" IS NOT NULL

                        AND "create_role_time" IS NOT NULL

                    GROUP BY
                        "nb_open_id"
                ) s

                WHERE
                    s.ad_platform ${Text:text3}

                    AND
                    (
                        s.active_channel IN ('3056211','3056214')

                        OR s.active_channel IN
                        (
                            SELECT DISTINCT
                                cast("channel_id" AS varchar)
                            FROM ta_ext.channel_id_41
                            WHERE
                                "channel_type" IN
                                (
                                    '官方Android渠道',
                                    '官方Apple渠道'
                                )
                        )
                    )
            ) u

                ON f."nb_open_id"=u."nb_open_id"

            WHERE
                f.event_channel IN
                (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE
                        "channel_type" IN
                        (
                            '官方Android渠道',
                            '官方Apple渠道'
                        )
                )
        ) z

        LEFT JOIN
        (
            SELECT
                cast(
                    "channel_id" AS varchar
                ) "channel_id",

                max(
                    coalesce(
                        nullif(
                            trim(
                                cast(
                                    "channel_name" AS varchar
                                )
                            ),
                            ''
                        ),
                        '未获取'
                    )
                ) "channel_name"

            FROM ta_ext.channel_id_41

            WHERE
                "channel_type" IN
                (
                    '官方Android渠道',
                    '官方Apple渠道'
                )

            GROUP BY
                cast(
                    "channel_id" AS varchar
                )
        ) ch

            ON z.event_channel=ch."channel_id"

        WHERE
            ${PartDate:date}
    ) c

    LEFT JOIN
    (
        SELECT
            "$part_date" paydate,
            "nb_open_id",
            cast("channel_id" AS varchar) event_channel

        FROM ta.v_event_41

        WHERE
            "$part_date">='2025-10-16'

            AND "$part_date"<=date_format(
                date_add('day',-1,current_date),
                '%Y-%m-%d'
            )

            AND "$part_event"='pay_log'

            AND "domain"='release'

            AND "nb_open_id" IS NOT NULL

            AND trim(cast("nb_open_id" AS varchar))<>''

            AND "channel_id" IS NOT NULL

            AND "payment">0

            AND cast("channel_id" AS varchar) IN
            (
                SELECT DISTINCT
                    cast("channel_id" AS varchar)
                FROM ta_ext.channel_id_41
                WHERE
                    "channel_type" IN
                    (
                        '官方Android渠道',
                        '官方Apple渠道'
                    )
            )

        GROUP BY
            "$part_date",
            "nb_open_id",
            cast("channel_id" AS varchar)
    ) p0

        ON c."nb_open_id"=p0."nb_open_id"

        AND c.event_channel=p0.event_channel

        AND date(p0.paydate)=c."渠道新增日期"

    LEFT JOIN
    (
        SELECT
            "$part_date" logindate,
            "nb_open_id",
            cast("channel_id" AS varchar) event_channel

        FROM ta.v_event_41

        WHERE
            "$part_date">='2025-10-16'

            AND "$part_date"<=date_format(
                date_add('day',-1,current_date),
                '%Y-%m-%d'
            )

            AND "$part_event"='in_out_log'

            AND "domain"='release'

            AND "nb_open_id" IS NOT NULL

            AND trim(cast("nb_open_id" AS varchar))<>''

            AND "channel_id" IS NOT NULL

            AND cast("channel_id" AS varchar) IN
            (
                SELECT DISTINCT
                    cast("channel_id" AS varchar)
                FROM ta_ext.channel_id_41
                WHERE
                    "channel_type" IN
                    (
                        '官方Android渠道',
                        '官方Apple渠道'
                    )
            )

        GROUP BY
            "$part_date",
            "nb_open_id",
            cast("channel_id" AS varchar)
    ) l

        ON c."nb_open_id"=l."nb_open_id"

        AND c.event_channel=l.event_channel

        AND p0."nb_open_id" IS NOT NULL

        AND date(l.logindate)
            BETWEEN c."渠道新增日期"
            AND date_add(
                'day',
                179,
                c."渠道新增日期"
            )

    GROUP BY GROUPING SETS
    (
        (
            c."渠道新增日期",
            c.active_channel,
            c.event_channel,
            c.channel_name,
            c."新增类型",
            c.ad_platform
        ),
        (
            c."渠道新增日期",
            c.active_channel,
            c.event_channel,
            c.channel_name,
            c."新增类型"
        ),
        (
            c."渠道新增日期",
            c.event_channel,
            c.channel_name,
            c.ad_platform
        ),
        (
            c."渠道新增日期",
            c.event_channel,
            c.channel_name
        )
    )
) t

GROUP BY GROUPING SETS
(
    (
        t."渠道新增日期",
        t."用户来源ID",
        t."微端包ID",
        t."微端包名称",
        t."新增类型",
        t."媒体平台"
    ),
    (
        t."用户来源ID",
        t."微端包ID",
        t."微端包名称",
        t."新增类型",
        t."媒体平台"
    )
)

ORDER BY
    if("渠道新增日期"='汇总',0,1),

    "渠道新增日期" DESC,

    "用户来源ID",

    "微端包ID",

    if("新增类型"='汇总',0,1),

    "新增类型",

    if("媒体平台"='汇总',0,1),

    "媒体平台"
;