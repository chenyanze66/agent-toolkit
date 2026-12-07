# agent-toolkit

Agent 的复用工具库。**任何 agent 先读 [AGENTS.md](AGENTS.md)**（存放与使用规则），再查 [INDEX.md](INDEX.md)（自动生成的检索入口）。

```
skills/<id>/            可加载技能
tools/<platform>/<id>/  可运行脚本
docs/<id>.md            规范与要点
archive/                已废弃（只移不删）
```

索引由 `tools/meta/build-index.ps1` 从文件头 YAML 元数据生成，**不要手改 INDEX.md**。
