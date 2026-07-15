# Windows 系统卷扫描清单

适用于 **role=system** 的卷（含 `$env:USERPROFILE` 的盘符）。将 `$sysRoot` 设为该卷根路径（如 `C:\`），**不要硬编码盘符**。

```powershell
$sysRoot = (Split-Path $env:USERPROFILE -Qualifier) + '\'
```

按顺序执行；每项输出 `Path`、`SizeGB`，>100 MB 才纳入报告。

## 1. 顶层分布

```powershell
$sysRoot = (Split-Path $env:USERPROFILE -Qualifier) + '\'
$tops = @(
  (Join-Path $sysRoot 'Users'),
  (Join-Path $sysRoot 'Windows'),
  (Join-Path $sysRoot 'Program Files'),
  (Join-Path $sysRoot 'Program Files (x86)'),
  (Join-Path $sysRoot 'ProgramData')
)
foreach ($p in $tops) {
  if (Test-Path $p) {
    $s = (Get-ChildItem $p -Recurse -File -Force -EA SilentlyContinue | Measure-Object Length -Sum).Sum
    [PSCustomObject]@{Path=$p; SizeGB=[math]::Round($s/1GB,2)}
  }
} | Sort-Object SizeGB -Descending
```

## 2. 用户目录

```powershell
@('Desktop','Documents','Downloads','Videos','Pictures','Music') | ForEach-Object {
  $p = Join-Path $env:USERPROFILE $_
  if (Test-Path $p) {
    $s = (Get-ChildItem $p -Recurse -File -Force -EA SilentlyContinue | Measure-Object Length -Sum).Sum
    [PSCustomObject]@{Folder=$_; SizeGB=[math]::Round($s/1GB,2)}
  }
}

@('Local','Roaming','LocalLow') | ForEach-Object {
  $p = Join-Path $env:APPDATA "..\$_" | Resolve-Path
  $s = (Get-ChildItem $p -Recurse -File -Force -EA SilentlyContinue | Measure-Object Length -Sum).Sum
  [PSCustomObject]@{Layer=$_; SizeGB=[math]::Round($s/1GB,2)}
}
```

## 3. AppData 大户（>500 MB 子目录）

扫描 `$env:LOCALAPPDATA`、`$env:APPDATA`、`LocalLow` 下各一级子目录，取 Top 25。

## 4. 已知缓存路径（逐项检查）

| 检查项 | 路径变量 | 默认风险 |
|--------|----------|----------|
| NVIDIA 着色器缓存 | `$env:LOCALAPPDATA\NVIDIA\DXCache` | 🟢 |
| npm 缓存 | `$env:LOCALAPPDATA\npm-cache` | 🟢 |
| pip 缓存 | `$env:LOCALAPPDATA\pip\Cache` | 🟢 |
| 用户 TEMP | `$env:TEMP` | 🟢 |
| Windows Temp | `$sysRoot\Windows\Temp` | 🟢 |
| Cursor 数据库 | `$env:APPDATA\Cursor\User\globalStorage\state.vscdb` | 🔴 |
| Cursor 备份 | `...\state.vscdb.backup` | 🟢 |
| Cursor agent worker | `$env:APPDATA\Cursor\User\globalStorage\anysphere.cursor-agent-worker` | 🟡 |
| Ollama 模型 | `$env:USERPROFILE\.ollama` | 🔴 |
| Claude VM | `$env:APPDATA\Claude\vm_bundles` | 🟡 |
| 腾讯系 | `$env:APPDATA\Tencent` | 🔴 |
| 飞书 / 百度网盘 | AppData 下对应目录 | 🟡 |
| Playwright | `$env:LOCALAPPDATA\ms-playwright` | 🟢 |
| codex-runtimes | `$env:USERPROFILE\.cache\codex-runtimes` | 🟢 |
| torch 缓存 | `$env:USERPROFILE\.cache\torch` | 🟡 |

## 5. 系统与其他

```powershell
Dism.exe /Online /Cleanup-Image /AnalyzeComponentStore 2>&1 | Select-String 'Reclaim|可回收|Size'
wsl --list --verbose 2>$null
docker system df 2>$null
```

## 6. 游戏残留（LocalLow）

LocalLow 下 >200 MB 的目录逐个列出；已卸载游戏标 🟡，须用户确认。
