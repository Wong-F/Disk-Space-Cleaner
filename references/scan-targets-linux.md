# Linux 扫描清单

适用于 system 卷（`/`、`/home`）及额外挂载的数据盘。

## 1. 卷与挂载点

```bash
bash scripts/list-volumes.sh
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT,LABEL
```

## 2. 顶层 / 用户目录

```bash
du -sh "$HOME"/* 2>/dev/null | sort -hr | head -20
sudo du -sh /var /usr /opt /home 2>/dev/null | sort -hr   # 系统卷概览（需权限处跳过）
```

## 3. 已知缓存与大户

| 检查项 | 路径 | 默认风险 |
|--------|------|----------|
| 用户缓存 | `~/.cache` | 🟢 |
| 临时文件 | `/tmp`, `$XDG_RUNTIME_DIR` | 🟢 |
| npm 缓存 | `~/.npm` | 🟢 |
| pip 缓存 | `~/.cache/pip` | 🟢 |
| apt 缓存 | `/var/cache/apt/archives` | 🟢 |
| snap 旧版本 | `/var/lib/snapd/cache` | 🟡 |
| Docker | `/var/lib/docker` | 🟡 |
| Conda | `~/miniconda3`, `~/anaconda3`, `~/.conda` | 🟡 |
| Ollama | `~/.ollama` | 🔴 |
| HuggingFace | `~/.cache/huggingface` | 🟡 |
| Cursor | `~/.config/Cursor/User/globalStorage/state.vscdb` | 🔴 |
| 废纸篓 | `~/.local/share/Trash` | 🟢 |
| Steam | `~/.steam`, `~/.local/share/Steam` | 🟡 |

## 4. 系统级（仅报告）

```bash
journalctl --disk-usage 2>/dev/null
docker system df 2>/dev/null
df -h / /home
```

## 5. 额外数据挂载点

对 `/mnt/*`、`/media/$USER/*` 等执行顶层 `du -sh *`。

## 6. 清理命令参考

见 [cleanup-actions.md](cleanup-actions.md) Linux 章节。
