# 下方了（项目41）看板统计逻辑解读 — 2026-11-30

> 同次在线补充：[筛选逐页证据](FILTERS.md)与[已展开的指标/属性/标签](DEPENDENCIES.md)。下文离线阶段的“依赖待查”以该补充标明的实际覆盖为准，未展开部分仍待核。原生证据已归档为[source/native-export.json](source/native-export.json)，原始采集文件名仅用作来源标识。


## 范围与证据等级

这是本次原生导出配置的离线审计，不是业务口径裁定或线上数值验算。覆盖导出的205个不同 reportId：SQL IDE 150、事件分析39、留存分析16；18个项目空间，以及3个个人容器。相同 reportId 被多空间引用时只算一份报告，空间条件仍分别保留。没有重新执行205条分析，没有核实刷新后的统计结果。

原始证据：本轮 `41-native-export.json` 的 `reports[reportId=…].openQuery`、`sharedSpaces[spaceName=…]`、`dashboardFolders`，以及 `41-sidebar.json`。下文 SQL 行号按原始 `openQuery.events.sql.splitlines()` 从1计；原生模型按配置路径追溯。完整SQL、完整customFilters/嵌套条件以逐报告源文件为准，文末自动索引只帮助定位，不能替代全文。

对照来源：`knowledge/projects/xiafangle/FACTS.md`、`xiafangle_tracking.yaml`、`knowledge/projects/xiafangle/SLG_REVIEW.md`，以及 `sql/xiafangle_*v41.sql` 最新工作树。尤其商品LTV已有 `xiafangle_payment_item_ltv_contribution_d1_d30_v41.sql` 和 `...with_immature_v41.sql`；外挂已有 `xiafangle_anti_cheat_report_v41.sql`。线上版本与本地SQL不应凭名称认作完全相同：如5240线上为逐局异常明细，本地上述SQL为角色/异常类型聚合结构。

## 可以复用的项目事实与必须保留的差别

- 项目41的主体表是 `ta.v_event_41` / `ta.v_user_41`，正式环境 `domain='release'`；`create_role_time` 是 timestamp。
- 玩家跨角色汇总用 `nb_open_id`，角色常用 `#account_id`；数数原生的 `#user_id` 是另一个可配置统计主体。三者不能无条件互换。角色路径6043与角色留存4983–4985是明确角色分析；3911/3912/3914是跨角色openid分析。
- `pay_log.payment` 单位分，现金金额 `/100` 为元。`total_payment` 埋点定义含代金券；`total_payment_rmb` 才标纯RMB。商品消费中 payment=0 时取 token_payment 的口径存在于多个活动/SLG报告，不能混成现金充值。
- 日龄存在两个系列：SQL常 `date_diff(...)+1` 对应新增D1；原生虚拟属性 `#vp@active_days_create=0` 是其配置条件。虚拟属性源码未随报告导出，不能仅凭名称断定其实现和时区。
- 当前Canonical活跃依据是 `in_out_log`；线上大盘3911等实际上使用 `ta_mg_show/active_log/in_out_log` 三事件并集。这里记录差异，未把旧报实际条件提升为新规则。

## 空间如何组织以及有效筛选

下表是原生空间快照。空筛选表示本次导出未看到空间 `filter.taFilters` 条件，不代表报表或看板内部没有筛选；页面默认条件、参数、原生事件/指标筛选必须继续叠加。空间条件如何传递SQL参数须结合看板映射，不能假定所有SQL自动被空间属性限制。

| 项目空间 | 业务范围与关键报告 | 空间筛选快照 |
|---|---|---|
| 支付宝-考试 | 考试数据5203（原生基础运营） | 渠道名称=支付宝小游戏 |
| 新增分析 | 角色留存LTV4983/4984/4985/5010/5040/6258；首日及7日购买4824/4825/5107/5165/5290/5695/5696/6043；增长5046/5047/5062/5097 | 未见空间条件 |
| VIP-用户运营 | 流失预警5665、规模5667/5670、名单5669、充值查询6120 | 未见空间条件 |
| 活动统计 | SLG6248/6251/6255/6256/6299/6303/6307；活动模板5387/5391/5392/5414/5427/5830；卡池5430/5600/5601；万圣节6118/6119/6144/6145；海滩5853–5859；金矿5431/5432；双战令6079/6080/6082 | 未见空间条件；S3进入增长与押镖在导出中无报告 |
| 数据监控-ROI数据 | 引力ROI5326–5331：媒体→投手→广告主及再归因拆分 | 未见空间条件 |
| 数据监控与预估 | 5263/5264/5265/5267/5271/5272/5274/5275，消耗/流水/ROI/留存 | 未见空间条件 |
| 外挂治理 | 5240一般异常，5804战力异常，6181伤害异常 | 未见空间条件 |
| 平台政策指标监控 | 5013/5014 iOS支付占比 | 未见空间条件；报告自身限定微信渠道 |
| 客服空间 | 4136全服信息、4779战力、5261大超R流失风险 | 未见空间条件；权限不是SQL业务筛选 |
| 游戏行为 | 资源5484–5486；关卡5238/5244；前7日体验4130/4131/4132/4134/4180/4599/4600/4870/4977/5094/5792；阵容5059/5860/5861/5865/6063/6253；流失3934；付费3926/5068/5069；广告3923；实时在线3922 | 未见空间条件 |
| 全渠道-下方了 | 每日3911/5712–5723；周月5730–5742；服务器5743；激活3917/3918/4649；生态4151/5208/5489/5544；合服5605/5633/5637/5638/5753/5862；留存3914/3915/3916/3927/3928/4155/4156/4183；LTV3912/3913/4534/4539 | 未见空间条件 |
| 微小-下方了 | 引用大盘/投放/LTV/留存/激活/生态/合服上述共用报告，另有直播包5533 | 渠道类型=微信小游戏 |
| App-下方了 | 同系列共用报告 | 渠道类型=官方Android渠道或官方Apple渠道；还存在渠道名称条件对象，其ftv为空，空值条件的效果须UI确认 |
| 支付宝-下方了 | 同系列共用报告，含合服 | 渠道名称=支付宝小游戏 |
| 投放(App)-下方了 | 同系列共用报告 | 渠道名称=信息流投流安卓包1/2/3 |
| 抖小-下方了 | 同系列共用报告 | 渠道类型=抖音小游戏 |
| 直播-下方了 | 同系列共用报告 | 渠道名称=抖音直播投放包或主播直播体验包 |
| 转端数据-下方了 | 大盘5940/5941；字节/自然量5636/5709；新增LTV5751；新增ROI5752；付费留存5774 | 未见空间条件；转端规则主要在SQL内部 |

个人容器另有默认容器（林仕杰需求、海滩支付宝、投放调控、新增体验/基础/流失/推进/openid留存/角色进度/进游转化）、“黄曼茜kk-移交工作”（微小每日、在线时长、战斗、首日承接）、“空间-全渠道-一步两步”（服务器生态、激活登录）。它们是导出覆盖的一部分，不应当作上述项目空间的现行业务裁定。特别5747/5748/5749 SQL实际指向项目22，属于必须隔离标注的跨项目配置。

## 大盘、活跃、新增、留存与LTV

**3911 大盘**：先将三活跃事件按角色×日期去重，再按角色×同日左连正额pay_log，随后连接用户表，按nb_open_id统计新增/活跃及付费人数。用户表先对同一nb_open_id求最早create_role_time与首渠道，日期>=2025-12-19 11:53，激活渠道/媒体参数过滤。证据SQL L125–161、L167–210。现金按payment/100；只看payment>0，未额外限定pay_result。付款记录若没有同日三事件活跃则不会进入此活跃底表；这与单独直接SUM(pay_log)的5717并非同一总体。用户表角色键唯一性及同一openid首创角同秒渠道选择未实测。

