---
name: disk-space-cleanup
description: >-
  跨平台（Windows / macOS / Linux）磁盘空间扫描与交互式清理：自动枚举本机所有本地卷，
  按风险分级报告，并通过多选让用户选择清理项与操作。
  在用户说「磁盘满了」「空间清理」「C盘/D盘清理」或调用 /disk-space-cleanup 时使用。
  Cross-platform disk cleanup skill: auto-detects local volumes, risk-tiered reports,
  multi-select cleanup workflow. Use for disk space, drive cleanup, or /disk-space-cleanup.
metadata:
  author: Wong-F
  version: "1.1.0"
  repository: https://github.com/Wong-F/Disk-Space-Cleaner
compatibility: >-
  Claude Code：AskUserQuestion + Bash；Cursor：AskQuestion + Shell。
  安装见 install-claude.sh（Claude）或 install.ps1/install.sh（Cursor）。
disable-model-invocation: true
---

# Disk Space Cleanup（磁盘空间清理）

> **Claude Code**：将下文所有 `AskQuestion` 替换为 **AskUserQuestion**（`multiSelect: true/false`）。详见 [references/claude-compat.md](references/claude-compat.md)。

跨平台本地卷空间诊断与交互式清理。**核心流程：检测 OS → 枚举卷 → 分级报告 → 多选确认 → 执行 → 前后对比**。**核心流程：检测 OS → 枚举卷 → 分级报告 → 多选确认 → 执行 → 前后对比**。

## Instructions

### 0. 检测平台并枚举卷（最先执行，不可跳过）

1. 读取 [references/platform-detection.md](references/platform-detection.md)
2. 运行卷枚举脚本：

| 平台 | 命令 |
|------|------|
| Windows | `powershell -File scripts/list-volumes.ps1` |
| macOS / Linux | `bash scripts/list-volumes.sh` |

3. 在对话中简要展示检测到的卷（id、剩余空间、使用率、role）
4. **禁止**假设仅有 C:/D:；AskQuestion 的盘符/挂载点选项必须来自上述输出

### 1. AskQuestion（第一轮）

| 问题 ID | 问题 | 选项来源 | allow_multiple |
|---------|------|----------|----------------|
| `drive` | 要扫描哪个卷？ | 动态：每个卷一行 + `全部本地卷` | false |
| `mode` | 本次目标？ | `仅扫描报告` / `扫描后让我选择再清理` | false |

选项格式示例：`C: (48.4 GB free, 75% used) — Windows` 或 `/Volumes/Data (120 GB free) — APFS`

用户消息已含盘符/挂载点时，仍 AskQuestion 确认，可预选对应项。

### 2. 记录基线

对选中卷记录清理前可用空间（使用 list-volumes 同源命令或 `df` / `Get-Volume`）。

### 3. 执行扫描

按 **platform + role** 选择扫描清单：

| platform | role | 清单 |
|----------|------|------|
| windows | system | [scan-targets-windows-system.md](references/scan-targets-windows-system.md) |
| windows | data | [scan-targets-windows-data.md](references/scan-targets-windows-data.md) |
| macos | * | [scan-targets-macos.md](references/scan-targets-macos.md) |
| linux | * | [scan-targets-linux.md](references/scan-targets-linux.md) |

快速概览：

| 平台 | 命令 |
|------|------|
| Windows | `scripts/scan-volume.ps1 -Mount <Letter>` |
| macOS / Linux | `scripts/scan-volume.sh <mount>` |

**扫描原则：** 并行独立命令；大目录 `block_until_ms` ≥ 120000；跳过无权限路径；>100 MB 纳入报告。

### 4. 输出分级报告

```markdown
## [卷 id] 诊断

| 卷 | 总容量 | 剩余 | 使用率 | 角色 | 状态 |

## 空间分布（Top 目录）

## 可清理项（按风险）
### 🟢 低风险
### 🟡 中风险
### 🔴 高风险

## 推荐顺序
```

风险定义见 [references/cleanup-actions.md](references/cleanup-actions.md)。`mode = 仅扫描报告` 时到此结束。

### 5. AskQuestion（第二轮 — 选择清理项）

仅当 `mode = 扫描后让我选择再清理`。动态生成选项：

```
[🟢/🟡/🔴] 项目名称 (~X.X GB) — 说明
```

- 只列实际存在且 >100 MB 的项
- `allow_multiple: true`
- 含 `暂不操作，只看报告`
- 🟢 合计 >3 GB 时增加 `一键安全清理（所有 🟢 项）`

### 6. AskQuestion（第三轮 — 操作类型）

| 选项 ID | 标签 | 适用 |
|---------|------|------|
| `delete` | 立即删除 | 🟢 缓存、临时文件、已卸载应用残留 |
| `migrate-other` | 迁移到其他本地卷 | Ollama、HF、npm/pip 等 |
| `app-clean` | 应用内清理指引 | 微信/QQ/Steam/Cursor 等 |
| `vacuum` | 压缩/修复数据库 | Cursor state.vscdb |
| `skip` | 跳过 | — |

🔴 项禁止默认 `delete`。`migrate-other` 时 AskQuestion 让用户选**目标卷**（从 list-volumes 的 free 最大项推荐）。

### 7. 执行清理

执行前再记基线。按 OS 章节执行 [cleanup-actions.md](references/cleanup-actions.md)。

| 规则 | 说明 |
|------|------|
| 先停服务 | Ollama / Docker / 相关进程 |
| IDE 数据库 | Cursor/VS Code 清理前完全退出 |
| 不删系统目录 | Windows: Windows/Program Files；Unix: /System, /usr, /bin 等 |
| 游戏/存档 | 须用户确认已卸载 |
| 网络挂载 | 默认仅报告，不自动删 |
| 记录释放量 | 每项前后测量 |

### 8. 输出结果汇总

```markdown
## 清理完成
| 卷 | 清理前剩余 | 清理后剩余 | 释放 |
### 已执行
### 未处理 / 需手动
### 后续建议
```

## Examples

**跨平台标准流程** → list-volumes → AskQuestion → 扫描 → 报告 → 多选 → 执行

**单卷 Windows** → 用户说「D盘满了」→ list-volumes 找到 D: → 预选 D: → data 卷扫描

**macOS** → list-volumes → 选 `/` 或 `/Volumes/SSD` → macOS 清单 + Homebrew/Xcode 缓存

**migrate-other** → 用户选 Ollama → 选目标卷 `/Volumes/Data` → 移动 + 环境变量

## Performance Notes

- list-volumes 与 Top 目录扫描可并行
- Unix 大目录用 `du -sh` 比递归 ls 快
- 全盘 >1GB 文件搜索仅在有需要时执行

## Troubleshooting

| 问题 | 处理 |
|------|------|
| 仅检测到 1 个卷 | 正常（单磁盘 Mac/笔记本）；仍走完整流程 |
| 扫描超时 | 缩至 Top 10 目录 |
| 权限不足 | 跳过并注明；Linux 部分路径需 sudo 仅用于 du |
| Cursor 占用 | 提示完全退出后重试 |
| WSL | Windows 宿主上按 windows 流程 |
