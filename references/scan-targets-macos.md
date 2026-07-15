# macOS 扫描清单

适用于 system 卷及用户数据卷。主目录 `$HOME`，系统缓存见下表。

## 1. 卷与挂载点

先运行 `bash scripts/list-volumes.sh`。常见挂载：

- `/` 或 `/System/Volumes/Data` — 系统与用户数据
- `/Volumes/<Name>` — 外置或第二块磁盘

## 2. 顶层 / 用户目录

```bash
du -sh "$HOME"/* 2>/dev/null | sort -hr | head -20
du -sh /Users/* 2>/dev/null | sort -hr | head -10   # 若扫系统卷
```

## 3. 已知缓存与大户

| 检查项 | 路径 | 默认风险 |
|--------|------|----------|
| 用户缓存 | `~/Library/Caches` | 🟢 |
| 日志 | `~/Library/Logs` | 🟢 |
| Xcode DerivedData | `~/Library/Developer/Xcode/DerivedData` | 🟢 |
| Xcode Archives | `~/Library/Developer/Xcode/Archives` | 🟡 |
| iOS 设备支持 | `~/Library/Developer/Xcode/iOS DeviceSupport` | 🟡 |
| Homebrew 缓存 | `$(brew --cache)` 或 `/opt/homebrew/var/homebrew/cache` | 🟢 |
| npm 缓存 | `~/.npm` | 🟢 |
| pip 缓存 | `~/Library/Caches/pip` | 🟢 |
| Docker | `~/Library/Containers/com.docker.docker` | 🟡 |
| Ollama 模型 | `~/.ollama` | 🔴 |
| Cursor 数据库 | `~/Library/Application Support/Cursor/User/globalStorage/state.vscdb` | 🔴 |
| Claude 数据 | `~/Library/Application Support/Claude` | 🟡 |
| 废纸篓 | `~/.Trash` | 🟢 |
| Steam | `~/Library/Application Support/Steam` | 🟡 |

## 4. 系统级（仅报告，谨慎清理）

```bash
du -sh /private/var/folders/* 2>/dev/null | sort -hr | head -5
tmutil listlocalsnapshots / 2>/dev/null   # Time Machine 本地快照
```

## 5. 数据卷（/Volumes/*）

对 `/Volumes/<Name>` 执行顶层 `du -sh *`，逻辑同 Windows 数据卷：Top 目录分解 + 可选 >1GB 大文件。

## 6. 清理命令参考

见 [cleanup-actions.md](cleanup-actions.md) macOS 章节。
