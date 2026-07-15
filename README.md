# Disk Space Cleaner

[English](#english) · [中文](#中文)

Cross-platform disk cleanup skill for **Cursor Agent** and **Claude Code** on **Windows, macOS, and Linux**. Auto-detects all local volumes — no hardcoded C:/D:.

---

## 中文

### 功能

- **自动枚举**本机所有本地卷（Windows 盘符 / macOS·Linux 挂载点）
- 按 **🟢 / 🟡 / 🔴** 风险分级报告
- **AskQuestion 多选**：选卷 → 选清理项 → 选操作类型
- 支持 **一键安全清理**、**migrate-other**（迁移到任意空闲更大的本地卷）
- 清理前后空间对比

### 环境要求

| 平台 | 要求 |
|------|------|
| Windows | PowerShell 5.1+，Cursor Agent |
| macOS | bash，`df`/`du`，Cursor Agent |
| Linux | bash，`df`/`du`，Cursor Agent |

### 安装

**Cursor：**

| OS | 命令 |
|----|------|
| Windows | `powershell -ExecutionPolicy Bypass -File .\install.ps1` |
| macOS / Linux | `bash install.sh`（覆盖：`--force`） |

安装目标：`~/.cursor/skills/disk-space-cleanup/`

**Claude Code：**

```bash
git clone https://github.com/Wong-F/Disk-Space-Cleaner.git
cd Disk-Space-Cleaner
bash install-claude.sh    # 安装到 ~/.claude/skills/（覆盖：--force）
```

Claude Code 中将 `AskQuestion` 替换为 `AskUserQuestion`，详见 `references/claude-compat.md`。

### 使用

```
/disk-space-cleanup
```

Agent 会先 **list-volumes** 列出本机所有卷，再让你多选。

### 一键安装 Prompt（Cursor · 中文）

```
请从 https://github.com/Wong-F/Disk-Space-Cleaner.git 克隆仓库，根据当前 OS 运行 install.ps1（Windows）或 install.sh（macOS/Linux），将 skill 安装到 ~/.cursor/skills/disk-space-cleanup/。安装后运行 list-volumes 脚本验证，并说明如何用 /disk-space-cleanup 调用。
```

### 一键安装 Prompt（Claude Code · 中文）

```
请从 https://github.com/Wong-F/Disk-Space-Cleaner.git 克隆仓库，运行 install-claude.sh 安装到 ~/.claude/skills/disk-space-cleanup/，并说明 Claude Code 中用 AskUserQuestion 替代 AskQuestion。
```

### 仓库结构

```
Disk-Space-Cleaner/
├── SKILL.md
├── README.md
├── install.ps1 / install.sh / install-claude.sh
├── references/
│   ├── platform-detection.md
│   ├── claude-compat.md
│   ├── scan-targets-windows-system.md
│   ├── scan-targets-windows-data.md
│   ├── scan-targets-macos.md
│   ├── scan-targets-linux.md
│   └── cleanup-actions.md
└── scripts/
    ├── list-volumes.ps1 / list-volumes.sh
    ├── scan-volume.ps1 / scan-volume.sh
    └── scan-drive.ps1          # 兼容旧参数
```

### 许可证

[MIT](LICENSE)

---

## English

### Features

- **Auto-detect** all local volumes (drive letters or mount points)
- Risk-tiered reports: **🟢 low / 🟡 medium / 🔴 high**
- **AskQuestion** / **AskUserQuestion** multi-select workflow (Cursor / Claude Code)
- **One-click safe cleanup** and **migrate-other** (move data to any larger local volume)
- Before/after space summary

### Requirements

Windows + PowerShell, or macOS/Linux + bash, plus Cursor Agent or Claude Code with shell access.

### Installation

**Cursor:**

| OS | Command |
|----|---------|
| Windows | `powershell -ExecutionPolicy Bypass -File .\install.ps1` |
| macOS / Linux | `bash install.sh` (overwrite: `--force`) |

Install target: `~/.cursor/skills/disk-space-cleanup/`

**Claude Code:**

```bash
git clone https://github.com/Wong-F/Disk-Space-Cleaner.git
cd Disk-Space-Cleaner
bash install-claude.sh    # ~/.claude/skills/ (overwrite: --force)
```

See `references/claude-compat.md` for AskUserQuestion mapping.

### Usage

```
/disk-space-cleanup
```

The agent runs **list-volumes** first, then lets you pick volumes and cleanup items.

### One-click install prompt (Cursor · English)

```
Clone https://github.com/Wong-F/Disk-Space-Cleaner.git, run install.ps1 on Windows or install.sh on macOS/Linux to install into ~/.cursor/skills/disk-space-cleanup/, verify with list-volumes, and explain how to invoke /disk-space-cleanup.
```

### One-click install prompt (Claude Code · English)

```
Clone https://github.com/Wong-F/Disk-Space-Cleaner.git, run install-claude.sh to install into ~/.claude/skills/disk-space-cleanup/, and note AskUserQuestion replaces AskQuestion in Claude Code.
```

### License

[MIT](LICENSE)
