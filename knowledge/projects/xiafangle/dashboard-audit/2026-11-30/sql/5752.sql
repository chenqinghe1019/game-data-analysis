SELECT
    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN '汇总'
        ELSE cast(d."渠道新增日期" AS varchar)
    END "渠道新增日期",

    d."用户来源ID",
    d."来源包体名称",
    d."微端包ID",
    d."微端包名称",
    d."新增类型",
    d."媒体平台",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN round(max(d."日期汇总消耗"),2)
        ELSE round(max(d."消耗"),2)
    END "消耗",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN max(d."应有成本天数")
        ELSE 1
    END "应有成本天数",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN max(d."实际成本天数")
        ELSE if(max(d."消耗") IS NULL,0,1)
    END "实际成本天数",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN max(d."成本日期完整性")
        ELSE if(max(d."消耗") IS NULL,'缺失','完整')
    END "成本日期完整性",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN max(d."缺失成本日期")
        ELSE if(max(d."消耗") IS NULL,cast(d."渠道新增日期" AS varchar),'')
    END "缺失成本日期",

    sum(d."渠道新增玩家数") "渠道新增玩家数",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',0,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',0,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水1",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗1"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',0,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水1")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI1",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',1,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',1,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水2",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗2"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',1,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水2")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI2",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',2,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',2,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水3",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗3"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',2,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水3")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI3",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',3,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',3,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水4",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗4"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',3,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水4")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI4",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',4,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',4,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水5",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗5"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',4,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水5")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI5",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',5,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',5,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水6",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗6"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',5,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水6")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI6",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',6,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',6,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水7",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗7"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',6,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水7")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI7",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',7,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',7,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水8",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗8"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',7,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水8")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI8",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',8,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',8,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水9",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗9"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',8,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水9")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI9",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',9,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',9,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水10",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗10"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',9,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水10")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI10",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',10,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',10,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水11",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗11"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',10,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水11")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI11",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',11,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',11,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水12",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗12"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',11,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水12")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI12",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',12,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',12,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水13",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗13"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',12,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水13")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI13",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',13,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',13,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水14",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗14"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',13,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水14")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI14",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',14,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',14,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水15",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗15"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',14,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水15")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI15",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',15,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',15,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水16",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗16"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',15,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水16")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI16",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',16,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',16,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水17",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗17"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',16,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水17")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI17",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',17,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',17,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水18",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗18"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',17,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水18")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI18",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',18,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',18,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水19",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗19"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',18,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水19")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI19",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',19,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',19,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水20",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗20"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',19,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水20")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI20",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',20,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',20,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水21",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗21"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',20,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水21")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI21",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',21,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',21,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水22",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗22"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',21,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水22")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI22",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',22,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',22,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水23",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗23"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',22,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水23")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI23",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',23,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',23,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水24",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗24"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',23,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水24")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI24",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',24,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',24,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水25",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗25"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',24,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水25")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI25",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',25,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',25,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水26",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗26"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',25,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水26")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI26",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',26,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',26,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水27",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗27"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',26,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水27")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI27",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',27,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',27,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水28",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗28"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',27,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水28")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI28",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',28,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',28,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水29",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗29"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',28,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水29")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI29",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',29,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',29,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水30",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗30"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',29,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水30")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI30",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',30,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',30,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水31",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗31"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',30,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水31")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI31",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',31,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',31,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水32",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗32"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',31,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水32")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI32",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',32,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',32,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水33",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗33"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',32,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水33")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI33",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',33,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',33,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水34",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗34"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',33,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水34")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI34",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',34,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',34,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水35",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗35"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',34,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水35")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI35",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',35,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',35,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水36",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗36"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',35,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水36")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI36",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',36,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',36,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水37",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗37"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',36,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水37")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI37",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',37,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',37,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水38",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗38"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',37,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水38")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI38",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',38,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',38,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水39",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗39"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',38,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水39")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI39",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',39,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',39,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水40",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗40"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',39,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水40")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI40",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',40,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',40,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水41",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗41"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',40,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水41")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI41",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',41,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',41,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水42",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗42"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',41,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水42")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI42",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',42,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',42,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水43",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗43"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',42,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水43")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI43",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',43,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',43,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水44",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗44"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',43,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水44")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI44",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',44,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',44,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水45",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗45"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',44,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水45")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI45",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',45,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',45,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水46",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗46"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',45,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水46")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI46",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',46,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',46,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水47",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗47"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',46,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水47")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI47",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',47,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',47,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水48",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗48"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',47,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水48")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI48",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',48,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',48,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水49",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗49"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',48,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水49")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI49",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',49,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',49,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水50",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗50"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',49,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水50")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI50",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',50,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',50,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水51",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗51"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',50,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水51")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI51",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',51,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',51,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水52",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗52"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',51,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水52")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI52",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',52,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',52,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水53",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗53"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',52,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水53")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI53",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',53,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',53,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水54",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗54"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',53,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水54")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI54",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',54,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',54,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水55",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗55"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',54,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水55")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI55",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',55,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',55,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水56",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗56"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',55,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水56")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI56",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',56,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',56,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水57",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗57"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',56,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水57")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI57",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',57,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',57,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水58",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗58"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',57,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水58")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI58",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',58,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',58,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水59",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗59"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',58,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水59")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI59",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',59,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',59,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水60",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗60"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',59,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水60")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI60",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',60,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',60,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水61",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗61"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',60,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水61")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI61",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',61,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',61,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水62",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗62"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',61,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水62")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI62",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',62,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',62,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水63",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗63"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',62,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水63")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI63",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',63,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',63,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水64",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗64"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',63,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水64")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI64",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',64,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',64,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水65",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗65"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',64,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水65")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI65",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',65,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',65,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水66",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗66"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',65,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水66")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI66",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',66,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',66,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水67",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗67"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',66,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水67")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI67",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',67,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',67,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水68",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗68"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',67,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水68")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI68",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',68,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',68,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水69",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗69"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',68,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水69")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI69",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',69,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',69,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水70",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗70"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',69,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水70")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI70",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',70,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',70,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水71",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗71"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',70,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水71")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI71",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',71,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',71,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水72",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗72"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',71,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水72")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI72",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',72,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',72,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水73",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗73"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',72,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水73")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI73",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',73,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',73,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水74",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗74"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',73,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水74")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI74",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',74,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',74,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水75",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗75"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',74,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水75")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI75",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',75,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',75,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水76",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗76"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',75,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水76")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI76",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',76,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',76,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水77",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗77"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',76,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水77")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI77",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',77,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',77,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水78",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗78"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',77,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水78")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI78",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',78,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',78,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水79",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗79"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',78,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水79")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI79",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',79,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',79,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水80",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗80"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',79,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水80")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI80",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',80,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',80,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水81",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗81"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',80,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水81")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI81",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',81,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',81,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水82",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗82"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',81,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水82")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI82",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',82,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',82,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水83",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗83"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',82,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水83")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI83",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',83,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',83,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水84",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗84"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',83,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水84")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI84",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',84,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',84,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水85",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗85"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',84,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水85")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI85",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',85,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',85,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水86",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗86"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',85,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水86")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI86",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',86,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',86,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水87",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗87"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',86,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水87")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI87",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',87,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',87,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水88",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗88"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',87,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水88")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI88",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',88,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',88,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水89",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗89"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',88,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水89")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI89",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',89,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',89,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水90",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗90"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',89,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水90")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI90",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',90,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',90,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水91",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗91"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',90,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水91")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI91",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',91,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',91,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水92",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗92"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',91,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水92")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI92",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',92,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',92,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水93",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗93"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',92,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水93")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI93",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',93,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',93,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水94",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗94"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',93,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水94")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI94",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',94,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',94,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水95",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗95"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',94,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水95")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI95",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',95,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',95,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水96",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗96"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',95,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水96")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI96",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',96,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',96,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水97",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗97"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',96,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水97")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI97",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',97,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',97,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水98",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗98"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',97,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水98")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI98",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',98,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',98,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水99",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗99"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',98,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水99")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI99",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',99,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',99,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水100",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗100"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',99,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水100")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI100",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',100,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',100,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水101",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗101"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',100,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水101")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI101",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',101,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',101,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水102",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗102"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',101,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水102")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI102",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',102,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',102,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水103",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗103"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',102,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水103")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI103",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',103,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',103,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水104",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗104"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',103,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水104")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI104",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',104,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',104,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水105",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗105"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',104,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水105")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI105",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',105,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',105,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水106",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗106"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',105,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水106")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI106",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',106,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',106,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水107",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗107"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',106,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水107")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI107",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',107,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',107,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水108",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗108"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',107,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水108")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI108",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',108,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',108,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水109",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗109"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',108,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水109")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI109",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',109,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',109,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水110",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗110"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',109,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水110")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI110",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',110,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',110,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水111",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗111"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',110,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水111")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI111",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',111,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',111,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水112",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗112"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',111,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水112")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI112",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',112,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',112,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水113",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗113"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',112,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水113")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI113",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',113,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',113,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水114",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗114"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',113,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水114")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI114",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',114,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',114,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水115",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗115"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',114,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水115")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI115",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',115,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',115,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水116",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗116"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',115,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水116")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI116",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',116,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',116,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水117",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗117"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',116,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水117")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI117",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',117,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',117,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水118",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗118"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',117,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水118")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI118",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',118,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',118,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水119",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗119"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',118,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水119")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI119",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',119,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',119,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水120",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗120"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',119,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水120")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI120",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',120,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',120,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水121",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗121"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',120,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水121")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI121",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',121,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',121,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水122",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗122"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',121,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水122")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI122",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',122,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',122,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水123",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗123"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',122,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水123")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI123",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',123,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',123,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水124",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗124"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',123,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水124")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI124",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',124,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',124,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水125",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗125"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',124,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水125")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI125",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',125,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',125,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水126",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗126"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',125,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水126")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI126",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',126,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',126,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水127",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗127"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',126,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水127")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI127",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',127,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',127,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水128",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗128"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',127,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水128")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI128",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',128,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',128,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水129",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗129"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',128,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水129")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI129",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',129,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',129,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水130",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗130"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',129,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水130")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI130",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',130,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',130,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水131",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗131"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',130,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水131")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI131",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',131,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',131,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水132",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗132"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',131,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水132")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI132",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',132,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',132,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水133",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗133"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',132,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水133")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI133",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',133,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',133,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水134",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗134"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',133,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水134")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI134",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',134,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',134,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水135",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗135"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',134,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水135")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI135",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',135,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',135,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水136",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗136"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',135,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水136")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI136",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',136,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',136,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水137",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗137"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',136,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水137")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI137",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',137,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',137,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水138",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗138"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',137,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水138")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI138",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',138,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',138,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水139",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗139"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',138,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水139")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI139",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',139,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',139,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水140",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗140"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',139,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水140")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI140",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',140,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',140,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水141",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗141"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',140,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水141")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI141",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',141,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',141,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水142",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗142"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',141,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水142")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI142",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',142,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',142,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水143",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗143"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',142,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水143")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI143",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',143,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',143,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水144",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗144"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',143,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水144")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI144",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',144,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',144,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水145",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗145"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',144,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水145")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI145",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',145,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',145,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水146",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗146"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',145,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水146")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI146",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',146,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',146,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水147",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗147"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',146,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水147")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI147",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',147,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',147,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水148",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗148"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',147,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水148")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI148",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',148,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',148,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水149",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗149"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',148,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水149")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI149",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',149,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',149,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水150",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗150"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',149,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水150")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI150",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',150,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',150,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水151",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗151"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',150,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水151")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI151",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',151,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',151,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水152",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗152"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',151,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水152")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI152",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',152,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',152,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水153",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗153"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',152,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水153")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI153",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',153,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',153,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水154",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗154"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',153,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水154")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI154",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',154,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',154,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水155",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗155"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',154,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水155")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI155",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',155,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',155,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水156",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗156"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',155,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水156")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI156",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',156,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',156,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水157",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗157"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',156,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水157")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI157",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',157,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',157,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水158",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗158"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',157,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水158")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI158",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',158,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',158,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水159",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗159"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',158,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水159")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI159",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',159,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',159,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水160",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗160"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',159,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水160")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI160",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',160,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',160,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水161",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗161"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',160,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水161")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI161",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',161,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',161,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水162",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗162"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',161,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水162")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI162",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',162,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',162,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水163",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗163"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',162,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水163")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI163",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',163,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',163,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水164",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗164"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',163,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水164")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI164",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',164,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',164,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水165",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗165"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',164,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水165")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI165",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',165,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',165,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水166",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗166"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',165,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水166")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI166",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',166,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',166,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水167",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗167"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',166,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水167")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI167",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',167,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',167,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水168",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗168"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',167,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水168")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI168",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',168,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',168,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水169",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗169"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',168,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水169")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI169",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',169,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',169,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水170",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗170"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',169,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水170")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI170",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',170,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',170,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水171",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗171"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',170,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水171")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI171",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',171,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',171,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水172",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗172"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',171,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水172")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI172",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',172,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',172,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水173",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗173"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',172,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水173")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI173",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',173,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',173,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水174",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗174"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',173,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水174")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI174",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',174,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',174,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水175",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗175"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',174,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水175")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI175",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',175,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',175,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水176",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗176"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',175,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水176")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI176",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',176,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',176,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水177",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗177"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',176,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水177")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI177",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',177,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',177,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水178",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗178"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',177,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水178")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI178",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',178,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',178,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水179",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗179"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',178,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水179")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI179",

    CASE
        WHEN grouping(d."渠道新增日期")=1 THEN
            if(
                sum(
                    if(
                        date_add('day',179,d."渠道新增日期")<=date_add('day',-1,current_date),
                        d."渠道新增玩家数",
                        0
                    )
                )>0,
                round(
                    sum(
                        if(
                            date_add('day',179,d."渠道新增日期")<=date_add('day',-1,current_date),
                            d."折算累计流水180",
                            0
                        )
                    )
                    / nullif(max(d."成熟消耗180"),0),
                    4
                ),
                NULL
            )
        ELSE
            if(
                date_add('day',179,d."渠道新增日期")<=date_add('day',-1,current_date),
                round(
                    sum(d."折算累计流水180")
                    / nullif(max(d."消耗"),0),
                    4
                ),
                NULL
            )
    END "ROI180"

