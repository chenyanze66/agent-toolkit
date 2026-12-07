# AGENTS.md —— 给任何 agent 的强制指令

> 你（无论哪个模型、哪个会话）只要访问本仓库，就必须遵守以下规则。违反的提交视为无效。

## 第一步（不可跳过）

1. 读 [`RULES.md`](RULES.md) —— 存放与使用规则
2. 读 [`INDEX.md`](INDEX.md) —— 唯一检索入口（自动生成，禁止手改）
3. 需要机器可读时读 [`INDEX.json`](INDEX.json)

## 使用既有工具

```
1. 在 INDEX.md / INDEX.json 里按关键词匹配（先精确，再同义词）
2. 打开条目里的 entry 文件
3. 脚本类先跑 -DryRun 或 -WhatIf，确认输出再真正执行
4. 涉及生产环境：先隔离目录或调试环境验证
5. 不修改工具内容就不要 commit；要改就就地改，不另存副本
```

## 新增或修改条目

```
1. 放对目录：skills/<id>/、tools/<platform>/<id>/、docs/<id>.md
2. 文件头必须是 YAML 元数据，字段见 RULES.md 第三节（id/kind/title/purpose/keywords/entry/status/updated）
3. id 用 kebab-case 且与目录或文件名一致
4. 路径只允许 ASCII，不允许空格与中文
5. 跑 tools/meta/build-index.ps1 重新生成索引（它会同时写 INDEX.md 和 INDEX.json）
6. 跑 tools/meta/validate.ps1，必须 exit 0
7. 同一功能不允许两份实现；新工具上线要废弃旧的（status: deprecated + 移到 archive/）
```

## 禁止事项

```
× 手改 INDEX.md / INDEX.json（下次生成会被覆盖，且校验会失败）
× 提交任何 token、密码、私钥（含 .secrets/）
× 删除历史文件（只允许移到 archive/）
× 写没有元数据的文件
× 用中文或空格做路径
× 脚本没有 DryRun 就执行破坏性操作
```

## 校验

```powershell
powershell -File tools/meta/validate.ps1
```

失败会列出具体文件和原因，必须修复后再提交。
