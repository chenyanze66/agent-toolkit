# 工具索引（RAG 检索入口）

> 检索方式：按「关键词」或「用途」匹配，命中后读对应路径。

## 技能

### unslop —— 去 AI 味的前端设计规范

```
路径    skills/unslop/SKILL.md
用途    重做/审查任何界面：后台、落地页、客户端 UI
关键词  UI 设计、界面丑、AI 味、unslop、配色、字体、间距、排版、dashboard、重设计
附带    references/tokens.md（色板/字号/间距）
        references/signs.md（AI 味清单，逐条排查）
        references/visuals.md、effects.md、cjk.md（中文排版规则）
        examples/dashboard.html（后台改版参考实现）
```

要点速记见 [docs/ui-unslop-要点.md](docs/ui-unslop-要点.md)。

## 脚本

### gta6-monitor —— 服务端状态采集

```
路径    tools/gta6-monitor.ps1
用途    每 30 秒采集 GTA6Box 生产服务器状态，写日志、异常打 ALERT
关键词  监控、健康检查、队列、下载进度、告警
用法    powershell -File tools/gta6-monitor.ps1 -IntervalSec 30
```

### cleanup-cache —— 客户端缓存清理

```
路径    tools/cleanup-cache.ps1
用途    清理半截下载、解压临时目录、旧版本目录，释放磁盘
关键词  缓存、占空间、磁盘满、旧版本、.part、清理
用法    powershell -File tools/cleanup-cache.ps1 -Root D:\GTA6Box -Apply
```