**3912 LTV / 3914注册留存**：同一三事件活跃+支付结构，新增锚点是openid最早角色创建日期，日龄+1。3912分子为截至N日累计现金，分母为login_days=1的不同nb_open_id；3914按login_days=N计算第N自然日仍活跃/首日新增。3912 L76–103、3914 L111–134显示：同一个 `${PartDate:date1}` 同时限制活跃与支付扫描，观察期可能被页面选期截断，不能将该参数只理解为cohort注册日期。SQL本身未看到逐DN成熟NULL保护；未来日0与未成熟不得等同。3914显示为百分号字符串，复合汇总不能直接算数值均值。

**3915存量付费留存**：先取选期内正额支付，同角色联活跃，openid首付日龄取选期内支付最早值（L44–61）；第N日分母累计纳入截至N日已首付者，分子为该日活跃且此前已首付者（L39–40与上层sum）。与4985“新增首日付费角色后续登录”的固定首付cohort不等价。首付扫描受date6控制，若未覆盖全历史可能并非历史首付；需要使用者确认选期含义。

**4534 vs4539**：首日R档相同0/6/30/100/300/500/1000，4534的分母去重nb_open_id，4539去重#account_id（各SQL L4–13）。不能把两者同名累充列直接当同一主体LTV。3916/4183等也有首日R维度，须沿各报告实际键。

**原生角色留存4983/4984/4985/5010**：`eventView.taIdMeasureVo=#account_id`；first事件为首创角日in_out_log（4985改首日正额pay_log），return事件分别pay_log/in_out_log；4983 `STAGE_ACC_PCV`、quota=`#vp@payment_yuan` 表示其配置的周期累计人均值。4984是登录留存，4985首日付费后登录留存；5010还加user.total_payment>0、自定义“活跃/阶段付费用户”公式，不能简称普通付费留存。openid对应4981/4982/4986/5009/5429主体是user.nb_open_id，日龄用openid_create_days。分层标签仍可能用rclass_level_role（角色标签），跨角色怎样挂到openid主体需核查。

**成熟与不完整样本**：4981/4982/4983/4984/4985/4986/5010/5047/5292/5293/5429设置 `hideIncompleteData=true`；5009/5040/5046/5062/5097=false。该配置是隐藏不完整数据显示策略，不能替代确认保留周期unitNum、首日collectFirstDay和分母聚合方式。5046每日ARPPU是每日pay_log金额/当日付费人；5062是当日付费人/当日活跃人；5097展示阶段累计付费人数再配新增基数，不能将其当当日付费率。5046 `retentionStageInfo.simStat=weight_avg`，跨日期展示也应沿数数原生权重。

**每日小图标题偏差**：5712标题含openid但事件active_log、统计#user_id；5714是in_out_log/user.nb_open_id；5715是in_out_log/#user_id；5716首创角日in_out_log/#user_id；5723新增事件却用active_log；5732标题WAU(nb_openid)实际#user_id，5733 MAU才是nb_open_id。证据各 `events[].quotaEntities[].taIdMeasure` 与 `eventView.timeParticleSize`。这是实际配置差异，不代表#user_id与角色必然一一对应，须元数据核对。

## 现金、代币与商品分析

**6043付费路径**：本轮线上SQL已是#account_id角色路线（L13、L35–37、L80–85），按该角色历史首次创建日选新增、微信渠道映射，首日正额pay_log，不限定pay_result，payment分转元（L115）。按支付时间再order/product/name/amount排序（L93–103），整条角色路径，不是每单对总表。分档0/6/30/100/300/500/1000；路径人数、金额份额按各付费层独立分母（L288–310、L346–354）。与FACTS中最新角色维度规则一致；本轮仅静态确认，未证明完整执行性能或去重正确，订单重报未见按order_id强制去重。

**6258付费留存分析**：角色首创角cohort，D5完整成熟 `reg_day+4<CURRENT_DATE`（L28）；首日现金付费分层不计token，不限pay_result（L32–48）。D1–D4商品组合观察则现金或token正值都纳入，剔购买代金券本身（L113–140），商品映射按product_id+product_name（L125–127），另看D5登录。不能把分层金额和商品购买价值理解为相同现金口径。

**5695 /5696商品LTV**：角色cohort、按D1…DN生成观察窗，商品配置表 `ta_ext.product_id_name_41`，现金/代币选择后分转元。5695展开sequence(0,59)，实际支持D1–D60，DN观测日<=昨天（L165–179），不可被本地旧文件名D1–D30误导；5696展开sequence(0,29)，支持D1–D30，观测日<=今天（L470–481），有未成熟展示分支（L470–481等），须读取具体输出指标，不能以“含未成熟”推断所有列分母相同。产品配置缺失/同ID多名/分类冲突要沿报告明示的兜底；映射若未唯一化可能放大金额。

**原生礼包4824/4825/5068/5069/5290**：payment>0的购买人/次数/金额，金额用payment_yuan；付费率通常付费人/in_out_log活跃人，金额占比与人数占比的分子分母过滤在 `customFilters`，不能从同事件公式字符串判作永远100%。标题“首日”的4824实际全局active_days_create<=13且按开服日分组；4825/5290是<7；5107全局server_open_days<=20，5165是active_days_create<=6。以上均不是只首日。

**5107/5165含代币**：排除商品二类“代金券”，金额公式 `product_id_name@price.SUM + payment_all_exclude_coupon.SUM`，不是裸payment+token；必须取得这两个虚拟/维表属性定义，才可判断是否名义售价、补价或现金与代金券重复计数。不能自行推断。

**5013/5014平台政策**：限定channel_id3056211、change_reason字符串'recharge finish'，区分iOS wechat_iap、iOS customer_pay/wxpay与Android/other/harmony/default/$mjc，分母和customFilters以源配置为准；两张差在wx_scene分组。不要把字符串枚举与其它报告change_reason数值1合并。

## 关卡、战力、阵容、广告与时长

**5238关卡渗透**：源码 L256–273区分正常通关(result1且duration空/非0)、跳关(result2或result1且duration0)，符合最新tracking互斥划分；有角色+日期+关卡+battle_uid逐场整理和分层，不是只保留每日最高关。5244是原生 `ta@battle_all` 自定义事件与battle_result比率，虚拟事件定义未导出；不能断定挑战分母等同5238。

**4599难度报**：按角色×日期×map×battle_uid聚合开始/结算（L62–73），`battle_result in(1,2)`都算通关（L5–7）。有每日累计R，不是固定首日R；`sum(DISTINCT online_time)`（L39）会把相等时长值去重，不能当标准日总在线秒。4130/4131/4600为前7日累计R路径；4977是首日R，5792标题明确含代币累充，分层类型须保留差别。日终累计R不是战斗发生时实时累计R。

**3926首充关卡**：实际先取选期内pay_log最早支付，匹配支付前最近 `battle_result` 结算（L9–30），并按destroy_time数组长度3标lost否则win（L16）。这是历史配置，既非“首充前最近进入关卡”，也非全历史首付；不得套用其它项目已确认规则。并列最短间隔的rank()可能保留多条；尚未数值验证。

**英雄/资源**：5484/5485/5486是资源/英雄/战力监控；5860/5861按VIP，5865按累充最终阵容，6063历史付费/最高星级，6253前7日付费/最高星级，不能把持有、最高星级和实际上阵视为同一人数。依赖ta_ext.heroid_41及事件role_id/星级/阵容数组解析；英雄配置ID是否唯一、历史VIP缺失回填逻辑需逐报沿SQL。

**3923广告**：ad_log按日期、location_id/name和change_reason分组，#account_id角色人数/事件次数/触发角色人均次数；事件时间下限2025-10-16 09:45（L1–12）。没有从本导出确认change_reason哪一值是观看/完成/失败，因此不得称为完播率或活跃广告渗透率；无活跃分母。

**3922在线人数**：online_log按自然日期小时分钟SUM(online_count)（L1–4），不是去重在线玩家，也不是在线时长；“1min刷新”标题不证明当前刷新设置。时长相关应从in_out_log.online_time秒汇总再/60分钟；旧体验报仍可出现独立SUM或DISTINCT SUM，需要保留差异。

## VIP流失、客服与外挂

