# 清理操作参考

按当前 OS 选用对应章节。迁移操作统一称 **migrate-other**（迁移到空间更大的另一本地卷，不限 D 盘）。

## 风险等级

| 等级 | 含义 | 默认操作 |
|------|------|----------|
| 🟢 低风险 | 缓存/临时文件，删后自动重建 | 可直接删除 |
| 🟡 中风险 | 用户数据/环境，需确认不再需要 | 删除前 AskQuestion 确认 |
| 🔴 高风险 | 应用数据/模型，误删影响使用 | 迁移或应用内清理，禁止直接删整个目录 |

---

## Windows

### 🟢 安全删除

#### NVIDIA DXCache
```powershell
Remove-Item "$env:LOCALAPPDATA\NVIDIA\DXCache\*" -Recurse -Force -EA SilentlyContinue
```

#### npm 缓存
```powershell
npm cache clean --force
```

#### pip 缓存
```powershell
pip cache purge
```

#### 临时文件
```powershell
$sysRoot = (Split-Path $env:USERPROFILE -Qualifier) + '\'
Remove-Item "$env:TEMP\*" -Recurse -Force -EA SilentlyContinue
Remove-Item "$sysRoot\Windows\Temp\*" -Recurse -Force -EA SilentlyContinue
```

#### Cursor 备份
```powershell
Remove-Item "$env:APPDATA\Cursor\User\globalStorage\state.vscdb.backup" -Force -EA SilentlyContinue
```

#### Playwright / codex-runtimes / SquirrelTemp
```powershell
Remove-Item "$env:LOCALAPPDATA\ms-playwright" -Recurse -Force -EA SilentlyContinue
Remove-Item "$env:USERPROFILE\.cache\codex-runtimes" -Recurse -Force -EA SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\SquirrelTemp" -Recurse -Force -EA SilentlyContinue
```

#### 数据卷回收站（`<Letter>` 为盘符）
```powershell
Clear-RecycleBin -DriveLetter <Letter> -Force
```

#### 未完成 Chrome 下载 / DeliveryOptimization
```powershell
Remove-Item "<DataRoot>\Downloads\*.crdownload" -Force -EA SilentlyContinue
Remove-Item "<DataRoot>\DeliveryOptimization\*" -Recurse -Force -EA SilentlyContinue
```

### 🟡 中风险 — 删除前确认

### 已卸载游戏残留（LocalLow）
```powershell
# 示例：用户确认已卸载
Remove-Item "$env:LOCALAPPDATA\Low\<game_vendor>" -Recurse -Force
```

### Conda 环境
```powershell
conda env remove -n <env_name>
# 或直接 Remove-Item "D:\conda_envs\<env>" -Recurse -Force
```

### WSL 发行版
```powershell
wsl --unregister <DistroName>
# 然后删除 .vhdx 文件
```

### HuggingFace 模型
```powershell
Remove-Item "D:\huggingface\hub\models--<org>--<model>" -Recurse -Force
```

### 大文件夹（视频/素材/课程）
```powershell
Remove-Item "<用户确认的路径>" -Recurse -Force
```

---

### 🔴 高风险 — 迁移（migrate-other）

#### Ollama → 其他本地卷
```powershell
Get-Process ollama* -EA SilentlyContinue | Stop-Process -Force
$dest = "<OtherVolume>\OllamaModels"   # 用户选择的目标卷
New-Item -ItemType Directory -Path $dest -Force
Move-Item "$env:USERPROFILE\.ollama\models\*" $dest -Force
cmd /c mklink /J "$env:USERPROFILE\.ollama\models" $dest
[Environment]::SetEnvironmentVariable("OLLAMA_MODELS", $dest, "User")
```

#### npm / pip / HuggingFace 迁到其他卷
```powershell
npm config set cache "<OtherVolume>\dev-cache\npm"
pip config set global.cache-dir "<OtherVolume>\dev-cache\pip"
[Environment]::SetEnvironmentVariable("HF_HOME", "<OtherVolume>\huggingface", "User")
```

---

## 🔴 高风险 — 应用内清理（只给指引，不自动删）

| 应用 | 操作 |
|------|------|
| 微信 | 设置 → 通用设置 → 存储空间 → 清理缓存 |
| QQ | 设置 → 存储管理 → 清理 |
| 飞书 | 设置 → 通用 → 存储 → 清理缓存 |
| Steam | 设置 → 下载 → 清除下载缓存；卸载不玩的游戏 |
| Cursor state.vscdb | 完全退出 Cursor → 删 backup → sqlite3 VACUUM 或重置 |

### Cursor 数据库 VACUUM（可选）
```powershell
# 需 sqlite3；Cursor 必须已退出
sqlite3 "$env:APPDATA\Cursor\User\globalStorage\state.vscdb" "VACUUM;"
```

---

## 一键安全清理组合

当以下 🟢 项合计 >3 GB 时，可合并为「一键安全清理」：

1. NVIDIA DXCache
2. npm 缓存
3. Cursor state.vscdb.backup
4. 临时文件（TEMP + Windows\Temp）
5. codex-runtimes / SquirrelTemp / ms-playwright（若存在且 >100 MB）
6. 各数据卷：回收站 + .crdownload + DeliveryOptimization

执行顺序：先缓存类 → 再临时文件 → 最后报告释放总量。

---

## macOS

### 🟢 安全删除
```bash
rm -rf ~/Library/Caches/*          # 谨慎：会清所有应用缓存
brew cleanup -s 2>/dev/null
npm cache clean --force
pip cache purge
rm -rf ~/.Trash/*
rm -rf ~/Library/Developer/Xcode/DerivedData/*
```

### 🟡 / 🔴
- Xcode Archives、iOS DeviceSupport：确认后删除
- Ollama `~/.ollama`：migrate-other 至 `/Volumes/<Disk>/OllamaModels` + 环境变量 `OLLAMA_MODELS`
- Cursor `state.vscdb`：退出 Cursor 后 VACUUM 或重置

---

## Linux

### 🟢 安全删除
```bash
rm -rf ~/.cache/*                  # 或按子目录选择性删除
npm cache clean --force
pip cache purge
sudo apt clean                     # Debian/Ubuntu
sudo journalctl --vacuum-time=7d   # 可选，需确认
rm -rf ~/.local/share/Trash/*
```

### 🟡 / 🔴
- `/var/lib/docker`：`docker system prune -a`（需确认）
- Conda 环境：`conda env remove -n <name>`
- Ollama：migrate-other 至 `/mnt/<disk>/OllamaModels` 或 `/media/$USER/<disk>/OllamaModels`
