-- 3056211 转端流水折算40%；3056214（抖小）转端流水100%；官方端包流水100%。
SELECT
    CASE
        WHEN grouping(t."渠道新增日期")=1 THEN '汇总'
        ELSE cast(t."渠道新增日期" AS varchar)
    END "渠道新增日期",

    t."用户来源ID",
    t."来源包体名称",
    t."微端包ID",
    t."微端包名称",
    t."新增类型",
    t."媒体平台",

    sum(t."渠道新增玩家数") "渠道新增玩家数",

    round(
        sum(
            if(
                date_add('day',0,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水1",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',0,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV1",

    round(
        sum(
            if(
                date_add('day',1,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水2",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',1,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV2",

    round(
        sum(
            if(
                date_add('day',2,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水3",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',2,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV3",

    round(
        sum(
            if(
                date_add('day',3,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水4",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',3,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV4",

    round(
        sum(
            if(
                date_add('day',4,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水5",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',4,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV5",

    round(
        sum(
            if(
                date_add('day',5,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水6",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',5,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV6",

    round(
        sum(
            if(
                date_add('day',6,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水7",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',6,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV7",

    round(
        sum(
            if(
                date_add('day',7,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水8",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',7,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV8",

    round(
        sum(
            if(
                date_add('day',8,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水9",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',8,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV9",

    round(
        sum(
            if(
                date_add('day',9,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水10",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',9,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV10",

    round(
        sum(
            if(
                date_add('day',10,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水11",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',10,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV11",

    round(
        sum(
            if(
                date_add('day',11,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水12",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',11,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV12",

    round(
        sum(
            if(
                date_add('day',12,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水13",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',12,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV13",

    round(
        sum(
            if(
                date_add('day',13,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水14",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',13,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV14",

    round(
        sum(
            if(
                date_add('day',14,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水15",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',14,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV15",

    round(
        sum(
            if(
                date_add('day',15,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水16",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',15,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV16",

    round(
        sum(
            if(
                date_add('day',16,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水17",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',16,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV17",

    round(
        sum(
            if(
                date_add('day',17,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水18",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',17,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV18",

    round(
        sum(
            if(
                date_add('day',18,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水19",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',18,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV19",

    round(
        sum(
            if(
                date_add('day',19,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水20",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',19,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV20",

    round(
        sum(
            if(
                date_add('day',20,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水21",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',20,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV21",

    round(
        sum(
            if(
                date_add('day',21,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水22",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',21,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV22",

    round(
        sum(
            if(
                date_add('day',22,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水23",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',22,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV23",

    round(
        sum(
            if(
                date_add('day',23,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水24",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',23,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV24",

    round(
        sum(
            if(
                date_add('day',24,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水25",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',24,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV25",

    round(
        sum(
            if(
                date_add('day',25,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水26",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',25,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV26",

    round(
        sum(
            if(
                date_add('day',26,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水27",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',26,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV27",

    round(
        sum(
            if(
                date_add('day',27,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水28",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',27,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV28",

    round(
        sum(
            if(
                date_add('day',28,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水29",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',28,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV29",

    round(
        sum(
            if(
                date_add('day',29,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水30",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',29,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV30",

    round(
        sum(
            if(
                date_add('day',30,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水31",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',30,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV31",

    round(
        sum(
            if(
                date_add('day',31,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水32",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',31,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV32",

    round(
        sum(
            if(
                date_add('day',32,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水33",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',32,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV33",

    round(
        sum(
            if(
                date_add('day',33,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水34",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',33,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV34",

    round(
        sum(
            if(
                date_add('day',34,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水35",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',34,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV35",

    round(
        sum(
            if(
                date_add('day',35,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水36",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',35,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV36",

    round(
        sum(
            if(
                date_add('day',36,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水37",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',36,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV37",

    round(
        sum(
            if(
                date_add('day',37,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水38",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',37,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV38",

    round(
        sum(
            if(
                date_add('day',38,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水39",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',38,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV39",

    round(
        sum(
            if(
                date_add('day',39,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水40",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',39,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV40",

    round(
        sum(
            if(
                date_add('day',40,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水41",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',40,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV41",

    round(
        sum(
            if(
                date_add('day',41,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水42",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',41,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV42",

    round(
        sum(
            if(
                date_add('day',42,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水43",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',42,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV43",

    round(
        sum(
            if(
                date_add('day',43,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水44",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',43,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV44",

    round(
        sum(
            if(
                date_add('day',44,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水45",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',44,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV45",

    round(
        sum(
            if(
                date_add('day',45,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水46",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',45,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV46",

    round(
        sum(
            if(
                date_add('day',46,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水47",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',46,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV47",

    round(
        sum(
            if(
                date_add('day',47,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水48",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',47,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV48",

    round(
        sum(
            if(
                date_add('day',48,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水49",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',48,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV49",

    round(
        sum(
            if(
                date_add('day',49,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水50",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',49,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV50",

    round(
        sum(
            if(
                date_add('day',50,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水51",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',50,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV51",

    round(
        sum(
            if(
                date_add('day',51,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水52",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',51,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV52",

    round(
        sum(
            if(
                date_add('day',52,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水53",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',52,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV53",

    round(
        sum(
            if(
                date_add('day',53,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水54",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',53,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV54",

    round(
        sum(
            if(
                date_add('day',54,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水55",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',54,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV55",

    round(
        sum(
            if(
                date_add('day',55,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水56",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',55,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV56",

    round(
        sum(
            if(
                date_add('day',56,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水57",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',56,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV57",

    round(
        sum(
            if(
                date_add('day',57,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水58",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',57,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV58",

    round(
        sum(
            if(
                date_add('day',58,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水59",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',58,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV59",

    round(
        sum(
            if(
                date_add('day',59,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水60",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',59,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV60",

    round(
        sum(
            if(
                date_add('day',60,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水61",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',60,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV61",

    round(
        sum(
            if(
                date_add('day',61,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水62",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',61,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV62",

    round(
        sum(
            if(
                date_add('day',62,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水63",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',62,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV63",

    round(
        sum(
            if(
                date_add('day',63,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水64",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',63,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV64",

    round(
        sum(
            if(
                date_add('day',64,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水65",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',64,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV65",

    round(
        sum(
            if(
                date_add('day',65,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水66",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',65,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV66",

    round(
        sum(
            if(
                date_add('day',66,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水67",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',66,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV67",

    round(
        sum(
            if(
                date_add('day',67,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水68",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',67,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV68",

    round(
        sum(
            if(
                date_add('day',68,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水69",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',68,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV69",

    round(
        sum(
            if(
                date_add('day',69,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水70",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',69,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV70",

    round(
        sum(
            if(
                date_add('day',70,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水71",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',70,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV71",

    round(
        sum(
            if(
                date_add('day',71,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水72",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',71,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV72",

    round(
        sum(
            if(
                date_add('day',72,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水73",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',72,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV73",

    round(
        sum(
            if(
                date_add('day',73,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水74",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',73,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV74",

    round(
        sum(
            if(
                date_add('day',74,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水75",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',74,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV75",

    round(
        sum(
            if(
                date_add('day',75,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水76",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',75,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV76",

    round(
        sum(
            if(
                date_add('day',76,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水77",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',76,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV77",

    round(
        sum(
            if(
                date_add('day',77,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水78",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',77,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV78",

    round(
        sum(
            if(
                date_add('day',78,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水79",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',78,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV79",

    round(
        sum(
            if(
                date_add('day',79,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水80",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',79,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV80",

    round(
        sum(
            if(
                date_add('day',80,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水81",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',80,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV81",

    round(
        sum(
            if(
                date_add('day',81,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水82",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',81,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV82",

    round(
        sum(
            if(
                date_add('day',82,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水83",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',82,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV83",

    round(
        sum(
            if(
                date_add('day',83,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水84",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',83,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV84",

    round(
        sum(
            if(
                date_add('day',84,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水85",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',84,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV85",

    round(
        sum(
            if(
                date_add('day',85,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水86",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',85,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV86",

    round(
        sum(
            if(
                date_add('day',86,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水87",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',86,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV87",

    round(
        sum(
            if(
                date_add('day',87,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水88",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',87,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV88",

    round(
        sum(
            if(
                date_add('day',88,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水89",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',88,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV89",

    round(
        sum(
            if(
                date_add('day',89,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水90",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',89,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV90",

    round(
        sum(
            if(
                date_add('day',90,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水91",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',90,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV91",

    round(
        sum(
            if(
                date_add('day',91,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水92",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',91,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV92",

    round(
        sum(
            if(
                date_add('day',92,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水93",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',92,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV93",

    round(
        sum(
            if(
                date_add('day',93,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水94",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',93,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV94",

    round(
        sum(
            if(
                date_add('day',94,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水95",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',94,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV95",

    round(
        sum(
            if(
                date_add('day',95,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水96",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',95,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV96",

    round(
        sum(
            if(
                date_add('day',96,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水97",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',96,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV97",

    round(
        sum(
            if(
                date_add('day',97,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水98",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',97,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV98",

    round(
        sum(
            if(
                date_add('day',98,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水99",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',98,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV99",

    round(
        sum(
            if(
                date_add('day',99,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水100",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',99,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV100",

    round(
        sum(
            if(
                date_add('day',100,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水101",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',100,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV101",

    round(
        sum(
            if(
                date_add('day',101,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水102",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',101,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV102",

    round(
        sum(
            if(
                date_add('day',102,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水103",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',102,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV103",

    round(
        sum(
            if(
                date_add('day',103,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水104",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',103,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV104",

    round(
        sum(
            if(
                date_add('day',104,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水105",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',104,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV105",

    round(
        sum(
            if(
                date_add('day',105,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水106",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',105,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV106",

    round(
        sum(
            if(
                date_add('day',106,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水107",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',106,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV107",

    round(
        sum(
            if(
                date_add('day',107,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水108",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',107,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV108",

    round(
        sum(
            if(
                date_add('day',108,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水109",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',108,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV109",

    round(
        sum(
            if(
                date_add('day',109,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水110",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',109,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV110",

    round(
        sum(
            if(
                date_add('day',110,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水111",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',110,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV111",

    round(
        sum(
            if(
                date_add('day',111,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水112",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',111,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV112",

    round(
        sum(
            if(
                date_add('day',112,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水113",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',112,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV113",

    round(
        sum(
            if(
                date_add('day',113,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水114",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',113,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV114",

    round(
        sum(
            if(
                date_add('day',114,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水115",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',114,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV115",

    round(
        sum(
            if(
                date_add('day',115,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水116",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',115,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV116",

    round(
        sum(
            if(
                date_add('day',116,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水117",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',116,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV117",

    round(
        sum(
            if(
                date_add('day',117,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水118",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',117,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV118",

    round(
        sum(
            if(
                date_add('day',118,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水119",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',118,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV119",

    round(
        sum(
            if(
                date_add('day',119,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水120",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',119,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV120",

    round(
        sum(
            if(
                date_add('day',120,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水121",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',120,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV121",

    round(
        sum(
            if(
                date_add('day',121,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水122",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',121,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV122",

    round(
        sum(
            if(
                date_add('day',122,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水123",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',122,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV123",

    round(
        sum(
            if(
                date_add('day',123,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水124",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',123,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV124",

    round(
        sum(
            if(
                date_add('day',124,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水125",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',124,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV125",

    round(
        sum(
            if(
                date_add('day',125,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水126",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',125,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV126",

    round(
        sum(
            if(
                date_add('day',126,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水127",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',126,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV127",

    round(
        sum(
            if(
                date_add('day',127,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水128",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',127,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV128",

    round(
        sum(
            if(
                date_add('day',128,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水129",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',128,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV129",

    round(
        sum(
            if(
                date_add('day',129,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水130",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',129,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV130",

    round(
        sum(
            if(
                date_add('day',130,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水131",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',130,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV131",

    round(
        sum(
            if(
                date_add('day',131,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水132",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',131,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV132",

    round(
        sum(
            if(
                date_add('day',132,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水133",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',132,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV133",

    round(
        sum(
            if(
                date_add('day',133,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水134",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',133,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV134",

    round(
        sum(
            if(
                date_add('day',134,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水135",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',134,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV135",

    round(
        sum(
            if(
                date_add('day',135,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水136",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',135,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV136",

    round(
        sum(
            if(
                date_add('day',136,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水137",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',136,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV137",

    round(
        sum(
            if(
                date_add('day',137,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水138",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',137,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV138",

    round(
        sum(
            if(
                date_add('day',138,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水139",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',138,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV139",

    round(
        sum(
            if(
                date_add('day',139,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水140",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',139,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV140",

    round(
        sum(
            if(
                date_add('day',140,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水141",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',140,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV141",

    round(
        sum(
            if(
                date_add('day',141,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水142",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',141,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV142",

    round(
        sum(
            if(
                date_add('day',142,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水143",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',142,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV143",

    round(
        sum(
            if(
                date_add('day',143,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水144",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',143,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV144",

    round(
        sum(
            if(
                date_add('day',144,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水145",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',144,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV145",

    round(
        sum(
            if(
                date_add('day',145,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水146",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',145,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV146",

    round(
        sum(
            if(
                date_add('day',146,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水147",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',146,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV147",

    round(
        sum(
            if(
                date_add('day',147,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水148",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',147,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV148",

    round(
        sum(
            if(
                date_add('day',148,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水149",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',148,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV149",

    round(
        sum(
            if(
                date_add('day',149,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水150",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',149,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV150",

    round(
        sum(
            if(
                date_add('day',150,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水151",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',150,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV151",

    round(
        sum(
            if(
                date_add('day',151,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水152",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',151,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV152",

    round(
        sum(
            if(
                date_add('day',152,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水153",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',152,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV153",

    round(
        sum(
            if(
                date_add('day',153,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水154",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',153,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV154",

    round(
        sum(
            if(
                date_add('day',154,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水155",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',154,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV155",

    round(
        sum(
            if(
                date_add('day',155,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水156",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',155,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV156",

    round(
        sum(
            if(
                date_add('day',156,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水157",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',156,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV157",

    round(
        sum(
            if(
                date_add('day',157,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水158",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',157,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV158",

    round(
        sum(
            if(
                date_add('day',158,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水159",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',158,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV159",

    round(
        sum(
            if(
                date_add('day',159,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水160",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',159,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV160",

    round(
        sum(
            if(
                date_add('day',160,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水161",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',160,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV161",

    round(
        sum(
            if(
                date_add('day',161,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水162",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',161,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV162",

    round(
        sum(
            if(
                date_add('day',162,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水163",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',162,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV163",

    round(
        sum(
            if(
                date_add('day',163,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水164",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',163,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV164",

    round(
        sum(
            if(
                date_add('day',164,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水165",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',164,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV165",

    round(
        sum(
            if(
                date_add('day',165,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水166",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',165,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV166",

    round(
        sum(
            if(
                date_add('day',166,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水167",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',166,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV167",

    round(
        sum(
            if(
                date_add('day',167,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水168",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',167,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV168",

    round(
        sum(
            if(
                date_add('day',168,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水169",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',168,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV169",

    round(
        sum(
            if(
                date_add('day',169,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水170",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',169,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV170",

    round(
        sum(
            if(
                date_add('day',170,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水171",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',170,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV171",

    round(
        sum(
            if(
                date_add('day',171,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水172",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',171,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV172",

    round(
        sum(
            if(
                date_add('day',172,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水173",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',172,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV173",

    round(
        sum(
            if(
                date_add('day',173,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水174",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',173,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV174",

    round(
        sum(
            if(
                date_add('day',174,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水175",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',174,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV175",

    round(
        sum(
            if(
                date_add('day',175,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水176",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',175,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV176",

    round(
        sum(
            if(
                date_add('day',176,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水177",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',176,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV177",

    round(
        sum(
            if(
                date_add('day',177,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水178",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',177,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV178",

    round(
        sum(
            if(
                date_add('day',178,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水179",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',178,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV179",

    round(
        sum(
            if(
                date_add('day',179,t."渠道新增日期")<=date_add('day',-1,current_date),
                t."折算累计流水180",
                0
            )
        )
        / nullif(
            sum(
                if(
                    date_add('day',179,t."渠道新增日期")<=date_add('day',-1,current_date),
                    t."渠道新增玩家数",
                    0
                )
            ),
            0
        ),
        2
    ) "LTV180"

FROM
(
    SELECT
        t0.*,
        CASE
            WHEN t0."用户来源ID"='汇总' THEN '汇总'
            ELSE coalesce(
                nullif(trim(src."来源包体名称"),''),
                '未知包体'
            )
        END "来源包体名称"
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

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 0,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水1",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 1,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水2",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 2,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水3",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 3,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水4",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 4,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水5",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 5,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水6",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 6,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水7",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 7,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水8",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 8,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水9",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 9,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水10",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 10,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水11",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 11,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水12",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 12,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水13",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 13,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水14",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 14,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水15",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 15,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水16",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 16,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水17",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 17,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水18",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 18,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水19",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 19,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水20",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 20,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水21",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 21,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水22",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 22,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水23",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 23,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水24",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 24,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水25",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 25,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水26",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 26,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水27",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 27,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水28",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 28,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水29",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 29,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水30",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 30,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水31",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 31,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水32",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 32,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水33",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 33,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水34",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 34,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水35",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 35,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水36",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 36,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水37",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 37,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水38",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 38,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水39",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 39,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水40",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 40,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水41",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 41,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水42",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 42,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水43",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 43,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水44",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 44,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水45",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 45,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水46",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 46,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水47",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 47,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水48",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 48,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水49",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 49,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水50",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 50,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水51",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 51,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水52",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 52,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水53",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 53,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水54",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 54,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水55",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 55,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水56",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 56,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水57",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 57,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水58",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 58,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水59",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 59,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水60",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 60,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水61",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 61,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水62",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 62,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水63",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 63,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水64",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 64,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水65",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 65,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水66",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 66,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水67",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 67,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水68",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 68,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水69",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 69,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水70",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 70,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水71",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 71,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水72",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 72,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水73",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 73,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水74",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 74,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水75",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 75,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水76",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 76,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水77",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 77,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水78",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 78,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水79",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 79,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水80",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 80,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水81",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 81,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水82",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 82,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水83",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 83,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水84",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 84,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水85",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 85,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水86",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 86,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水87",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 87,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水88",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 88,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水89",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 89,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水90",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 90,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水91",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 91,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水92",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 92,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水93",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 93,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水94",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 94,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水95",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 95,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水96",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 96,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水97",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 97,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水98",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 98,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水99",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 99,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水100",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 100,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水101",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 101,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水102",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 102,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水103",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 103,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水104",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 104,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水105",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 105,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水106",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 106,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水107",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 107,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水108",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 108,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水109",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 109,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水110",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 110,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水111",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 111,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水112",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 112,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水113",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 113,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水114",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 114,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水115",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 115,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水116",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 116,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水117",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 117,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水118",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 118,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水119",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 119,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水120",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 120,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水121",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 121,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水122",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 122,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水123",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 123,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水124",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 124,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水125",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 125,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水126",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 126,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水127",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 127,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水128",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 128,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水129",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 129,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水130",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 130,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水131",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 131,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水132",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 132,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水133",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 133,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水134",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 134,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水135",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 135,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水136",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 136,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水137",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 137,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水138",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 138,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水139",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 139,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水140",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 140,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水141",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 141,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水142",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 142,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水143",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 143,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水144",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 144,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水145",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 145,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水146",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 146,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水147",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 147,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水148",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 148,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水149",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 149,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水150",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 150,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水151",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 151,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水152",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 152,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水153",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 153,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水154",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 154,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水155",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 155,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水156",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 156,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水157",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 157,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水158",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 158,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水159",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 159,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水160",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 160,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水161",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 161,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水162",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 162,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水163",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 163,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水164",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 164,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水165",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 165,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水166",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 166,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水167",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 167,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水168",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 168,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水169",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 169,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水170",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 170,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水171",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 171,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水172",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 172,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水173",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 173,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水174",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 174,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水175",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 175,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水176",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 176,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水177",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 177,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水178",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 178,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水179",

        sum(
            if(
                date_diff('day',c."渠道新增日期",date(p.paydate)) BETWEEN 0 AND 179,
                coalesce(p.payment,0)*if(c.active_channel='3056211',0.4,1.0),
                0
            )
        ) "折算累计流水180"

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

                WHEN z.active_channel IN (
                        SELECT DISTINCT cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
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
                    cast("channel_id" AS varchar) event_channel,
                    min("$part_date") first_logindate_channel

                FROM ta.v_event_41

                WHERE
                    "$part_date">='2025-10-16'
                    AND "$part_date"<=date_format(current_date,'%Y-%m-%d')
                    AND "$part_event"='in_out_log'
                    AND "domain"='release'
                    AND "nb_open_id" IS NOT NULL
                    AND trim(cast("nb_open_id" AS varchar))<>''
                    AND "channel_id" IS NOT NULL
                    AND cast("channel_id" AS varchar) IN (
                        SELECT DISTINCT cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )

                GROUP BY
                    "nb_open_id",
                    cast("channel_id" AS varchar)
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
                            cast("channel_id" AS varchar),
                            "create_role_time"
                        ) active_channel,

                        min_by(
                            coalesce(
                                nullif(trim(cast("ad_platform" AS varchar)),''),
                                'natural'
                            ),
                            "create_role_time"
                        ) ad_platform

                    FROM ta.v_user_41

                    WHERE
                        "domain"='release'
                        AND "nb_open_id" IS NOT NULL
                        AND trim(cast("nb_open_id" AS varchar))<>''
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
                        OR s.active_channel IN (
                        SELECT DISTINCT cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )
                    )
            ) u
                ON f."nb_open_id"=u."nb_open_id"

            WHERE
                f.event_channel IN (
                        SELECT DISTINCT cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )
        ) z

        LEFT JOIN
        (
            SELECT
                cast("channel_id" AS varchar) "channel_id",
                max("channel_name") "channel_name"
            FROM ta_ext.channel_id_41
            WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
            GROUP BY cast("channel_id" AS varchar)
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
            cast("channel_id" AS varchar) event_channel,
            sum("payment")/100.0 payment

        FROM ta.v_event_41

        WHERE
            "$part_date">='2025-10-16'
            AND "$part_date"<=date_format(date_add('day',-1,current_date),'%Y-%m-%d')
            AND "$part_event"='pay_log'
            AND "domain"='release'
            AND "nb_open_id" IS NOT NULL
            AND trim(cast("nb_open_id" AS varchar))<>''
            AND "channel_id" IS NOT NULL
            AND "payment">0
            AND cast("channel_id" AS varchar) IN (
                        SELECT DISTINCT cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )

        GROUP BY
            "$part_date",
            "nb_open_id",
            cast("channel_id" AS varchar)
    ) p
        ON c."nb_open_id"=p."nb_open_id"
        AND c.event_channel=p.event_channel
        AND date(p.paydate)
            BETWEEN c."渠道新增日期"
            AND date_add('day',179,c."渠道新增日期")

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
    ) t0

    -- 用户来源ID (active_channel) 对应包体名称；与微端包名称 (event_channel) 区分。
    LEFT JOIN
    (
        SELECT
            cast("channel_id" AS varchar) "用户来源ID",
            max("channel_name") "来源包体名称"
        FROM ta_ext.channel_id_41
        WHERE "channel_id" IS NOT NULL
        GROUP BY cast("channel_id" AS varchar)
    ) src
        ON t0."用户来源ID"=src."用户来源ID"
) t

GROUP BY GROUPING SETS
(
    (
        t."渠道新增日期",
        t."用户来源ID",
        t."来源包体名称",
        t."微端包ID",
        t."微端包名称",
        t."新增类型",
        t."媒体平台"
    ),
    (
        t."用户来源ID",
        t."来源包体名称",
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