FROM
(
    SELECT
        d0.*,
        CASE
            WHEN d0."用户来源ID"='汇总' THEN '汇总'
            ELSE coalesce(
                nullif(trim(src."来源包体名称"),''),
                '未知包体'
            )
        END "来源包体名称",
        s."应有成本天数",
        s."实际成本天数",
        s."成本日期完整性",
        s."缺失成本日期",
        s."日期汇总消耗",
        s."成熟消耗1",
        s."成熟消耗2",
        s."成熟消耗3",
        s."成熟消耗4",
        s."成熟消耗5",
        s."成熟消耗6",
        s."成熟消耗7",
        s."成熟消耗8",
        s."成熟消耗9",
        s."成熟消耗10",
        s."成熟消耗11",
        s."成熟消耗12",
        s."成熟消耗13",
        s."成熟消耗14",
        s."成熟消耗15",
        s."成熟消耗16",
        s."成熟消耗17",
        s."成熟消耗18",
        s."成熟消耗19",
        s."成熟消耗20",
        s."成熟消耗21",
        s."成熟消耗22",
        s."成熟消耗23",
        s."成熟消耗24",
        s."成熟消耗25",
        s."成熟消耗26",
        s."成熟消耗27",
        s."成熟消耗28",
        s."成熟消耗29",
        s."成熟消耗30",
        s."成熟消耗31",
        s."成熟消耗32",
        s."成熟消耗33",
        s."成熟消耗34",
        s."成熟消耗35",
        s."成熟消耗36",
        s."成熟消耗37",
        s."成熟消耗38",
        s."成熟消耗39",
        s."成熟消耗40",
        s."成熟消耗41",
        s."成熟消耗42",
        s."成熟消耗43",
        s."成熟消耗44",
        s."成熟消耗45",
        s."成熟消耗46",
        s."成熟消耗47",
        s."成熟消耗48",
        s."成熟消耗49",
        s."成熟消耗50",
        s."成熟消耗51",
        s."成熟消耗52",
        s."成熟消耗53",
        s."成熟消耗54",
        s."成熟消耗55",
        s."成熟消耗56",
        s."成熟消耗57",
        s."成熟消耗58",
        s."成熟消耗59",
        s."成熟消耗60",
        s."成熟消耗61",
        s."成熟消耗62",
        s."成熟消耗63",
        s."成熟消耗64",
        s."成熟消耗65",
        s."成熟消耗66",
        s."成熟消耗67",
        s."成熟消耗68",
        s."成熟消耗69",
        s."成熟消耗70",
        s."成熟消耗71",
        s."成熟消耗72",
        s."成熟消耗73",
        s."成熟消耗74",
        s."成熟消耗75",
        s."成熟消耗76",
        s."成熟消耗77",
        s."成熟消耗78",
        s."成熟消耗79",
        s."成熟消耗80",
        s."成熟消耗81",
        s."成熟消耗82",
        s."成熟消耗83",
        s."成熟消耗84",
        s."成熟消耗85",
        s."成熟消耗86",
        s."成熟消耗87",
        s."成熟消耗88",
        s."成熟消耗89",
        s."成熟消耗90",
        s."成熟消耗91",
        s."成熟消耗92",
        s."成熟消耗93",
        s."成熟消耗94",
        s."成熟消耗95",
        s."成熟消耗96",
        s."成熟消耗97",
        s."成熟消耗98",
        s."成熟消耗99",
        s."成熟消耗100",
        s."成熟消耗101",
        s."成熟消耗102",
        s."成熟消耗103",
        s."成熟消耗104",
        s."成熟消耗105",
        s."成熟消耗106",
        s."成熟消耗107",
        s."成熟消耗108",
        s."成熟消耗109",
        s."成熟消耗110",
        s."成熟消耗111",
        s."成熟消耗112",
        s."成熟消耗113",
        s."成熟消耗114",
        s."成熟消耗115",
        s."成熟消耗116",
        s."成熟消耗117",
        s."成熟消耗118",
        s."成熟消耗119",
        s."成熟消耗120",
        s."成熟消耗121",
        s."成熟消耗122",
        s."成熟消耗123",
        s."成熟消耗124",
        s."成熟消耗125",
        s."成熟消耗126",
        s."成熟消耗127",
        s."成熟消耗128",
        s."成熟消耗129",
        s."成熟消耗130",
        s."成熟消耗131",
        s."成熟消耗132",
        s."成熟消耗133",
        s."成熟消耗134",
        s."成熟消耗135",
        s."成熟消耗136",
        s."成熟消耗137",
        s."成熟消耗138",
        s."成熟消耗139",
        s."成熟消耗140",
        s."成熟消耗141",
        s."成熟消耗142",
        s."成熟消耗143",
        s."成熟消耗144",
        s."成熟消耗145",
        s."成熟消耗146",
        s."成熟消耗147",
        s."成熟消耗148",
        s."成熟消耗149",
        s."成熟消耗150",
        s."成熟消耗151",
        s."成熟消耗152",
        s."成熟消耗153",
        s."成熟消耗154",
        s."成熟消耗155",
        s."成熟消耗156",
        s."成熟消耗157",
        s."成熟消耗158",
        s."成熟消耗159",
        s."成熟消耗160",
        s."成熟消耗161",
        s."成熟消耗162",
        s."成熟消耗163",
        s."成熟消耗164",
        s."成熟消耗165",
        s."成熟消耗166",
        s."成熟消耗167",
        s."成熟消耗168",
        s."成熟消耗169",
        s."成熟消耗170",
        s."成熟消耗171",
        s."成熟消耗172",
        s."成熟消耗173",
        s."成熟消耗174",
        s."成熟消耗175",
        s."成熟消耗176",
        s."成熟消耗177",
        s."成熟消耗178",
        s."成熟消耗179",
        s."成熟消耗180"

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

    r."消耗" "消耗",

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
        ch."gravity_app_id",

        CASE
            WHEN z.active_channel IN ('3056211','3056214')
            THEN '转端用户'

            WHEN z.active_channel IN (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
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

            cast(
                date(f.first_logindate_channel)
                AS varchar
            ) "$part_date",

            u.active_channel,
            u.ad_platform

        FROM
        (
            SELECT
                "nb_open_id",

                cast(
                    "channel_id" AS varchar
                ) event_channel,

                min(
                    "$part_date"
                ) first_logindate_channel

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
                ) IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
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
                    OR s.active_channel IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )
                )
        ) u

            ON f."nb_open_id"=u."nb_open_id"

        WHERE
            f.event_channel IN (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
            FROM ta_ext.channel_id_41
            WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
        )
    ) z

    LEFT JOIN
    (
        SELECT
            cast("channel_id" AS varchar) "channel_id",
            max("channel_name") "channel_name",
            max(
                cast(
                    cast(
                        try_cast(
                            trim(cast("gravity_app_id" AS varchar)) AS double
                        ) AS bigint
                    ) AS varchar
                )
            ) "gravity_app_id"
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

        cast(
            "channel_id" AS varchar
        ) event_channel,

        sum(
            "payment"
        )/100.0 payment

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

        AND trim(
            cast(
                "nb_open_id" AS varchar
            )
        )<>''

        AND "channel_id" IS NOT NULL

        AND "payment">0

        AND cast(
            "channel_id" AS varchar
        ) IN (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
            FROM ta_ext.channel_id_41
            WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
        )

    GROUP BY
        "$part_date",
        "nb_open_id",
        cast(
            "channel_id" AS varchar
        )
) p

    ON c."nb_open_id"=p."nb_open_id"

    AND c.event_channel=p.event_channel

    AND date(p.paydate)
        BETWEEN c."渠道新增日期"
        AND date_add(
            'day',
            179,
            c."渠道新增日期"
        )

