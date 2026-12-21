# 倍特工作室：新会话入口

此工作区在 Codex 中名为《自动项目》。跨账号 / 新会话接手先读 `projects/auto-project/START_HERE.md`，再按任务读取 `PROJECT_WORKING_RULES.md`、`knowledge/CANONICAL_INDEX.md` 和对应项目资料。聊天标题只用于追溯，不是项目边界。

项目身份及入口优先查 `catalog/project-registry.json` / `catalog/PROJECT_INDEX.md`；维护方式见 `docs/repository-maintenance.md`。生成副本不要手改：修改登记源后运行 `python scripts/repo-maintenance.py build` 和 `check`。构建不自动安装本机技能或发布插件。

- 用户本轮明确要求优先；确认来源、项目身份、金额单位和指标分母后再实现。
- 先区分已上线、历史完成、模拟、待办和资料缺失。旧聊天里声称完成不等于代码仍存在或今天仍运行。
- 小时报生产入口在 `.codex/tools/gravity-report/`，归属 `projects/beite-hourly-report/`。整理资料不启停任务、不推送、不覆盖正式数据库。
- 凭据、浏览器资料和授权文件留在本机，不进仓库；换号按清单重新确认连接权限。
- 全局或项目规则有已确认变更时，更新相应知识文件与交接记录；不要把一次性分析结果提升为永久业务口径。
- 每次输出或修改完整 SQL 时，默认将最终完整版 SQL 写入本地文本文件（如 `output/` 下的 `.sql` 文件）并给出可点击链接，方便用户直接打开全选复制，避免在聊天窗里拉长复制（较长 SQL 无需在聊天中重复贴整段代码，除非用户明确要求）。
- 读取或操作企业微信在线文档/表格（`doc.weixin.qq.com`）时，优先使用本机已安装的 `wecom-cli`（路径位于 `%LOCALAPPDATA%\GravityWeComReport\wecom-cli\`），不要直接打开浏览器让用户扫码登录。
- 从数数科技（`ta-data.feiyu.com`）拉取已有看板的报表数据时，**一律直接在看板页面（`#/panel/panel/...`）内刷新并点击卡片上的导出/下载按钮获取数据，禁止进入具体报表的 SQL 编辑页（`#/tga/ide/...`）**，避免产生 `_temp` 未保存状态、误改报表或丢失看板级筛选器；仅在明确需要新建或修改 SQL 口径时才进入编辑页。

## Agent 协作入口（基础配置 v0.1）

处理游戏数据相关需求时，读取 `agents/README.md`，按其路由选择 `.codex/agents/` 中的专业角色。简单需求直接处理，复杂任务按需委派并独立复核；未提供真实子 Agent 能力时按角色顺序处理，不宣称已并行执行。共享规则以该文件为准，业务口径仍以 Canonical 为准。ChatGPT 项目接入指令见 `agents/CHATGPT.md`。