**VIP流失5665/5667/5669/5670**：按角色分析，使用total_payment分转元或参数×100，至少一个版本现金窗口还限制pay_result=1（5665 L497–508）。其“VIP2000+”是报告参数/专题门槛，不覆盖Canonical干预5000、大R100000的不同专题。5667/5670认证来自ta_dim.dim_41_0_16377，5669来自ta_ext.vip_authentication_41；源表不同应标依赖，不可默认名单一致。5665相对current_date的近7/14/21/28日行为与付费趋势不是固定新增cohort；未完整重算预警分值。5261大超R专题也不能自动套2000门槛。

**5240外挂治理**：排除合作battle_type8、要求attacked_times>=100（L110–112），异常含refresh_card>2、主线duration<100、hp_lost为空、受击但墙及盾无扣血（L123–142）。此下方了SQL实际未在“主线duration<100”分支附map_id>10；不能把迁移弯月勇者时用户确认的目标项目条件反写此报告。累充来源total_payment/100，是其事件含券字段，非pay_log重算现金。

**5804战力异常**：按角色与事件日期回查历史标签ta.history_tag_41，选择主线battle_result和观察期内战力；报告标题已注明需人工确认。历史标签按#long_id和用户表#user_id映射、选择时间有效性必须验数，不能当可直接自动封禁规则。

**6181伤害异常**：主线battle_type1，事件battle_check，battle_array各元素value相加为伤害，domain空值被COALESCE当release（L14–30）；同角色/服务器/关卡/battle_uid重复取最新（L37–54），历史VIP快照（ta.history_tag_41）分层。基准先取同关卡同VIP P99，样本>=1000且P99>0才使用，否则回退同关卡全服P99（L120–177）。>5观察、>10高、>20极高，>5且至少2关跨关卡升级（L197–231）。这是下方了原版VIP层，不能套用弯月勇者已确认的战斗时现金累充分层。基准来自当前选期且包含被检样本，并非独立训练集；小样本全服基准没有同等1000门槛，异常身份/JSON解析正确性未重算。

## 活动、SLG、合服、渠道与ROI

**活动模板与具体活动**：5387/5391/5392、5430/5600/5601、6118/6119、5853/5854等同属活动周期/完整参与样本/VIP或付费分层家族，但活动事件、起止、商品二类、参与判定各自独立。5387可见活动前vip_change_log及event_time前界连接，不能使用当前VIP替代活动开始前VIP。礼包金额常现金为0取token，再/100；活动总收入与专题商品贡献并非同分子。5414/6144/5856是兑换商店，5427/6145是货币获取，5857/5858资源消费、5859概率，应分别沿change_reason/道具名/产销字段而非都当现金。

**闹诡金矿5431/5432**：存在赛季/开服成熟周期、历史VIP、占领和掠夺的分日与汇总家族；Canonical约定任意金矿事件参与、change_reason1占领/3掠夺，次数人均分别除对应参与人数。日汇总不能直接平均成全期人均，赛季归属按期内in_out_log最后非空值而非玩家当前season。

**SLG6248/6251/6255/6256/6299/6303/6307**：按投放批次与上线前后对比，不是新增7日留存。6248实际#user_id主体（L134），现金0时取token/100（L137–150），数据上界还受2026-11-29固定日期与北京时间昨天二者较小值约束（L173）。6255显式第一批1–146服11月11日，第二批147–1040服11月16日，前锚点为上线前14日（L3–10）；固定锚点当天in_out_log活跃人，之后1/3/7日是首次回访落在期限内的累计回访，而非第N日点留存（L40–53）；VIP按上线前记录归档，但实际是上线前所有vip_change_log记录的MAX(GREATEST(before,after))，不是最后一次VIP快照（6255 L33–37）；若有降VIP历史两者不同。6307特指826–1040服且剔商品/关服日，不能并到6255全第二批。6299/6303还按合服子组。所有比较必须沿各报批次区间、等长成熟窗和是否剔关服，不凭标题“前后”平均拼接。

**合服生态5489/5605/5633/5637/5638/5753/5862**：原生5633按season>=2；5637要求zone_id非空并拆合服ID及起止区间，5638汇总。原生clan_uid人数可代表部落数，其过滤并不完全一致（5637排0，5638一处未排），不宜合成同一部落规模定义。5862按赛季2/3与zone建立合服时间/范围、后7日商品付费；现金0取token（L220附近），分母和成熟样本须与金额同窗。不得以当前最新zone替代历史合服归属。

**转端5940/5941/5636/5709/5751/5752/5774**：nb_open_id跨角色身份，渠道新增锚点与全游戏首创角不同；首激活微信后来进端包为转端，端包池与事件渠道判定分开。5751/5752 SQL按昨日成熟判断每个D1–D180，5751 L3836等对active_channel3056211的收入乘0.4，人头不打折；不要把此结算收入与普通3912现金LTV混用。5940/5941大盘另有“新增后续总付费金额”，不能解读为只当日流水。各SQL内部渠道字典依赖ta_ext.channel_id_41，渠道池应取当时SQL而非从空间名推断。

**ROI5326–5331/5263–5275/5752**：广告消耗来自roi_ad_platform等事件，收入与用户活跃/新增联接，维度依次媒体/投手/广告主/APPID/包体/归因类型，不能跨粒度直接JOIN。Canonical已警示channel_id_41的gravity_app_id可能1:N，APPID double需要标准化后关联，防止消耗重复。再归因不是自然新增，转端0.4结算亦只适用对应家族。媒体NULL/空串应统一natural，但旧报有'自然量'仅替换NULL（3911 L187–191），实际输出名与当前规则不同，不能默默统一。

## 需确认与后续验收清单

以下项目尚未业务裁定或执行验证；本次没有修改线上报表，也没有改Canonical。

1. 元数据UI依赖：虚拟属性 `active_days_create/active_days/openid_create_days/create_role_days` 的精确定义、时区、0/1起算；`payment_yuan/payment_rmb/payment_all_exclude_coupon` 与 `product_id_name@price` 的单位及去重；虚拟事件 `ta@battle_all` 的事件并集/筛选。需源码或元数据原生导出，名称不足为证。
2. 标签依赖：`rclass_level_role`、`first_day_pay_users`、`tag_20260203_1`、`tag_20240813_1`、`tag_20241009_1`、`tag_20251223_1` 等具体定义、刷新周期、LATEST/AUTO/固定日期策略。最新标签回填历史可能造成历史报表漂移；历史VIP标签需有效日期映射验证。
3. 5712/5732标题与主体不符；5745/5746引用 `log_in_out` 与tracking事件 `in_out_log`不同；需确认是有效历史别名/事件还是失效配置。5746“付费4留”事件层筛选与其它付费留存不同，必须继续核对其完整customFilters后才能确认缺筛选，不能仅以本摘要定错。
4. 4824/5107等“首日”标题与实际日龄过滤不一致；请使用者决定保留实际多日窗口或修正标题/逻辑。3926首充采用选期首次支付前最近结算，不能跨项目泛化。
5. 3911/3912/3914三事件活跃与Canonical in_out_log不同，3912等同选期限制cohort和后续观察；成熟值0、未成熟值和NULL需分开。是否沿旧报保留应用户裁定。
6. App空间渠道名称空ftv的语义、空间条件对SQL报表的参数映射、看板默认参数和默认日期须UI核对；导出空间条件已留存，但不据此假设SQL自动继承。
7. 关联唯一性检查：用户表角色键、商品配置ID+名、hero表、渠道APPID、认证维表；订单order_id重复上报、battle_uid跨角色冲突与历史标签同日多条。未实际执行重复率/金额对账。
8. 个人容器项目22报告5747/5748/5749须隔离为跨项目历史配置；不要据此宣称下方了使用v22。3个个人容器的存在不证明团队仍在维护。
9. 动态日期宏别名前缀存在静态风险：6181 L25、5240 L99、5695 L161/240、5696 L467/554、6253 L20、5264 L90、5265 L295/562、5267 L558、5795 L594/620、5804 L75、3917 L26、4977 L129/141/166、6063 L20等是 `e.${PartDate:date}` / `u.${PartDate:date}`。与根规则“参数为完整条件、不加别名”冲突；未经实际宏展开与查询执行，不能宣称已运行成功或必然报错。应优先在UI验证一条成熟日期查询并检查展开SQL。
10. ad_log.change_reason枚举与在线数online_log.online_count粒度未从tracking报告配置确认；广告没有证据可标观看/完播，时长不得以在线人数替代。