LEFT JOIN
(
    SELECT
        x."日期",
        x."ge_app_id",
        sum(x."消耗") "消耗"

    FROM
    (
        SELECT
            q."日期",
            q."ge_app_id",
            q."媒体平台",
            q."消耗"

        FROM
        (
            SELECT
                try_cast(
                    trim(cast("ge_date" AS varchar)) AS date
                ) "日期",

                cast(
                    cast(
                        try_cast(
                            trim(cast("ge_app_id" AS varchar)) AS double
                        ) AS bigint
                    ) AS varchar
                ) "ge_app_id",

                coalesce(
                    nullif(
                        trim(cast("ge_ad_platform" AS varchar)),
                        ''
                    ),
                    'natural'
                ) "媒体平台",

                "ge_ad_cost" "消耗",

                row_number() OVER
                (
                    PARTITION BY
                        "ge_date",
                        cast(
                            cast(
                                try_cast(
                                    trim(cast("ge_app_id" AS varchar)) AS double
                                ) AS bigint
                            ) AS varchar
                        ),
                        coalesce(
                            nullif(
                                trim(cast("ge_ad_platform" AS varchar)),
                                ''
                            ),
                            'natural'
                        )
                    ORDER BY "#event_time" DESC
                ) "排序"

            FROM ta.v_event_41

            WHERE
                "$part_event"='roi_ad_platform'
                AND "$part_date">='2025-03-13'
                AND date("$part_date")<=current_date
        ) q

        WHERE q."排序"=1
    ) x

    GROUP BY
        x."日期",
        x."ge_app_id"
) r

    ON c."渠道新增日期"=r."日期"
    AND c."gravity_app_id"=r."ge_app_id"

