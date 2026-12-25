# 下方了 · 全渠道 LTV 增长日报

## 当前部署

2026-12-25 核对，接收群为「产品体验群v」，北京时间每日 09:00，任务名 `Beite-LTV-Daily-0900`。换群前的手动发送记录不能证明新群已送达。09:30 版本调优监测独立运行。以实际任务触发器和企微会话为准。

- [工作台](http://127.0.0.1:8732/projects) 由原 GravityWeComReport 管理，配置页在 `/projects#ltv`。不要再启动第二个投放调度器。更改定时会更新 Windows 任务，接收会话和文案保存在本机。单聊测试和正式推送都会真实发送。
- [全渠道看板](https://ta-data.feiyu.com/#/panel/panel/41_2182_0) 选取 3912 LTV（nb_open_ID），激活系统不限。使用播报专用 TA-Chrome 环境静默刷新并导出。筛选快照不符时停止发布。
- 截至昨日，近 12 个自然周及最近 7 个新增日，D1–7、14、30、45、60。整批成熟才显示。以日新增加权计算周 LTV，倍率为同一批未舍入的周 LTVN 除以 LTV1，分母为零留空。日导出值存在两位小数舍入。默认展示最近三个满 D5 的新增周，共同比较 D1、D3、D5，全部满 D7 才追加 D7。
- 固定文档的 000003「LTV倍率」为默认链接，000002「LTV绝对值」提供公式源，000001「数据说明」更新截止日。月归档每天留 42 行。回读校验通过后发送文字链接和图片，分别记录回执。

## 换机恢复

1. 沿用原项目 Windows 环境、Node、Playwright、PowerShell 7 和 wecom-cli。后台默认使用本机 Python 3.14，安装 Pillow。运行 `python -m unittest -v` 验证离线计算和模拟回执。依赖检查须在此目录执行。
2. 重新授权企微及数数。若专用会话失效，运行上级目录 start-external-ta.ps1 完成登录并关闭专用窗口。先用 `python report.py --fetch` 只生成预览，核实 scope.json 和核对.csv。历史回放命令为 `python report.py --csv 文件路径 --date YYYY-MM-DD`，禁止从历史文件发布。
3. 仓库根 output/ltv-preview 仅本机保存。receipt.json 包含固定文档 url，approved.json 包含同一 url、已核验的 scope 对象、group、chat_type、chat_id，可选 caption、weeks。使用已授权的真实会话 ID，运行 `python scheduled.py --check` 核对。待识别群会在唯一精确匹配时绑定。禁止提交授权、会话 ID、分享参数和浏览器资料。
4. 在任务计划程序核对已有任务和脚本路径。仅在新机无同名任务且旧机已停止发送时，注册每天北京时间 09:00、当前用户登录时运行、忽略重复实例，使用 pythonw.exe 执行本目录 scheduled.py。不要让两个工作树同时发送。确保工作目录为本脚本目录。部署 Git 文件不会自动注册、重启任务或更新授权。
5. 日志位于 output/ltv-preview/schedule-日期.log，原始导出、图片和核对表在 runs 下，journal 按数据日保留。text、image 均为 ok 才算两项发送成功。pending 先核实对应回执，不直接重发。迁移时保留本机去重记录。
