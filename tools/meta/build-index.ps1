# 扫描元数据并重建 INDEX.md（禁止手改 INDEX）
param([switch]$Check)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$entries = @()
Get-ChildItem $root -Recurse -File -Include *.md,*.ps1 | Where-Object {
    $_.FullName -notmatch '\\(archive|INDEX\.md|README\.md|RULES\.md)$' -and $_.FullName -notmatch '\\node_modules\\'
} | ForEach-Object {
    $head = (Get-Content $_.FullName -TotalCount 20) -join "`n"
    if ($head -match '(?s)^---\s*\n(.*?)\n---') {
        $yaml = $Matches[1]
        $get = { param($k) if ($yaml -match ('(?m)^' + $k + ':\s*(.+)$')) { $Matches[1].Trim() } else { '' } }
        $kw = & $get 'keywords'
        $entries += [pscustomobject]@{
            id = & $get 'id'; kind = & $get 'kind'; title = & $get 'title'
            purpose = & $get 'purpose'; keywords = $kw
            entry = & $get 'entry'; status = & $get 'status'
            path = $_.FullName.Replace($root + '\','').Replace('\','/')
        }
    }
}

$lines = @('# 工具索引（自动生成，勿手改）','', '> 生成：tools/meta/build-index.ps1　检索：按关键词匹配 id/title/keywords/purpose','')
foreach ($kind in @('skill','tool','doc','template')) {
    $group = $entries | Where-Object { $_.kind -eq $kind } | Sort-Object id
    if (-not $group) { continue }
    $lines += '## ' + $kind
    $lines += ''
    $lines += '| id | 标题 | 用途 | 关键词 | 状态 | 路径 |'
    $lines += '|---|---|---|---|---|---|'
    foreach ($e in $group) {
        $lines += '| ' + $e.id + ' | ' + $e.title + ' | ' + $e.purpose + ' | ' + $e.keywords + ' | ' + $e.status + ' | ' + $e.path + ' |'
    }
    $lines += ''
}
$out = $lines -join "`n"
$indexPath = Join-Path $root 'INDEX.md'
if ($Check) {
    $old = if (Test-Path $indexPath) { Get-Content $indexPath -Raw } else { '' }
    if ($old.Trim() -ne $out.Trim()) { Write-Host 'INDEX.md 与元数据不一致，请重新生成'; exit 1 }
    Write-Host 'INDEX 一致'
} else {
    Set-Content -Path $indexPath -Value $out -Encoding UTF8
    Write-Host ('已生成 INDEX.md，共 ' + $entries.Count + ' 条')
}