GROUP BY GROUPING SETS
(
    (
        c."渠道新增日期",
        c.active_channel,
        c.event_channel,
        c.channel_name,
        c."新增类型",
        c.ad_platform,
        r."消耗"
    ),

    (
        c."渠道新增日期",
        c.active_channel,
        c.event_channel,
        c.channel_name,
        c."新增类型",
        r."消耗"
    ),

    (
        c."渠道新增日期",
        c.event_channel,
        c.channel_name,
        c.ad_platform,
        r."消耗"
    ),

    (
        c."渠道新增日期",
        c.event_channel,
        c.channel_name,
        r."消耗"
    )
)
    ) d0

    LEFT JOIN
    (
        SELECT
            pkg."微端包ID",

            count(*) "应有成本天数",

            count_if(
                cost."消耗" IS NOT NULL
            ) "实际成本天数",

            if(
                count_if(cost."消耗" IS NOT NULL)=count(*),
                '完整',
                '缺失'
            ) "成本日期完整性",

            coalesce(
                array_join(
                    array_agg(cast(cal."日期" AS varchar))
                        FILTER (WHERE cost."消耗" IS NULL),
                    ','
                ),
                ''
            ) "缺失成本日期",

            sum(
                coalesce(cost."消耗",0)
            ) "日期汇总消耗",

        sum(
            if(
                date_add('day',0,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗1",

        sum(
            if(
                date_add('day',1,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗2",

        sum(
            if(
                date_add('day',2,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗3",

        sum(
            if(
                date_add('day',3,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗4",

        sum(
            if(
                date_add('day',4,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗5",

        sum(
            if(
                date_add('day',5,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗6",

        sum(
            if(
                date_add('day',6,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗7",

        sum(
            if(
                date_add('day',7,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗8",

        sum(
            if(
                date_add('day',8,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗9",

        sum(
            if(
                date_add('day',9,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗10",

        sum(
            if(
                date_add('day',10,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗11",

        sum(
            if(
                date_add('day',11,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗12",

        sum(
            if(
                date_add('day',12,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗13",

        sum(
            if(
                date_add('day',13,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗14",

        sum(
            if(
                date_add('day',14,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗15",

        sum(
            if(
                date_add('day',15,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗16",

        sum(
            if(
                date_add('day',16,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗17",

        sum(
            if(
                date_add('day',17,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗18",

        sum(
            if(
                date_add('day',18,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗19",

        sum(
            if(
                date_add('day',19,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗20",

        sum(
            if(
                date_add('day',20,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗21",

        sum(
            if(
                date_add('day',21,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗22",

        sum(
            if(
                date_add('day',22,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗23",

        sum(
            if(
                date_add('day',23,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗24",

        sum(
            if(
                date_add('day',24,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗25",

        sum(
            if(
                date_add('day',25,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗26",

        sum(
            if(
                date_add('day',26,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗27",

        sum(
            if(
                date_add('day',27,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗28",

        sum(
            if(
                date_add('day',28,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗29",

        sum(
            if(
                date_add('day',29,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗30",

        sum(
            if(
                date_add('day',30,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗31",

        sum(
            if(
                date_add('day',31,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗32",

        sum(
            if(
                date_add('day',32,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗33",

        sum(
            if(
                date_add('day',33,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗34",

        sum(
            if(
                date_add('day',34,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗35",

        sum(
            if(
                date_add('day',35,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗36",

        sum(
            if(
                date_add('day',36,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗37",

        sum(
            if(
                date_add('day',37,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗38",

        sum(
            if(
                date_add('day',38,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗39",

        sum(
            if(
                date_add('day',39,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗40",

        sum(
            if(
                date_add('day',40,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗41",

        sum(
            if(
                date_add('day',41,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗42",

        sum(
            if(
                date_add('day',42,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗43",

        sum(
            if(
                date_add('day',43,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗44",

        sum(
            if(
                date_add('day',44,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗45",

        sum(
            if(
                date_add('day',45,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗46",

        sum(
            if(
                date_add('day',46,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗47",

        sum(
            if(
                date_add('day',47,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗48",

        sum(
            if(
                date_add('day',48,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗49",

        sum(
            if(
                date_add('day',49,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗50",

        sum(
            if(
                date_add('day',50,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗51",

        sum(
            if(
                date_add('day',51,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗52",

        sum(
            if(
                date_add('day',52,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗53",

        sum(
            if(
                date_add('day',53,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗54",

        sum(
            if(
                date_add('day',54,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗55",

        sum(
            if(
                date_add('day',55,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗56",

        sum(
            if(
                date_add('day',56,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗57",

        sum(
            if(
                date_add('day',57,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗58",

        sum(
            if(
                date_add('day',58,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗59",

        sum(
            if(
                date_add('day',59,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗60",

        sum(
            if(
                date_add('day',60,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗61",

        sum(
            if(
                date_add('day',61,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗62",

        sum(
            if(
                date_add('day',62,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗63",

        sum(
            if(
                date_add('day',63,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗64",

        sum(
            if(
                date_add('day',64,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗65",

        sum(
            if(
                date_add('day',65,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗66",

        sum(
            if(
                date_add('day',66,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗67",

        sum(
            if(
                date_add('day',67,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗68",

        sum(
            if(
                date_add('day',68,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗69",

        sum(
            if(
                date_add('day',69,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗70",

        sum(
            if(
                date_add('day',70,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗71",

        sum(
            if(
                date_add('day',71,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗72",

        sum(
            if(
                date_add('day',72,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗73",

        sum(
            if(
                date_add('day',73,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗74",

        sum(
            if(
                date_add('day',74,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗75",

        sum(
            if(
                date_add('day',75,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗76",

        sum(
            if(
                date_add('day',76,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗77",

        sum(
            if(
                date_add('day',77,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗78",

        sum(
            if(
                date_add('day',78,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗79",

        sum(
            if(
                date_add('day',79,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗80",

        sum(
            if(
                date_add('day',80,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗81",

        sum(
            if(
                date_add('day',81,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗82",

        sum(
            if(
                date_add('day',82,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗83",

        sum(
            if(
                date_add('day',83,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗84",

        sum(
            if(
                date_add('day',84,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗85",

        sum(
            if(
                date_add('day',85,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗86",

        sum(
            if(
                date_add('day',86,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗87",

        sum(
            if(
                date_add('day',87,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗88",

        sum(
            if(
                date_add('day',88,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗89",

        sum(
            if(
                date_add('day',89,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗90",

        sum(
            if(
                date_add('day',90,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗91",

        sum(
            if(
                date_add('day',91,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗92",

        sum(
            if(
                date_add('day',92,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗93",

        sum(
            if(
                date_add('day',93,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗94",

        sum(
            if(
                date_add('day',94,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗95",

        sum(
            if(
                date_add('day',95,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗96",

        sum(
            if(
                date_add('day',96,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗97",

        sum(
            if(
                date_add('day',97,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗98",

        sum(
            if(
                date_add('day',98,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗99",

        sum(
            if(
                date_add('day',99,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗100",

        sum(
            if(
                date_add('day',100,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗101",

        sum(
            if(
                date_add('day',101,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗102",

        sum(
            if(
                date_add('day',102,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗103",

        sum(
            if(
                date_add('day',103,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗104",

        sum(
            if(
                date_add('day',104,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗105",

        sum(
            if(
                date_add('day',105,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗106",

        sum(
            if(
                date_add('day',106,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗107",

        sum(
            if(
                date_add('day',107,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗108",

        sum(
            if(
                date_add('day',108,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗109",

        sum(
            if(
                date_add('day',109,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗110",

        sum(
            if(
                date_add('day',110,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗111",

        sum(
            if(
                date_add('day',111,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗112",

        sum(
            if(
                date_add('day',112,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗113",

        sum(
            if(
                date_add('day',113,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗114",

        sum(
            if(
                date_add('day',114,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗115",

        sum(
            if(
                date_add('day',115,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗116",

        sum(
            if(
                date_add('day',116,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗117",

        sum(
            if(
                date_add('day',117,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗118",

        sum(
            if(
                date_add('day',118,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗119",

        sum(
            if(
                date_add('day',119,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗120",

        sum(
            if(
                date_add('day',120,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗121",

        sum(
            if(
                date_add('day',121,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗122",

        sum(
            if(
                date_add('day',122,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗123",

        sum(
            if(
                date_add('day',123,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗124",

        sum(
            if(
                date_add('day',124,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗125",

        sum(
            if(
                date_add('day',125,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗126",

        sum(
            if(
                date_add('day',126,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗127",

        sum(
            if(
                date_add('day',127,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗128",

        sum(
            if(
                date_add('day',128,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗129",

        sum(
            if(
                date_add('day',129,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗130",

        sum(
            if(
                date_add('day',130,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗131",

        sum(
            if(
                date_add('day',131,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗132",

        sum(
            if(
                date_add('day',132,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗133",

        sum(
            if(
                date_add('day',133,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗134",

        sum(
            if(
                date_add('day',134,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗135",

        sum(
            if(
                date_add('day',135,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗136",

        sum(
            if(
                date_add('day',136,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗137",

        sum(
            if(
                date_add('day',137,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗138",

        sum(
            if(
                date_add('day',138,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗139",

        sum(
            if(
                date_add('day',139,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗140",

        sum(
            if(
                date_add('day',140,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗141",

        sum(
            if(
                date_add('day',141,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗142",

        sum(
            if(
                date_add('day',142,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗143",

        sum(
            if(
                date_add('day',143,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗144",

        sum(
            if(
                date_add('day',144,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗145",

        sum(
            if(
                date_add('day',145,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗146",

        sum(
            if(
                date_add('day',146,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗147",

        sum(
            if(
                date_add('day',147,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗148",

        sum(
            if(
                date_add('day',148,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗149",

        sum(
            if(
                date_add('day',149,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗150",

        sum(
            if(
                date_add('day',150,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗151",

        sum(
            if(
                date_add('day',151,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗152",

        sum(
            if(
                date_add('day',152,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗153",

        sum(
            if(
                date_add('day',153,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗154",

        sum(
            if(
                date_add('day',154,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗155",

        sum(
            if(
                date_add('day',155,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗156",

        sum(
            if(
                date_add('day',156,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗157",

        sum(
            if(
                date_add('day',157,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗158",

        sum(
            if(
                date_add('day',158,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗159",

        sum(
            if(
                date_add('day',159,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗160",

        sum(
            if(
                date_add('day',160,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗161",

        sum(
            if(
                date_add('day',161,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗162",

        sum(
            if(
                date_add('day',162,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗163",

        sum(
            if(
                date_add('day',163,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗164",

        sum(
            if(
                date_add('day',164,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗165",

        sum(
            if(
                date_add('day',165,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗166",

        sum(
            if(
                date_add('day',166,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗167",

        sum(
            if(
                date_add('day',167,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗168",

        sum(
            if(
                date_add('day',168,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗169",

        sum(
            if(
                date_add('day',169,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗170",

        sum(
            if(
                date_add('day',170,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗171",

        sum(
            if(
                date_add('day',171,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗172",

        sum(
            if(
                date_add('day',172,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗173",

        sum(
            if(
                date_add('day',173,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗174",

        sum(
            if(
                date_add('day',174,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗175",

        sum(
            if(
                date_add('day',175,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗176",

        sum(
            if(
                date_add('day',176,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗177",

        sum(
            if(
                date_add('day',177,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗178",

        sum(
            if(
                date_add('day',178,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗179",

        sum(
            if(
                date_add('day',179,cal."日期")<=date_add('day',-1,current_date),
                coalesce(cost."消耗",0),
                0
            )
        ) "成熟消耗180"

        FROM
        (
            SELECT
                z2."日期",
                z2."$part_date"

            FROM
            (
                SELECT
                    z."日期",
                    cast(z."日期" AS varchar) "$part_date"

                FROM
                (
                    SELECT
                        d "日期"

                    FROM UNNEST(
                        sequence(
                            date '2025-10-16',
                            current_date,
                            interval '1' day
                        )
                    ) AS u(d)
                ) z
            ) z2

            WHERE
                ${PartDate:date}
        ) cal

        CROSS JOIN
        (
            SELECT
                cast("channel_id" AS varchar) "微端包ID",

                max(
                    cast(
                        cast(
                            try_cast(
                                trim(cast("gravity_app_id" AS varchar)) AS double
                            ) AS bigint
                        ) AS varchar
                    )
                ) "gravity_app_id"

            FROM ta_ext.channel_id_41

            WHERE
                "channel_type" IN ('官方Android渠道','官方Apple渠道')

            GROUP BY
                cast("channel_id" AS varchar)
        ) pkg

        LEFT JOIN
        (
            SELECT
                x0."日期",
                x0."ge_app_id",
                sum(x0."消耗") "消耗"

            FROM
            (
                SELECT
                    q0."日期",
                    q0."ge_app_id",
                    q0."媒体平台",
                    q0."消耗"

                FROM
                (
                    SELECT
                        try_cast(
                            trim(cast("ge_date" AS varchar)) AS date
                        ) "日期",

                        cast(
                            cast(
                                try_cast(
                                    trim(cast("ge_app_id" AS varchar)) AS double
                                ) AS bigint
                            ) AS varchar
                        ) "ge_app_id",

                        coalesce(
                            nullif(
                                trim(cast("ge_ad_platform" AS varchar)),
                                ''
                            ),
                            'natural'
                        ) "媒体平台",

                        "ge_ad_cost" "消耗",

                        row_number() OVER
                        (
                            PARTITION BY
                                "ge_date",
                                cast(
                                    cast(
                                        try_cast(
                                            trim(cast("ge_app_id" AS varchar)) AS double
                                        ) AS bigint
                                    ) AS varchar
                                ),
                                coalesce(
                                    nullif(
                                        trim(cast("ge_ad_platform" AS varchar)),
                                        ''
                                    ),
                                    'natural'
                                )
                            ORDER BY "#event_time" DESC
                        ) "排序"

                    FROM ta.v_event_41

                    WHERE
                        "$part_event"='roi_ad_platform'
                        AND "$part_date">='2025-03-13'
                        AND date("$part_date")<=current_date
                ) q0

                WHERE q0."排序"=1
            ) x0

            GROUP BY
                x0."日期",
                x0."ge_app_id"
        ) cost
            ON cal."日期"=cost."日期"
            AND pkg."gravity_app_id"=cost."ge_app_id"

        GROUP BY
            pkg."微端包ID"
    ) s

        ON d0."微端包ID"=s."微端包ID"

    -- 用户来源ID 对应的包体名称，与微端包名称（event_channel）区分
    LEFT JOIN
    (
        SELECT
            cast("channel_id" AS varchar) "用户来源ID",
            max("channel_name") "来源包体名称"
        FROM ta_ext.channel_id_41
        WHERE "channel_id" IS NOT NULL
        GROUP BY cast("channel_id" AS varchar)
    ) src
        ON d0."用户来源ID"=src."用户来源ID"
) d

GROUP BY GROUPING SETS
(
    (
        d."渠道新增日期",
        d."用户来源ID",
        d."来源包体名称",
        d."微端包ID",
        d."微端包名称",
        d."新增类型",
        d."媒体平台"
    ),
    (
        d."用户来源ID",
        d."来源包体名称",
        d."微端包ID",
        d."微端包名称",
        d."新增类型",
        d."媒体平台"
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