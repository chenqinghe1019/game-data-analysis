#!/usr/bin/env python3
"""Build a read-only TA configuration audit snapshot; never query production.

Run with --input-dir pointing at captured *-native-export.json/*-sidebar.json.
Without --input-dir, rebuild from the archived source files in the repository.
"""
from __future__ import annotations
import argparse
import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

PROJECTS = {41: ("xiafangle", "下方了"), 44: ("wanyue", "弯月勇者"), 51: ("bietuiwodeta", "别推我的塔")}
SECRET_KEY = re.compile(r"^(?:access[_-]?token|refresh[_-]?token|id[_-]?token|token|password|passwd|secret|client[_-]?secret|authorization|cookie|set-cookie|api[_-]?key)$", re.I)
SECRET_TEXT = re.compile(r"(?i)((?:access[_-]?token|refresh[_-]?token|id[_-]?token|password|passwd|client[_-]?secret|authorization|api[_-]?key|token)\s*[=:]\s*)([^\s<>&\"']+)")
BEARER = re.compile(r"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]{12,}")
PRIVATE_KEY = re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----.*?-----END (?:RSA |EC |OPENSSH )?PRIVATE KEY-----", re.S)


def sanitize(value, path="$", redactions=None):
    if redactions is None:
        redactions = []
    if isinstance(value, dict):
        out = {}
        for k, v in value.items():
            loc = f"{path}.{k}"
            if SECRET_KEY.fullmatch(k):
                redactions.append({"path": loc, "reason": "credential field removed"})
            else:
                out[k] = sanitize(v, loc, redactions)
        return out
    if isinstance(value, list):
        return [sanitize(v, f"{path}[{i}]", redactions) for i, v in enumerate(value)]
    if isinstance(value, str):
        # Stringified native configuration is common; inspect its decoded structure too.
        if value.lstrip().startswith(("{", "[")):
            try:
                embedded = json.loads(value)
            except (ValueError, TypeError):
                pass
            else:
                before = len(redactions)
                clean = sanitize(embedded, path + "::<json>", redactions)
                if len(redactions) != before:
                    value = json.dumps(clean, ensure_ascii=False, separators=(",", ":"))
        for pattern in (SECRET_TEXT, BEARER, PRIVATE_KEY):
            value, n = pattern.subn(lambda m: (m.group(1) if pattern is SECRET_TEXT else "") + "[REDACTED]", value)
            if n:
                redactions.append({"path": path, "reason": "credential-like text redacted", "matches": n})
        return value
    return value