建议验数顺序：先导出元数据与有效页面参数，再选同一成熟日期/渠道用原生与SQL分别核对角色数/openid数/活跃并集/现金流水/含券消费；随后核对每个留存分母、成熟DN、同日支付完整性与JOIN倍数；活动和SLG按已固定窗口验数。不要直接全面改口径。

## 205份报告的结构化定位索引

下面按reportId枚举实际模型、事件/表及关键配置。它是全覆盖定位清单，不表示205条SQL逐一人工复算。原生复杂customFilters、splits/分桶/公式隐藏配置保留在完整源JSON，本表不展开。SQL“含字段”只表示出现字段而非声明它就是唯一主体。

| ID / 报告名 | 类型与源 | 定位线索 |
|---|---|---|
| 3911 大盘数据（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 216行；含字段#account_id,nb_open_id；online_time@L185；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3912 LTV（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 106行；含字段#account_id,nb_open_id；online_time@L94；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3913 【分媒体】LTV（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 82行；含字段#account_id,nb_open_id；online_time@L70；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3914 注册留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 141行；含字段#account_id,nb_open_id；online_time@L129；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3915 存量付费用户留存（nb_open_id）new | SQL：ta.v_event_41,ta.v_user_41 | 87行；含字段#account_id,nb_open_id；online_time@L71；参数date6:事件时间,time2:新增时间,text4:媒体,number4:激活渠道ID |
| 3916 【分首日付费R】新增首日付费留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 150行；含字段#account_id,nb_open_id；online_time@L112；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3917 激活登录 | SQL：v_event_41 | 71行；含字段；；参数date1: |
| 3918 新增前期关键行为转化（nb_open_id） | SQL：ta.v_event_41,ta.v_user_41 | 375行；含字段nb_open_id；pay_result@L243；参数time1:事件时间,time2:账号首次激活时间,text3:媒体 |
| 3919 【分媒体&服务器】大盘数据（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 73行；含字段#account_id,nb_open_id；online_time@L60；参数date1:事件时间,number4:激活渠道ID,text3:媒体,number5:服务器ID |
| 3920 【分媒体&服务器】投放数据 | SQL：ta.v_event_41,ta.v_user_41 | 118行；含字段#account_id,nb_open_id；online_time@L109；参数text2:用户首次出现渠道ID,text3:媒体,time4:账号首次出现时间 |
| 3922 【不分服】当天实时在线人数（1min刷新） | SQL：v_event_41 | 4行；含字段；；参数date1: |
| 3923 激励广告 | SQL：v_event_41 | 12行；含字段#account_id,nb_open_id；；参数date1: |
| 3926 首充对应关卡位置 | SQL：ta.v_user_41,v_event_41 | 46行；含字段#account_id,nb_open_id；online_time@L41；参数time1: |
| 3927 【分媒体】注册留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 141行；含字段#account_id,nb_open_id；online_time@L129；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 3928 【分媒体】存量付费用户留存（nb_open_id）new | SQL：ta.v_event_41,ta.v_user_41 | 88行；含字段#account_id,nb_open_id；online_time@L72；参数date6:事件时间,time2:新增时间,text4:媒体,number4:激活渠道ID |
| 3934 首日流失最后行为序列 | SQL：ta.v_event_41,ta.v_user_41 | 80行；含字段#account_id,nb_open_id；online_time@L58；参数date1:,text2:媒体,time10:openid首次出现时间,Variable11:第x天登录/付费情况筛选,number9:首日付费金额,number6:活跃天数 |
| 3936 开始战斗 | 事件：battle_star | 主体配置=#account_id；groupBy=battle_type,map_id；eventView.filts=tag_20251223_1,domain |
| 3953 在线时长 | SQL：ta.v_event_41,ta.v_user_41 | 42行；含字段#account_id,nb_open_id；online_time@L2；参数date1:,time1:创角时间 |
| 4130 【前7日体验】每天战力增长情况（累计付费R） | SQL：ta.v_event_41,ta.v_user_41 | 112行；含字段#account_id,nb_open_id；online_time@L34；参数date1:事件时间,text2:媒体,time:新增日期,number6:活跃天数,number8:服务器id |
| 4131 【前7日体验】关卡&战力增长（每日累计R）（默认首日） | SQL：ta.v_event_41,ta.v_user_41 | 206行；含字段#account_id；当前日/成熟逻辑@L170；参数date1:事件时间,text2:媒体,number8:服务器id,number6:活跃天数 |
| 4132 【前7日体验】主线关卡漏斗（战斗开始）（每日累计R） | SQL：ta.v_event_41,ta.v_user_41 | 103行；含字段#account_id,nb_open_id；online_time@L29；参数date1:事件时间,text2:媒体,number6:活跃天数,number8:服务器id |
| 4134 【前7日体验】主线关卡进度（最后一关）（每日累计R） | SQL：ta.v_event_41,ta.v_user_41 | 105行；含字段#account_id,nb_open_id；online_time@L30；参数date1:事件时间,text2:媒体,number6:活跃天数,number8:服务器ID |
| 4136 全服玩家信息 | SQL：ta.v_event_41,ta.v_user_41 | 546行；含字段#account_id,nb_open_id；当前日/成熟逻辑@L139,online_time@L135；参数text1:角色id,number2:创角渠道ID,number3:服务器ID,time4:创角时间,text5:openid,text6:星云openid,text7:角色昵称,number8:角色真实累充,number9:openid真实累充,text10:用户来源 |
| 4149 【分媒体】大盘数据（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 229行；含字段#account_id,nb_open_id；online_time@L192；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 4151 【分是否滚服】服务器生态 | 事件：in_out_log,pay_log,新增首日付费率,新增首日ARPU,新增首日ARPPU,LTV1,LTV2,LTV3,LTV7,终生LTV,次留,3留,7留,付费次留,付费3留,付费7留,in_out_log,pay_log | 主体配置=#user_id,clan_uid；groupBy=region_id,server_open_time,tag_20260203_1；eventView.filts=domain |
| 4155 【分媒体】新增首日付费留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 154行；含字段#account_id,nb_open_id；pay_result@L113,online_time@L126；参数Variable1:默认截止今天,number5:激活渠道id,text4:媒体 |
| 4156 新增首日付费留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 154行；含字段#account_id,nb_open_id；pay_result@L113,online_time@L126；参数Variable1:默认截止今天,number5:激活渠道id,text4:媒体 |
| 4177 投放数据 | SQL：ta.v_event_41,ta.v_user_41 | 118行；含字段#account_id,nb_open_id；online_time@L109；参数text2:用户首次出现渠道ID,text3:媒体,time4:账号首次出现时间 |
| 4180 前7日每日付费路径（每天） | SQL：ta.v_event_41,ta.v_user_41 | 38行；含字段#account_id,nb_open_id；online_time@L31；参数date1:事件时间,text2:媒体,number3:账号首次出现渠道id,number5:活跃天数 |
| 4183 【分媒体】【分首日付费R】新增首日付费留存（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 150行；含字段#account_id,nb_open_id；online_time@L112；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 4438 广告素材分析表（默认今日） | SQL：ta.v_event_41,ta.v_user_41 | 330行；含字段#account_id,nb_open_id；；参数time1:事件时间,time2:账号首次激活时间,text3:媒体,text4:广告ID |
| 4447 【汇总】投放数据 | SQL：ta.v_event_41,ta.v_user_41 | 118行；含字段#account_id,nb_open_id；online_time@L109；参数text2:用户首次出现渠道ID,text3:媒体,time4:账号首次出现时间 |
| 4534 【分媒体】【分首日付费R】LTV（nb_open_ID） | SQL：ta.v_event_41,ta.v_user_41 | 119行；含字段#account_id,nb_open_id；online_time@L83；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 4539 【分媒体】【分首日付费R】LTV（角色） | SQL：ta.v_event_41,ta.v_user_41 | 118行；含字段#account_id,nb_open_id；online_time@L83；参数date1:事件时间,number4:激活渠道ID,text3:媒体 |
| 4599 【前7日体验】主线关卡通关率（用来说明关卡难度）（默认创角首日）（每日累计R） | SQL：ta.v_event_41,ta.v_user_41 | 77行；含字段#account_id,nb_open_id；online_time@L15；参数date1:事件时间,text1: 媒体,time2:创角天数,number3:创角天数,number4:战斗类型 |
| 4600 【前7日体验】每天战斗数量（每日累计R） | SQL：ta.v_event_41,ta.v_user_41 | 117行；含字段#account_id,nb_open_id；online_time@L39；参数date1:事件时间,text2:媒体,number6:活跃天数,number8:服务器id |
| 4638 【角色】大盘指标表（LTV&留存） | SQL：ta.v_event_41,ta.v_user_41 | 109行；含字段#account_id,nb_open_id；online_time@L80；参数date1:事件时间,text2:媒体,time3:创角时间 |
| 4639 【角色】首日付费档位表现表（LTV&留存） | SQL：ta.v_event_41,ta.v_user_41 | 115行；含字段#account_id,nb_open_id；online_time@L86；参数date1:事件时间,text2:媒体,time3:创角时间 |
| 4640 首日付费档位的“档位跃迁表” | SQL：ta.v_event_41,ta.v_user_41 | 93行；含字段#account_id,nb_open_id；online_time@L66；参数date1:事件时间,text2:媒体,time3:创角时间 |
| 4649 【投放】主线关卡通关率（首日） | SQL：ta.v_event_41,ta.v_user_41 | 76行；含字段#account_id,nb_open_id；online_time@L15；参数date1:事件时间,text1: 媒体,time2:创角天数,number3:创角天数 |
| 4774 启动登录耗时明细 | SQL：ta.v_event_41 | 42行；含字段；；参数date1: |
| 4779 玩家战力变化原因 | SQL：ta.v_event_41,ta_dim.dim_41_0_16734 | 42行；含字段#account_id；；参数date1:变化日期区间,text:玩家uid |
| 4790 【分首日付费R】新增后N日在线时长 | SQL：ta.v_event_41,ta.v_user_41 | 500行；含字段#account_id；duration@L235；参数date: |
| 4824 礼包购买情况-首日分析 | 事件：pay_log,付费率,付费人数占比,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=#vp@server_open_days；eventView.filts=#vp@active_days_create |
| 4825 礼包类型购买情况-首日分析 | 事件：pay_log,付费率,付费人数占比,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=#vp@active_days_create；eventView.filts=#vp@active_days_create |
| 4870 【分R】创角后每天付费内容 | SQL：ta.v_event_41,ta.v_user_41 | 248行；含字段#account_id,nb_open_id；online_time@L113；参数date1:,text2:媒体,number3:活跃天数,time4:创角时间 |
| 4977 【前7日体验】每天战力增长情况（首日付费R） | SQL：ta.v_event_41,ta.v_user_41 | 197行；含字段#account_id；；参数date2:,text2:媒体,number8:服务器id,date1:事件时间,number6:活跃天数 |
| 4981 新增留存（openid） | 留存：in_out_log | 主体配置=nb_open_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 4982 新增LTV（openid） | 留存：in_out_log,pay_log | 主体配置=nb_open_id；groupBy=；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 4983 新增LTV（角色） | 留存：in_out_log,pay_log | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 4984 新增留存（角色） | 留存：in_out_log | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 4985 付费留存（角色） | 留存：pay_log,in_out_log | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 4986 付费留存（openid） | 留存：pay_log,in_out_log | 主体配置=nb_open_id；groupBy=rclass_level_role；eventView.filts=domain；hideIncompleteData=True；unitNum=7 |
| 5009 付费渗透留存（openid） | 留存：in_out_log,付费渗透留存 | 主体配置=nb_open_id；groupBy=；eventView.filts=total_payment；hideIncompleteData=False；unitNum=7 |
| 5010 付费渗透留存（角色） | 留存：in_out_log,付费渗透留存 | 主体配置=#account_id；groupBy=；eventView.filts=total_payment；hideIncompleteData=True；unitNum=7 |
| 5013 每日ios支付占比-汇总 | 事件：pay_log,ios官方支付、安卓流水比,ios客服支付、安卓流水比 | 主体配置=；groupBy=；eventView.filts=change_reason,channel_id |
| 5014 每日ios支付占比-分场景 | 事件：pay_log,ios官方支付、安卓流水比,ios客服支付、安卓流水比 | 主体配置=；groupBy=wx_scene；eventView.filts=change_reason,channel_id |
| 5034 首日关卡进度 | 事件：battle_result,达到玩家数占比,通关率 | 主体配置=#user_id；groupBy=rclass_level_role；eventView.filts=battle_type,#vp@active_days_create |
| 5040 新增LTV-分时段（角色） | 留存：in_out_log,pay_log | 主体配置=#account_id；groupBy=#event_time；eventView.filts=；hideIncompleteData=False；unitNum=7 |
| 5041 前7日关卡进度（创角） | 事件：ta@battle_all,达到率,battle_result,通关率 | 主体配置=#user_id；groupBy=rclass_level_role,#vp@create_role_days；eventView.filts=battle_type,#vp@active_days_create |
| 5046 新增后每日ARPPU（角色）-拆分付费分层 | 留存：in_out_log,pay_log,ARPPU | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=False；unitNum=7 |
| 5047 流水增长（角色）-拆分付费分层 | 留存：in_out_log,pay_log,累计付费金额 | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 5059 【英雄&阵容】英雄上阵率-去除2-6前-7日付费分层 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 263行；含字段#account_id,nb_open_id；；参数date1:,number4:活跃天数,time3:创角时间,text2:媒体 |
| 5062 新增后每日活跃付费率（角色）-拆分付费分层 | 留存：in_out_log,活跃付费率 | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=False；unitNum=7 |
| 5068 礼包类型购买情况-每日 | 事件：pay_log,付费率,付费人数占比,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=；eventView.filts= |
| 5069 礼包购买情况-每日 | 事件：pay_log,付费率,付费人数占比,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=；eventView.filts= |
| 5094 【分首日付费R】新增n日关卡推进 | SQL：ta.v_event_41,ta.v_user_41 | 393行；含字段#account_id；pay_result@L266；参数date1:新增时间,date:观察日期（需要包含新增时间） |
| 5097 新增后累计付费率（角色）-拆分付费分层 | 留存：in_out_log,累计付费率 | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=False；unitNum=7 |
| 5107 礼包购买情况（含代币支付）-首日分析 | 事件：pay_log,付费人数占比,付费率,人均付费次数,付费金额,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=#vp@server_open_days；eventView.filts=#vp@server_open_days |
| 5108 【分首日付费R】新增n日关卡推进-后续是否付费 | SQL：ta.v_event_41,ta.v_user_41 | 380行；含字段#account_id；pay_result@L238；参数date1:新增时间,date:观察日期（需要包含新增时间） |
| 5112 【分首日付费R】新增n日人均剩余资源 | SQL：ta.v_event_41,ta.v_user_41 | 321行；含字段#account_id；；参数date:,date1: |
| 5127 【分首日付费R】新增n日关卡推进-是否持续付费 | SQL：ta.v_event_41,ta.v_user_41 | 407行；含字段#account_id；pay_result@L274；参数date1:新增时间,date:观察日期（需要包含新增时间） |
| 5165 礼包类型购买情况（含代币支付）-首日分析 | 事件：pay_log,付费人数占比,付费率,人均付费次数,付费金额,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=#vp@server_open_days；eventView.filts=#vp@active_days_create |
| 5191 前7日任务进度（创角） | 事件：mission_finish_log,达到率 | 主体配置=#user_id；groupBy=rclass_level_role,#vp@create_role_days；eventView.filts=#vp@active_days_create,task_type |
| 5203 基础运营数据 | 事件：in_out_log,pay_log,in_out_log,pay_log | 主体配置=；groupBy=#vp@ali_test_user,ad_platform；eventView.filts= |
| 5205 第N日流失关卡分布 | SQL：ta.v_event_41,ta.v_user_41 | 398行；含字段#account_id；当前日/成熟逻辑@L268；参数date:,number1:流失日 |
| 5208 【汇总】服务器生态 | 事件：in_out_log,滚服率,pay_log,新增付费滚服率,新增首日付费率,新增首日ARPU,新增首日ARPPU,LTV1,LTV2,LTV3,LTV7,终生LTV,次留,3留,7留,付费次留,付费3留,付费7留,in_out_log,pay_log | 主体配置=#user_id,clan_uid；groupBy=region_id,server_open_time；eventView.filts=domain |
| 5238 关卡渗透 | SQL：ta.user_result_cluster_41,ta.v_event_41,ta.v_user_41 | 692行；含字段#account_id,#user_id；duration@L256；参数date1:,number1:新增内天数  |
| 5240 外挂治理 | SQL：ta.v_event_41 | 195行；含字段#account_id；duration@L51；参数date:,text:角色ID |
| 5244 关卡调整监控 | 事件：ta@battle_all,人数通过率,battle_result,次数通过率 | 主体配置=#user_id；groupBy=；eventView.filts=battle_type |
| 5252 关卡停留留存分析 | SQL：ta.user_result_cluster_41,ta.v_event_41,ta.v_user_41 | 487行；含字段#account_id,#user_id；当前日/成熟逻辑@L116；参数date1: |
| 5261 大超R流失监控 | SQL：ta.v_event_41,ta.v_user_41 | 611行；含字段#account_id；当前日/成熟逻辑@L201,duration@L534；参数number1: |
| 5263 消耗数据 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 47行；含字段；；参数 |
| 5264 【月度查询用】【分包体】每日流水构成 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 116行；含字段nb_open_id；；参数date1: |
| 5265 《下方了》投放数据监控（全） | SQL：ta.v_event_41,ta.v_user_41 | 576行；含字段#account_id,nb_open_id；；参数date:openid新增日期选择,selector1:媒体,selector2:渠道 |
| 5266 媒体付费频次观察 | SQL：ta.v_event_41,ta.v_user_41 | 147行；含字段nb_open_id；；参数date: |
| 5267 《下方了》投放数据监控（分媒体） | SQL：ta.v_event_41,ta.v_user_41 | 575行；含字段#account_id,nb_open_id；；参数date:openid新增日期选择,text4:媒体,selector2:渠道 |
| 5269 媒体玩家付费序列观察 | SQL：ta.v_event_41,ta.v_user_41 | 210行；含字段#account_id,nb_open_id；；参数date:,text1:媒体 |
| 5271 【引力消耗+数数付费】分包体ROI | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 598行；含字段#account_id,nb_open_id；；参数 |
| 5272 【引力消耗+数数付费】分包体&媒体ROI | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 393行；含字段#account_id,nb_open_id；；参数 |
| 5274 【注册留存】分包体 | SQL：ta.v_event_41,ta.v_user_41 | 259行；含字段#account_id,nb_open_id；；参数time2:新增时间,text6:媒体,text5:用户来源渠道id,selector4:系统 |
| 5275 【付费留存】分包体 | SQL：ta.v_event_41,ta.v_user_41 | 602行；含字段#account_id,nb_open_id；；参数date:新增日期,text4:媒体,text5:用户来源渠道id,date6: |
| 5290 单价付费情况-首日分析 | 事件：pay_log,付费率,付费人数占比,付费次数占比,付费金额占比,付费ARPPU | 主体配置=#user_id；groupBy=#vp@active_days_create；eventView.filts=#vp@active_days_create |
| 5292 新增玩家累计付费金额（角色） | 留存：in_out_log,pay_log | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 5293 新增玩家累计付费次数（角色） | 留存：in_out_log,pay_log | 主体配置=#account_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 5326 【引力】分媒体平台 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 273行；含字段；；参数 |
| 5327 【引力】分媒体平台&投手 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 279行；含字段；；参数 |
| 5328 【引力】分媒体平台&投手&广告主账号ID | SQL：ta.v_event_41,ta_ext.channel_id_41 | 254行；含字段；；参数 |
| 5329 【引力】分媒体平台_再归因 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 293行；含字段；；参数text2:渠道ID（channel_id）,text3:媒体平台 |
| 5330 【引力】分媒体平台&投手_再归因 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 293行；含字段；；参数text2:渠道ID（channel_id）,text3:媒体平台 |
| 5331 【引力】分媒体平台&投手&广告主账号ID_再归因 | SQL：ta.v_event_41,ta_ext.channel_id_41 | 293行；含字段；；参数text2:渠道ID（channel_id）,text3:媒体平台 |
| 5387 活动基础数据（筛选完整参与玩家） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 962行；含字段#account_id；token@L210；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector:任务类型,selector1:礼包筛选 |
| 5391 活动礼包购买 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 1011行；含字段#account_id；token@L456；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5392 活动付费分层 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 309行；含字段#account_id；token@L112；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5414 活动兑换商店购买 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 510行；含字段#account_id；token@L226；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector4:商店限制,selector1:礼包筛选 |
| 5427 活动货币获取情况 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 562行；含字段#account_id；token@L196；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector3:活动货币,selector1:礼包筛选 |
| 5429 新增后N日人均付费 | 留存：in_out_log,ARPU | 主体配置=nb_open_id；groupBy=rclass_level_role；eventView.filts=；hideIncompleteData=True；unitNum=7 |
| 5430 卡池基本数据 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 653行；含字段#account_id；token@L190；参数selector4:道具筛选,selector3:赛季,date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5431 闹诡金矿基础数据-分天 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 636行；含字段#account_id；token@L482；参数date2:统计周期,selector1:礼包筛选 |
| 5432 闹诡金矿基础数据-汇总 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 821行；含字段#account_id；token@L304；参数date2:统计周期,selector1:礼包筛选 |
| 5484 道具监控 | SQL：ta.v_event_41,ta.v_user_41 | 601行；含字段#account_id；；参数date: |
| 5485 英雄监控 | SQL：ta.v_event_41,ta.v_user_41 | 320行；含字段#account_id；；参数date: |
| 5486 战力监控 | SQL：ta.v_event_41,ta.v_user_41 | 380行；含字段#account_id；；参数date: |
| 5489 跨服分组情况 | SQL：ta.v_event_41 | 408行；含字段#account_id；当前日/成熟逻辑@L270；参数 |
| 5531 玩家新增战力构成 | SQL：ta.v_event_41,ta.v_user_41,ta_dim.dim_41_0_16734 | 432行；含字段#account_id；当前日/成熟逻辑@L316；参数date1:变化日期区间 |
| 5533 【微信—直播app】大盘数据 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 417行；含字段nb_open_id；pay_result@L190；参数 |
| 5544 服务器生态-辅助观察 | SQL：ta.v_event_41,ta.v_user_41 | 256行；含字段#account_id；当前日/成熟逻辑@L117,online_time@L160；参数 |
| 5600 卡池付费分层 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 308行；含字段#account_id；token@L112；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5601 卡池礼包购买 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 484行；含字段#account_id；token@L362；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5605 【合服】区服活跃情况 | SQL：ta.v_event_41,ta.v_user_41 | 137行；含字段#account_id；pay_result@L107；参数date1:,number:区服ID |
| 5633 【合服】合服流水（当前赛季划分） | 事件：pay_log,in_out_log,pay_log | 主体配置=；groupBy=season；eventView.filts=season |
| 5636 【转端包-字节】大盘数据（openid） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 940行；含字段nb_open_id；当前日/成熟逻辑@L519,0.4系数@L33；参数date:,text3:媒体 |
| 5637 【合服-分合服ID】合服后每日数据 | 事件：in_out_log,pay_log,in_out_log,pay_log | 主体配置=clan_uid；groupBy=zone_id,zone_id@start_region,zone_id@end_region；eventView.filts=zone_id |
| 5638 【合服】合服后每日数据 | 事件：in_out_log,pay_log,in_out_log,pay_log | 主体配置=clan_uid；groupBy=；eventView.filts=zone_id |
| 5665 VIP流失预警（2000+） | SQL：ta.v_user_41,v_event_41 | 574行；含字段#account_id；pay_result@L498,当前日/成熟逻辑@L48,0.4系数@L94,online_time@L217；参数number:累充金额 |
| 5667 【VIP】【分R】流失规模 | SQL：ta.v_user_41,ta_dim.dim_41_0_16377,v_event_41 | 121行；含字段#account_id,nb_open_id；online_time@L11；参数number3:距今未登录天数,number2:历史累充金额,time1:最后登出时间 |
| 5669 【VIP】流失名单（累充2000+） | SQL：ta.v_user_41,ta_ext.vip_authentication_41,v_event_41 | 139行；含字段#account_id,nb_open_id；online_time@L12；参数number3:距今未登录天数,number2:历史累充金额,time1:最后登出时间 |
| 5670 【VIP】【分赛季】流失规模 | SQL：ta.v_user_41,ta_dim.dim_41_0_16377,v_event_41 | 121行；含字段#account_id,nb_open_id；online_time@L11；参数number3:距今未登录天数,number2:历史累充金额,time1:最后登出时间 |
| 5695 付费项LTV贡献（小类） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 398行；含字段#account_id；token@L202,当前日/成熟逻辑@L178；参数text:媒体,date:新增日期,number6:新增天数 |
| 5696 付费项LTV贡献（含未成熟） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 735行；含字段#account_id；token@L507,当前日/成熟逻辑@L481；参数date:,number6:新增天数 |
| 5709 【转端包-自然量】大盘数据（openid） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 940行；含字段nb_open_id；当前日/成熟逻辑@L519,0.4系数@L33；参数date:,text3:媒体 |
| 5712 渠道DAU变化（openid） | 事件：active_log | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5713 分渠道流水变化 | 事件：pay_log | 主体配置=；groupBy=channel_id,channel_id@channel_name；eventView.filts=domain |
| 5714 每日活跃nb_openid | 事件：in_out_log | 主体配置=nb_open_id；groupBy=；eventView.filts=domain |
| 5715 每日活跃角色 | 事件：in_out_log | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5716 每日新增角色 | 事件：in_out_log | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5717 每日流水 | 事件：pay_log | 主体配置=；groupBy=；eventView.filts=domain,#vp@payment_rmb |
| 5718 新增（openid） | SQL：ta.v_event_41,ta.v_user_41 | 408行；含字段#account_id,nb_open_id；pay_result@L283,当前日/成熟逻辑@L261；参数time3: |
| 5719 每日新增首日付费角色 | 事件：pay_log | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5720 每日用户贡献 | SQL：ta.v_event_41,ta.v_user_41 | 275行；含字段#account_id,nb_open_id；pay_result@L189,当前日/成熟逻辑@L168；参数date1: |
| 5721 【历史累计】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据） | SQL：ta.v_event_41,ta.v_user_41 | 470行；含字段#account_id,nb_open_id；pay_result@L309,当前日/成熟逻辑@L285；参数time3:日期,text6:媒体平台,text4:渠道ID（channel_id）,number5:服务器ID |
| 5722 ARPU（角色） | 事件：ARPU | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5723 每日新增&活跃 | 事件：active_log,in_out_log | 主体配置=#user_id；groupBy=；eventView.filts=domain |
| 5729 【openid】活跃留存 | SQL：ta.v_event_41,ta.v_user_41 | 449行；含字段#account_id,nb_open_id；当前日/成熟逻辑@L6；参数date7:活跃时间,text6:媒体平台,text5:用户来源渠道ID |
| 5730 【每周】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据） | SQL：ta.v_event_41,ta.v_user_41 | 454行；含字段#account_id,nb_open_id；pay_result@L306,当前日/成熟逻辑@L284；参数time3:日期,selector1:媒体平台,selector2:用户来源渠道 |
| 5731 【每月】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据） | SQL：ta.v_event_41,ta.v_user_41 | 473行；含字段#account_id,nb_open_id；pay_result@L305,当前日/成熟逻辑@L285；参数time3:日期,selector1:媒体平台,selector2:用户来源渠道 |
| 5732 渠道WAU变化（nb_openid） | 事件：in_out_log | 主体配置=#user_id；groupBy=ad_platform；eventView.filts=domain |
| 5733 渠道MAU变化（nb_openid） | 事件：in_out_log | 主体配置=nb_open_id；groupBy=ad_platform；eventView.filts=domain |
| 5734 媒体每周流水变化 | 事件：pay_log | 主体配置=；groupBy=ad_platform；eventView.filts=domain |
| 5735 渠道每月流水变化 | 事件：pay_log | 主体配置=；groupBy=ad_platform；eventView.filts=domain |
| 5736 渠道每月新增openid变化 | SQL：ta.v_event_41,ta.v_user_41 | 421行；含字段#account_id,nb_open_id；pay_result@L285,当前日/成熟逻辑@L264；参数time3: |
| 5737 渠道每周新增openid变化 | SQL：ta.v_event_41,ta.v_user_41 | 415行；含字段#account_id,nb_open_id；pay_result@L241,当前日/成熟逻辑@L267；参数time3: |
| 5738 周流水 | 事件：pay_log | 主体配置=；groupBy=；eventView.filts=domain |
| 5739 月流水 | 事件：pay_log | 主体配置=；groupBy=；eventView.filts=domain |
| 5740 每月日均DAU | SQL：ta.v_event_41,ta.v_user_41 | 462行；含字段#account_id,nb_open_id；pay_result@L311,当前日/成熟逻辑@L289；参数time3:日期,selector1:媒体平台,selector2:用户来源渠道 |
| 5741 每周日均DAU | SQL：ta.v_event_41,ta.v_user_41 | 462行；含字段#account_id,nb_open_id；pay_result@L312,当前日/成熟逻辑@L290；参数time3:日期,selector1:媒体平台,selector2:用户来源渠道 |
| 5742 【每月】【分充值渠道】大盘数据（nb_open_ID）（汇总数据：默认展示全部渠道汇总数据） | SQL：ta.v_event_41,ta.v_user_41 | 611行；含字段#account_id,nb_open_id；当前日/成熟逻辑@L213；参数time3:日期,selector1:媒体平台,selector2:用户来源渠道 |
| 5743 【分服】【滚服】大盘数据（nb_openid） | SQL：ta.v_event_41,ta.v_user_41 | 445行；含字段#account_id,nb_open_id；当前日/成熟逻辑@L262；参数number2:服务器id,time3:登录时间,selector1:媒体平台,selector2:是否滚服 |
| 5745 服务器生态（角色维度）（滚服标签次日生效） | 事件：log_in_out,pay_log,首日付费率,首日ARPPU,LTV1,LTV2,LTV3,LTV7,LTV14,次留,3留,7留 | 主体配置=#user_id；groupBy=region_id,server_open_time,tag_20240813_1；eventView.filts=domain |
| 5746 【今日实时】服务器生态（角色维度） | 事件：log_in_out,battle_result,pay_log,首日付费率,首日ARPU,首日ARPPU,LTV—1,LTV—3,LTV—4,LTV—5,LTV—6,LTV—7,LTV—14,LTV—21,付费次留,付费3留,付费4留,付费5留,付费6留,付费7留,付费14留,付费21留 | 主体配置=#user_id；groupBy=region_id,server_open_time；eventView.filts=domain |
| 5747 激活登录(1) | SQL：v_event_22 | 30行；含字段#account_id；；参数date1: |
| 5748 【openid】首次登录—战斗—付费转化 | SQL：ta.v_user_22,v_event_22 | 93行；含字段#account_id；pay_result@L60；参数time2: |
| 5749 新增前期关键行为转化（nb_open_id）(1) | SQL：ta.v_event_22,ta.v_user_22 | 169行；含字段#account_id,nb_open_id；；参数time1:事件时间,time2:新增时间,text3:媒体 |
| 5751 【转端包】新增LTV | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 5518行；含字段nb_open_id；当前日/成熟逻辑@L20,0.4系数@L3836；参数text3:媒体平台,date: |
| 5752 【转端包】新增ROI | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 10043行；含字段nb_open_id；当前日/成熟逻辑@L46,0.4系数@L6568；参数text3:媒体平台,date:新增日期 |
| 5753 合服前后数据对比 | SQL：ta.v_event_41,ta.v_user_41 | 607行；含字段#user_id；当前日/成熟逻辑@L15；参数 |
| 5774 【转端包】付费留存 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 7826行；含字段nb_open_id；当前日/成熟逻辑@L24；参数text3:媒体平台,date: |
| 5792 新增战力观察（累充分层-含代币消耗） | SQL：ta.v_event_41,ta.v_user_41 | 176行；含字段#account_id；token@L80；参数time:创角日期,number6:新增观察天数 |
| 5795 关卡停留 | SQL：ta.v_event_41,ta.v_user_41 | 766行；含字段#account_id；当前日/成熟逻辑@L679,duration@L393；参数date1:,selector1:关卡类型 |
| 5804 战力异常监测（需要再人工确认一下） | SQL：ta.history_tag_41,ta.v_event_41,ta.v_user_41 | 178行；含字段#account_id,#user_id；当前日/成熟逻辑@L88；参数Variable:战力异常倍率,date:,number6:新增天数 |
| 5830 活动基础数据（分开启天数对比） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 1028行；含字段#account_id；token@L210；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector:任务类型,selector1:礼包筛选 |
| 5853 活动基础数据-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 484行；含字段#account_id；token@L73；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 5854 礼包付费-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 805行；含字段#account_id；token@L338；参数selector2:活跃限制（用于统计活跃和分层）,date2:统计周期,selector1:礼包筛选 |
| 5855 钻石存量变化 | 事件：item_change_day | 主体配置=#user_id；groupBy=#vp@vip_level_text；eventView.filts=item_name,#vp@server_open_days |
| 5856 商店购买-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 535行；含字段#account_id；token@L194；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector4:商店拆分,selector1:礼包筛选 |
| 5857 夏日海滩人均充值、钻石消耗-分海星获取 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 441行；含字段#account_id；token@L248；参数date2:,selector1:礼包筛选 |
| 5858 红皮获取资源情况-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.change_reason_41,ta_ext.product_id_name_41 | 576行；含字段#account_id；token@L253,当前日/成熟逻辑@L538；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector1:商品小类 |
| 5859 抽奖概率-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41 | 346行；含字段#account_id；；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层） |
| 5860 【英雄&阵容】各VIP英雄上阵率 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 487行；含字段#account_id；当前日/成熟逻辑@L201；参数date1: |
| 5861 【英雄&阵容】VIP分层英雄上阵率 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 507行；含字段#account_id；当前日/成熟逻辑@L206；参数date1: |
| 5862 合服后7日付费项 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 448行；含字段#user_id；token@L220,当前日/成熟逻辑@L16；参数 |
| 5865 【英雄&阵容】累计分层，最终阵容分布 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 465行；含字段#account_id；；参数date:新增时间,number:新增天数 |
| 5940 【转端包-分包体】大盘数据（openid） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 335行；含字段nb_open_id；当前日/成熟逻辑@L252；参数text3:媒体,date: |
| 5941 【转端包-汇总】大盘数据（openid） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 298行；含字段nb_open_id；当前日/成熟逻辑@L246；参数text3:媒体,date: |
| 5942 钻石商店购买-夏日海滩 | SQL：ta.v_event_41,ta.v_user_41 | 319行；含字段#account_id；；参数selector2:活跃限制（用于统计活跃和分层）,date2:统计周期,selector4:商店拆分 |
| 6043 付费路径观察 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.channel_id_41 | 370行；含字段#account_id；；参数date:,text1: |
| 6063 英雄人均最高星级-历史付费分层 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 337行；含字段#account_id；当前日/成熟逻辑@L51；参数date:,number1: |
| 6079 双战令基础数据（筛选完整参与玩家） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 401行；含字段#account_id；token@L220,当前日/成熟逻辑@L145；参数selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 6080 双战令英雄星级分布付费率 | SQL：ta.user_result_cluster_41,ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 557行；含字段#account_id,#user_id；token@L331；参数 |
| 6082 双战令拆分养成、VIP等级（筛选完整参与玩家） | SQL：ta.user_result_cluster_41,ta.v_event_41,ta.v_user_41,ta_ext.heroid_41,ta_ext.product_id_name_41 | 837行；含字段#account_id,#user_id；token@L393；参数selector1:礼包筛选 |
| 6118 活动基础数据-万圣节活动 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 491行；含字段#account_id；token@L78；参数date2:统计周期,selector2:活跃限制（用于统计活跃和分层）,selector1:礼包筛选 |
| 6119 礼包付费-万圣节活动 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 805行；含字段#account_id；token@L338；参数selector2:活跃限制（用于统计活跃和分层）,date2:统计周期,selector1:礼包筛选 |
| 6120 【查询】玩家每天充值金额 | 事件：pay_log | 主体配置=；groupBy=total_payment_rmb,nick_name,season,channel_id,channel_id@channel_name,region_id,open_id_create_time,create_role_time,#account_id；eventView.filts= |
| 6144 活动兑换商店购买（万圣节活动） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 502行；含字段#account_id；token@L211；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector4:商店限制,selector1:礼包筛选 |
| 6145 活动货币获取情况（万圣节活动） | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 562行；含字段#account_id；token@L197；参数date2:事件日期,selector2:活跃限制（用于统计活跃和分层）,selector3:活动货币,selector1:礼包筛选 |
| 6181 关卡伤害异常监测 | SQL：ta.history_tag_41,ta.v_event_41,ta.v_user_41 | 274行；含字段#account_id,#user_id；；参数date: |
| 6248 SLG整体表现 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 445行；含字段#user_id；token@L145,当前日/成熟逻辑@L60；参数 |
| 6251 SLG礼包购买 | SQL：ta.v_event_41,ta_ext.product_id_name_41 | 262行；含字段#user_id；token@L90,当前日/成熟逻辑@L21；参数 |
| 6253 英雄人均最高星级-7日付费分层 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.heroid_41 | 323行；含字段#account_id；当前日/成熟逻辑@L51；参数date:,number1: |
| 6255 SLG留存表现 | SQL：ta.v_event_41 | 87行；含字段#user_id；当前日/成熟逻辑@L2；参数 |
| 6256 SLG回访率（按VIP等级） | SQL：ta.v_event_41 | 89行；含字段#user_id；当前日/成熟逻辑@L2；参数 |
| 6258 付费留存分析 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 304行；含字段#account_id；token@L33,pay_result@L32,当前日/成熟逻辑@L28；参数date: |
| 6299 SLG整体表现-拆分合服 | SQL：ta.v_event_41,ta.v_user_41,ta_ext.product_id_name_41 | 331行；含字段#user_id；token@L176,当前日/成熟逻辑@L6；参数 |
| 6303 SLG回访率（按VIP等级）-拆分合服 | SQL：ta.v_event_41 | 134行；含字段#user_id；当前日/成熟逻辑@L3；参数 |
| 6307 SLG第二批826–1040服付费对比（剔除指定小类及关服日） | SQL：ta.v_event_41,ta_ext.product_id_name_41 | 150行；含字段#user_id；token@L54,当前日/成熟逻辑@L5；参数 |
