param([switch]$Check)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$skip = 'archive|node_modules|references|examples|scripts|assets'
$entries = @()
$files = Get-ChildItem $root -Recurse -File -Include *.md,*.ps1 | Where-Object {
  $_.FullName -notmatch ('\\(' + $skip + ')\\') -and
  @('README.md','RULES.md','AGENTS.md','INDEX.md','build-index.ps1','validate.ps1') -notcontains $_.Name
}
foreach ($f in $files) {
  $head = (Get-Content $f.FullName -TotalCount 20) -join "`n"
  if ($head -notmatch '(?s)^---\s*\n(.*?)\n---') { continue }
  $y = $Matches[1]
  $g = { param($k) $m = [regex]::Match($y, '(?m)^' + $k + ':\s*(.+)$'); if ($m.Success) { $m.Groups[1].Value.Trim() } else { '' } }
  $entries += [pscustomobject]@{
    id = (& $g 'id'); kind = (& $g 'kind'); title = (& $g 'title')
    purpose = (& $g 'purpose'); keywords = (& $g 'keywords')
    entry = (& $g 'entry'); status = (& $g 'status')
    path = ($f.FullName.Replace($root + '\', '') -replace '\\', '/')
  }
}
$out = New-Object System.Collections.Generic.List[string]
$out.Add('# 工具索引（自动生成，勿手改）')
$out.Add('')
$out.Add('> 生成：tools/meta/build-index.ps1　检索：按关键词匹配 id/title/purpose/keywords')
$out.Add('')
foreach ($kind in @('skill','tool','doc','template')) {
  $group = @($entries | Where-Object { $_.kind -eq $kind } | Sort-Object id)
  if ($group.Count -eq 0) { continue }
  $out.Add('## ' + $kind)
  $out.Add('')
  $out.Add('| id | 标题 | 用途 | 关键词 | 状态 | 路径 |')
  $out.Add('| --- | --- | --- | --- | --- | --- |')
  foreach ($e in $group) {
    $out.Add('| ' + $e.id + ' | ' + $e.title + ' | ' + $e.purpose + ' | ' + $e.keywords + ' | ' + $e.status + ' | ' + $e.path + ' |')
  }
  $out.Add('')
}
$text = ($out -join "`n")
$indexPath = Join-Path $root 'INDEX.md'
if ($Check) {
  $old = if (Test-Path $indexPath) { (Get-Content $indexPath -Raw) } else { '' }
  if ($old.Trim() -ne $text.Trim()) { Write-Host 'INDEX 不一致'; exit 1 }
  Write-Host 'INDEX 一致'
  exit 0
}
Set-Content -Path $indexPath -Value $text -Encoding UTF8
$json = [pscustomobject]@{ schema = 1; generated = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss'); entries = $entries } | ConvertTo-Json -Depth 5
Set-Content -Path (Join-Path $root 'INDEX.json') -Value $json -Encoding UTF8
Write-Host ('已生成 INDEX.md / INDEX.json，共 ' + $entries.Count + ' 条')
