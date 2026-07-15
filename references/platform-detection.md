# 平台检测与卷枚举

Skill 启动时**必须先**检测 OS 并列出本机所有可用卷，再动态生成 AskQuestion 选项。禁止硬编码 C:/D:。

## 1. 检测操作系统

| 平台 | 检测命令 | `platform` 值 |
|------|----------|---------------|
| Windows | `$env:OS -eq 'Windows_NT'` 或 `Get-CimInstance Win32_OperatingSystem` | `windows` |
| macOS | `uname -s` → `Darwin` | `macos` |
| Linux | `uname -s` → `Linux` | `linux` |

## 2. 枚举卷（首选脚本）

| 平台 | 命令 |
|------|------|
| Windows | `powershell -File scripts/list-volumes.ps1` |
| macOS / Linux | `bash scripts/list-volumes.sh` |

加 `-Json` / `--json` 可输出 JSON 供 Agent 解析。

## 3. 手动备选命令

### Windows

```powershell
Get-Volume | Where-Object DriveLetter -and DriveType -in 'Fixed','Removable' |
  Select-Object @{N='id';E={"$($_.DriveLetter):"}},
    @{N='mount';E={"$($_.DriveLetter):\"}},
    FileSystemLabel,
    @{N='total_gb';E={[math]::Round($_.Size/1GB,2)}},
    @{N='free_gb';E={[math]::Round($_.SizeRemaining/1GB,2)}},
    @{N='used_pct';E={[math]::Round(100*($_.Size-$_.SizeRemaining)/$_.Size,1)}}
```

### macOS / Linux

```bash
df -h -P
# Linux 可选：lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT,LABEL
# macOS 可选：diskutil list
```

## 4. 卷角色分类

| role | 含义 | 扫描清单 |
|------|------|----------|
| `system` | 系统盘 / 用户主目录所在卷 | Windows → [scan-targets-windows-system.md](scan-targets-windows-system.md)<br>macOS → [scan-targets-macos.md](scan-targets-macos.md)<br>Linux → [scan-targets-linux.md](scan-targets-linux.md) |
| `data` | 其他本地固定/可移动数据卷 | Windows → [scan-targets-windows-data.md](scan-targets-windows-data.md)<br>macOS/Linux → 同平台文件 Top 目录 + 大文件 |

**Windows system 卷**：包含 `$env:USERPROFILE` 的盘符（通常 C:，但不假设）。

**macOS system 卷**：挂载点为 `/` 或包含 `$HOME` 的主要 APFS 卷（常见 `/System/Volumes/Data`）。

**Linux system 卷**：`/` 或独立 `/home` 分区（若存在则两者都标为 system）。

## 5. AskQuestion 动态选项

根据 `list-volumes` 输出构建 `drive` 问题选项：

```
{id} ({free_gb} GB free, {used_pct}% used) — {label}
```

额外选项：

- `全部本地卷`（`allow_multiple` 为 false 时扫所有 Fixed/Removable）
- 若仅 1 个卷：仍展示该卷并确认

**不要**提供机器上不存在的盘符。

## 6. 快速扫描脚本

| 平台 | 命令 |
|------|------|
| Windows | `scripts/scan-volume.ps1 -Mount C`（盘符不含冒号） |
| macOS / Linux | `scripts/scan-volume.sh /mount/point` |

## 7. 不支持的环境

- 网络盘（SMB/NFS）默认**仅报告**，不纳入一键清理
- WSL 内部 Linux 文件系统：在 Windows 宿主上按 Windows 流程；在 WSL 终端内按 Linux 流程
