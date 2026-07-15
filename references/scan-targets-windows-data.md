# Windows 数据卷扫描清单

适用于 **role=data** 的非系统本地卷（如 D:、E:）。将 `$dataRoot` 设为该卷根路径（如 `D:\`）。

```powershell
# 示例：用户选择了 D:
$dataRoot = 'D:\'
```

## 1. 顶层分布

```powershell
Get-ChildItem $dataRoot -Force -EA SilentlyContinue | ForEach-Object {
  $s = if ($_.PSIsContainer) {
    (Get-ChildItem $_.FullName -Recurse -File -Force -EA SilentlyContinue | Measure-Object Length -Sum).Sum
  } else { $_.Length }
  [PSCustomObject]@{Name=$_.Name; Path=$_.FullName; SizeGB=[math]::Round($s/1GB,2)}
} | Sort-Object SizeGB -Descending
```

## 2. 常见大目录（逐项检查是否存在）

| 检查项 | 典型路径（相对 `$dataRoot`） | 默认风险 |
|--------|------------------------------|----------|
| 回收站 | `$RECYCLE.BIN` | 🟢 |
| 桌面/个人文件 | `Desktop` | 🟡 |
| 下载 | `Downloads` | 🟡 |
| 未完成下载 | `Downloads\*.crdownload` | 🟢 |
| Windows 更新缓存 | `DeliveryOptimization` | 🟢 |
| pip 缓存 | `dev-cache\pip` | 🟢 |
| Conda 环境 | `conda_envs` | 🟡 |
| HuggingFace | `huggingface` | 🟡 |
| Steam | `Steam` | 🟡 |
| 微信备份 | `xwechat_files\Backup` | 🟡 |
| WSL | `WSL` 或 `*.vhdx` | 🟡 |
| AI 工具 | `ComfyUI` 等 | 🟡 |

路径均写为 `Join-Path $dataRoot '子目录'` 形式，**不要写死 D:\**。

## 3. 深入扫描

对 Top 5 目录（通常 >10 GB）做子目录分解。

## 4. 大文件搜索（可选，较慢）

```powershell
Get-ChildItem $dataRoot -Recurse -File -Force -EA SilentlyContinue |
  Where-Object { $_.Length -gt 1GB } |
  Sort-Object Length -Descending |
  Select-Object -First 30 @{N='SizeGB';E={[math]::Round($_.Length/1GB,2)}}, FullName, LastWriteTime
```

## 5. 未完成下载

```powershell
Get-ChildItem (Join-Path $dataRoot 'Downloads') -Filter *.crdownload -Force -EA SilentlyContinue
```