def dump(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def block(obj):
    return "```json\n" + json.dumps(obj, ensure_ascii=False, indent=2) + "\n```\n"


def label(text):
    return str(text).replace("|", "\\|").replace("\n", " ").replace("[", "\\[").replace("]", "\\]")


def live(href):
    return "https://ta-data.feiyu.com/" + href if href else None


def project_build(root, input_dir, date, pid, slug, title):
    base = root / "knowledge/projects" / slug / "dashboard-audit" / date
    source = input_dir if input_dir else base / "source"
    native_name = f"{pid}-native-export.json" if input_dir else "native-export.json"
    sidebar_name = f"{pid}-sidebar.json" if input_dir else "sidebar.json"
    raw = json.loads((source / native_name).read_text(encoding="utf-8-sig"))
    side = json.loads((source / sidebar_name).read_text(encoding="utf-8-sig"))
    redactions = []
    data = sanitize(raw, "$.native", redactions)
    sidebar = sanitize(side, "$.sidebar", redactions)
    optional = {}
    for name in ("ui-board-filters", "private-folders"):
        optional_path = source / (f"{pid}-{name}.json" if input_dir else f"{name}.json")
        if optional_path.exists():
            optional[name] = sanitize(json.loads(optional_path.read_text(encoding="utf-8-sig")), f"$.{name}", redactions)
    ui_rows = optional.get("ui-board-filters", [])
    reports = {}
    for r in data["reports"]:
        rid = str(r["reportId"])
        if rid in reports and reports[rid] != r:
            raise ValueError(f"Conflicting duplicate report {pid}/{rid}")
        reports[rid] = r
    # Capture every source container, including empty personal folders and empty spaces.
    spaces = []
    for i, folder in enumerate(data.get("dashboardFolders", [])):
        spaces.append({"kind": "personal_folder", "name": folder.get("folder_name", ""), "source_path": f"$.dashboardFolders[{i}]", "boards": [{"config": b, "source_path": f"$.dashboardFolders[{i}].dashboards[{j}]"} for j, b in enumerate(folder.get("dashboards", []))]})
    for i, space in enumerate(data.get("sharedSpaces", [])):
        entries = []
        for j, child in enumerate(space.get("children", [])):
            if child.get("dashboard"):
                entries.append({"config": child["dashboard"], "source_path": f"$.sharedSpaces[{i}].children[{j}].dashboard"})
        spaces.append({"kind": "project_space", "name": space.get("spaceName", ""), "source_path": f"$.sharedSpaces[{i}]", "native_filter": space.get("filter"), "boards": entries})
    for observed in sidebar.get("projectSpaces", []):
        matches = [s for s in spaces if s["kind"] == "project_space" and s["name"] == observed["name"]]
        if not matches:
            spaces.append({"kind": "project_space", "name": observed["name"], "source_path": None, "boards": [], "sidebar_only": True, "space_dom_id": observed.get("spaceDomId")})
        elif len(matches) == 1:
            matches[0]["space_dom_id"] = observed.get("spaceDomId")
    native_names = Counter(b["config"].get("dashbord_name", "") for s in spaces for b in s["boards"])
    uses = defaultdict(list)
    boards = []
    for si, space in enumerate(spaces):
        for bi, entry in enumerate(space["boards"]):
            cfg = entry["config"]
            name = cfg.get("dashbord_name", "")
            candidates = []
            basis = "unresolved"
            if space["kind"] == "project_space":
                candidates = [b for s in sidebar.get("projectSpaces", []) if s["name"] == space["name"] for b in s.get("boards", []) if b["name"] == name]
                if candidates:
                    basis = "observed sidebar exact space and name"
            else:
                candidates = [b for b in sidebar.get("allVisibleBoards", []) if b["name"] == name]
                if native_names[name] == 1:
                    basis = "observed sidebar unique name for personal container"
                else:
                    candidates = []
            hrefs = sorted(set(c.get("href") for c in candidates if c.get("href")))
            href = hrefs[0] if len(hrefs) == 1 else None
            if not href:
                basis = "unresolved or ambiguous; no board ID inferred"
            observed_urls = sorted(set(row["url"] for row in ui_rows if row.get("href") == href and row.get("name") == name and row.get("url"))) if href else []
            board_url = observed_urls[0] if len(observed_urls) == 1 else live(href)
            url_basis = "observed URL after UI click; exact sidebar href and name" if len(observed_urls) == 1 else "sidebar href only; final navigation URL not observed"
            report_ids = [str(m["report_id"]) for m in cfg.get("reportMappings", []) if "report_id" in m]
            board = {"key": f"space-{si + 1}-board-{bi + 1}", "name": name, "space": space["name"], "space_kind": space["kind"], "href": href, "url": board_url, "live_url_basis": url_basis, "id_mapping_basis": basis, "observed_candidates": candidates, "source_path": entry["source_path"], "report_ids": report_ids, "config": cfg}
            boards.append(board)
            entry.update({k: board[k] for k in ("key", "name", "href", "url", "live_url_basis", "id_mapping_basis", "report_ids")})
            del entry["config"]
            for rid in report_ids:
                uses[rid].append({k: board[k] for k in ("key", "name", "space", "space_kind", "href", "url", "live_url_basis")})
    missing = sorted(set(uses) - set(reports))
    if missing:
        raise ValueError(f"Missing report definitions {pid}: {missing}")
    inventory_reports = []
    for rid in sorted(reports, key=int):
        r = reports[rid]
        q = r.get("openQuery", {})
        events = q.get("events")
        is_sql = isinstance(events, dict) and isinstance(events.get("sql"), str)
        sql = events["sql"] if is_sql else None
        tables = sorted(set(re.findall(r'(?i)\b(?:[a-z_][\w]*\.)?v_(?:event|user)_\d+\b', sql or "")))
        macros = sorted(set(re.findall(r"\$\{[^}]+\}", sql or "")))
        item = {"id": int(rid), "name": r.get("reportName", ""), "model": r.get("reportModelDesc"), "config": f"reports/{rid}.json", "page": f"reports/{rid}.md", "sql": f"sql/{rid}.sql" if is_sql else None, "table_references": tables, "sql_macros": macros, "uses": uses[rid], "source_path": f"$.reports[reportId={rid}]"}
        inventory_reports.append(item)
        dump(base / item["config"], r)
        if is_sql:
            (base / "sql").mkdir(parents=True, exist_ok=True)
            with (base / item["sql"]).open("w", encoding="utf-8", newline="") as f:
                f.write(sql)
        lines = [f"# {pid}/{rid} {r.get('reportName', '')}\n", f"模型：`{r.get('reportModelDesc')}`；状态：仅配置核查，未执行复算。\n", f"[完整原生配置]({rid}.json) · [项目清单](../README.md) · [源导出](../source/native-export.json)\n", "## 引用入口\n"]
        for u in uses[rid]:
            target = u["url"]
            name_link = f"[{u['name']}]({target})" if target else u["name"] + "（ID未确定）"
            lines.append(f"- {u['space']} / {name_link}\n")
        if not uses[rid]:
            lines.append("- 原生导出含定义，未在已导出看板映射找到引用。\n")
        if r.get("reportDesc"):
            lines += ["\n## 源报表描述（配置文字，非业务确认）\n", block(r["reportDesc"])]
        if is_sql:
            lines += [f"\n## SQL\n\n[完整 Trino SQL](../sql/{rid}.sql)；未渲染数数参数，未执行。\n", "引用表候选（静态提取）：" + ("、".join(f"`{t}`" for t in tables) or "未匹配") + "。\n", "参数宏：" + ("、".join(f"`{m}`" for m in macros) or "无") + "。\n", "\n### sqlVoParams\n", block(events.get("sqlVoParams")), "### eventView（含 sqlViewParams）\n", block(q.get("eventView"))]
        else:
            lines += ["\n## 原生分析事件与指标\n\n事件列表保留每项type、analysis/customEvent、quota、quotaEntities、filters/customFilters、metric依赖等，按实际配置解释，不能仅凭标题确定口径。\n", block(events), "\n## eventView：过滤、分组、日期与统计主体\n", block(q.get("eventView"))]
        remaining = {k: v for k, v in q.items() if k not in ("events", "eventView")}
        lines += ["\n## 其他 openQuery 配置\n", block(remaining), "\n## 图表配置\n", "完整JSON链接保留graph及openQuery.visualView原值（如源配置未提供则为未采到，不能推断默认图形）。\n", block({"graph_present": "graph" in r, "graph": r.get("graph"), "visualView": q.get("visualView")}), "\n## 审计边界\n\n空间过滤、看板全局默认、分群/虚拟属性定义、权限及实际查询结果不保证完整包含在该导出。历史绝对日期、配置描述和看板名称均不是已确认业务规则；参见同目录INTERPRETATION及后续依赖核查。\n"]
        (base / item["page"]).write_text("\n".join(lines), encoding="utf-8")
    dump(base / "source/native-export.json", data)
    dump(base / "source/sidebar.json", sidebar)
    for name, contents in optional.items():
        dump(base / f"source/{name}.json", contents)
    dump(base / "source/dashboard-configurations.json", boards)
    dump(base / "source/redactions.json", {"removed_or_redacted": redactions, "count": len(redactions), "policy": "Credential-like keys and text scanned recursively, including notes and embedded JSON. Values are never recorded in this log."})
    inv = {"project_id": pid, "project": title, "audit_date": date, "status": "configuration_review_only_not_recomputed", "counts": {"reports": len(reports), "sql": sum(x["sql"] is not None for x in inventory_reports), "models": dict(Counter(x["model"] for x in inventory_reports)), "spaces_and_personal_containers": len(spaces), "boards": len(boards), "unresolved_board_ids": sum(b["href"] is None for b in boards), "source_notes": len(data.get("notes", [])), "ui_observed_urls": sum(b["live_url_basis"].startswith("observed") for b in boards), "redactions": len(redactions)}, "spaces": spaces, "reports": inventory_reports}
    dump(base / "inventory.json", inv)
    md = [f"# {title}（数数 {pid}）看板配置归档 · {date}\n", "**仅配置核查，未执行SQL复算，也未修改线上。** 已保留原生空间filter，UI默认与部分依赖需补充；标签、虚拟属性、公共指标定义和权限以独立采证为准。\n", f"唯一报表 {len(reports)} 份，其中SQL {inv['counts']['sql']} 份；模型统计：`{inv['counts']['models']}`。\n", "[统计逻辑解读](INTERPRETATION.md) · [筛选补充](FILTERS.md) · [依赖核查](DEPENDENCIES.md) · [机器清单](inventory.json) · [原生导出（含notes）](source/native-export.json) · [侧栏实见证据](source/sidebar.json) · [完整看板配置](source/dashboard-configurations.json) · [敏感内容扫描记录](source/redactions.json)\n", "## 空间 → 看板 → 报表\n"]
    for name in optional:
        md += [f"[{'点击后URL与UI默认筛选证据' if name == 'ui-board-filters' else '个人文件夹实见证据'}](source/{name}.json)\n"]
    for space in spaces:
        md += [f"### {space['name']}（{'项目空间' if space['kind'] == 'project_space' else '个人容器'}）\n"]
        if not space["boards"]:
            md += ["未采到看板映射；保留此空间/容器，空侧栏不等同于权限充分或空间真实无内容。\n"]
        for board in space["boards"]:
            name = f"[{board['name']}]({board['url']})" if board["url"] else board["name"] + "（看板ID未确定）"
            md += [f"- **{name}**\n"]
            for rid in board["report_ids"]:
                md += [f"  - [{rid} {reports[rid].get('reportName', '')}](reports/{rid}.md)\n"]
    md += ["\n## 全部唯一报告索引\n", "| ID | 名称 | 模型 | 原生配置 | SQL |\n|---|---|---|---|---|\n"]
    for item in inventory_reports:
        sql_link = f"[SQL]({item['sql']})" if item["sql"] else "—"
        md += [f"|[{item['id']}]({item['page']})|{label(item['name'])}|{item['model']}|[JSON]({item['config']})|{sql_link}|\n"]
    md += ["\n## 重建与边界\n", "本目录是可重建的仓库知识快照，不是生产入口。脚本只读采集文件并生成归档，不登录数数、不启停小时报、不推送消息。看板ID仅用侧栏实见href结合空间/名称匹配，歧义保留未确定；线上链接优先用相同href和名称对应的真实点击后URL，未采到时保留侧栏href，不推测路由后缀。原生导出中的ID或notes不得替代该映射。\n", "在仓库根目录执行：\n\n```powershell\npython scripts/build-ta-dashboard-audit.py\n# 从本机新采集文件重建本次快照：\npython scripts/build-ta-dashboard-audit.py --input-dir <采集目录>\n```\n", "凭据式字段如被发现会删除/脱敏，具体路径记于source/redactions.json；无删除时记录0。全部配置包括notes保留，说明文字仅作历史配置证据。SQL参数保持原样；本次未将历史日期或未执行查询标为验证通过。\n"]
    (base / "README.md").write_text("\n".join(md), encoding="utf-8")
    return inv["counts"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input-dir", type=Path)
    parser.add_argument("--date", default="2026-11-30")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    results = {pid: project_build(root, args.input_dir, args.date, pid, slug, name) for pid, (slug, name) in PROJECTS.items()}
    print(json.dumps(results, ensure_ascii=False, indent=2))
    if args.date == "2026-11-30":
        assert sum(r["reports"] for r in results.values()) == 344, "Snapshot coverage changed"
        assert sum(r["sql"] for r in results.values()) == 244, "SQL coverage changed"


if __name__ == "__main__":
    main()
