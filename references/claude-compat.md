# Claude Code 兼容说明

本分支在 `main` 基础上适配 [Claude Code](https://docs.anthropic.com/en/docs/claude-code) Skills。

## 与 Cursor 的差异

| 能力 | Cursor | Claude Code |
|------|--------|-------------|
| 多选交互 | `AskQuestion` | `AskUserQuestion` |
| Skill 目录 | `~/.cursor/skills/` | `~/.claude/skills/` |
| Shell | Shell 工具 | Bash / 终端工具 |
| 显式调用 | `/disk-space-cleanup` | `/disk-space-cleanup` 或自然语言 |

## Agent 指令

在 Claude Code 中执行本 skill 时：

1. 用 **AskUserQuestion** 替代 SKILL 中所有 `AskQuestion`（参数结构相同：`question`, `options`, `multiSelect`）
2. 卷枚举与扫描命令与 `main` 相同
3. 无 AskUserQuestion 时，以文字列表请用户回复选项编号

## 安装

```bash
git clone -b claude git@github.com:Wong-F/Disk-Space-Cleaner.git
cd Disk-Space-Cleaner
bash install-claude.sh
# 覆盖：bash install-claude.sh --force
```

目标：`~/.claude/skills/disk-space-cleanup/`

## 与 main 同步

功能更新优先合入 `main`，再 rebase/merge 到 `claude`，仅保留安装路径与 AskUserQuestion 差异。
