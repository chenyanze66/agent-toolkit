# 工具箱规则（存放与使用）

> 目的：任何工具在任何时候都能被 30 秒内找到、看懂、安全使用。

## 一、目录结构（固定，不再增加层级）

```
skills/<id>/          可直接加载的技能（必须有 SKILL.md）
tools/<platform>/<id>/ 可运行脚本（windows / linux / any）
docs/<id>.md          规范、要点、复盘
templates/<id>/       模板（报告、配置、脚手架）
archive/              已废弃（只移不删）
INDEX.md              自动生成，唯一检索入口
RULES.md              本文件
```

## 二、命名规则

```
id            kebab-case，全小写，2-4 个词，全局唯一
             ✔ unslop  grid-nav  cleanup-cache
             ✘ UI规范  tool1  Unslop
目录/文件名  只用 ASCII，不允许空格与中文
中文只能出现在文件内容里，不能出现在路径里
```

## 三、每个条目必须带元数据（YAML 头）

```yaml
---
id: cleanup-cache            # 唯一 id，等于目录名
kind: tool                   # skill | tool | doc | template
title: 清理客户端缓存         # 一句话，不超过 20 字
keywords: [缓存, 占空间, 磁盘满, 清理]   # 检索用，至少 3 个
platform: windows            # windows | linux | any
entry: cleanup-cache.ps1     # 入口文件
status: verified             # draft | verified | deprecated
updated: 2026-12-08
---
```

规则：

1. **keywords 必须有同义词**：用户不会用你文档里的词去搜
2. **entry 指向真实入口**，不能指向 README
3. **status=deprecated 的必须移到 archive/**，INDEX 里保留一行指向新工具

## 四、索引规则（INDEX.md 由脚本生成，禁止手改）

```
生成     tools/meta/build-index.ps1
触发     提交前跑一次；CI 里校验是否有 diff
排序     kind → id
每行     id | 标题 | 用途一句话 | 关键词 | 路径
```

为什么禁止手改：手改必然和文件不一致，检索就会指向不存在的路径。

## 五、使用规则（检索协议）

```
1. 读 INDEX.md，按关键词匹配（先精确，再同义）
2. 命中后打开 entry 指向的文件
3. 脚本类：先看 -DryRun / -WhatIf 是否支持，先空跑
4. 涉及生产：先在一个隔离目录或调试环境验证
5. 用完如有改进，就地更新并 commit，不另存副本
```

## 六、安全与质量底线

```
1. 脚本必须支持 DryRun，默认不破坏数据
2. 禁止硬编码 token/密码；敏感值走环境变量或 .secrets（.gitignore）
3. 删除类操作必须先打印目标路径，要求显式 -Apply 或 -Confirm
4. 每个工具至少自己跑通一次，status 才能写 verified
5. 同一功能不允许两个工具并存；合并或废弃旧的
```

## 七、生命周期

```
新增   draft → 自测通过 → verified
修改   更新 updated 日期，在文件末尾「变更记录」加一行
废弃   status: deprecated → 移到 archive/ → INDEX 保留一行指新入口
删除   永不删除，只归档（避免历史引用断链）
```

## 八、提交前检查（30 秒）

```
[ ] 元数据齐全（id/kind/title/keywords/entry/status/updated）
[ ] 文件在正确目录，路径全 ASCII
[ ] 索引已重新生成：tools/meta/build-index.ps1
[ ] 脚本跑过一次（或在文件里注明未验证原因）
[ ] 不含任何密钥
```

## 九、启用提交前校验（每台机器装一次）

```bash
git config core.hooksPath .githooks
```

之后每次 `git commit` 都会先跑 `tools/meta/validate.ps1`，校验不过直接拒绝提交。
这只影响本机；别的机器克隆后同样执行上面一条即可启用。
