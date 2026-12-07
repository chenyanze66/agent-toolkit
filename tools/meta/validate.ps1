$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$skip = 'archive|node_modules|references|examples|scripts|assets'
$errors = New-Object System.Collections.Generic.List[string]
$files = Get-ChildItem $root -Recurse -File -Include *.md,*.ps1 | Where-Object {
  $_.FullName -notmatch ('\\(' + $skip + ')\\') -and
  @('README.md','RULES.md','AGENTS.md','INDEX.md','build-index.ps1','validate.ps1') -notcontains $_.Name
}
foreach ($f in $files) {
  $rel = ($f.FullName.Replace($root + '\', '') -replace '\\', '/')
  if ($rel -notmatch '^[ -~]+$') { $errors.Add($rel + ' 路径含非 ASCII 字符'); continue }
  $head = (Get-Content $f.FullName -TotalCount 20) -join "`n"
  if ($head -notmatch '(?s)^---\s*\n(.*?)\n---') { $errors.Add($rel + ' 缺少 YAML 元数据'); continue }
  $y = $Matches[1]
  foreach ($k in @('id','kind','title','purpose','keywords','entry','status','updated')) {
    if (-not [regex]::IsMatch($y, '(?m)^' + $k + ':\s*\S')) { $errors.Add($rel + ' 缺少字段 ' + $k) }
  }
  $idm = [regex]::Match($y, '(?m)^id:\s*(\S+)')
  if ($idm.Success) {
    $id = $idm.Groups[1].Value
    if ($id -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $errors.Add($rel + ' id 不是 kebab-case: ' + $id) }
    $dir = Split-Path $rel -Parent
    if ($dir -ne '.' -and (Split-Path $dir -Leaf) -ne 'docs') {
      if ((Split-Path $dir -Leaf) -ne $id) { $errors.Add($rel + ' 目录名应为 ' + $id) }
    } elseif ([IO.Path]::GetFileNameWithoutExtension($rel) -ne $id) {
      $errors.Add($rel + ' 文件名应与 id 一致: ' + $id)
    }
  }
  $st = [regex]::Match($y, '(?m)^status:\s*(\S+)')
  if ($st.Success -and @('draft','verified','deprecated') -notcontains $st.Groups[1].Value) {
    $errors.Add($rel + ' status 非法: ' + $st.Groups[1].Value)
  }
  $en = [regex]::Match($y, '(?m)^entry:\s*(\S+)')
  if ($en.Success -and -not (Test-Path (Join-Path $f.DirectoryName $en.Groups[1].Value))) {
    $errors.Add($rel + ' entry 指向不存在: ' + $en.Groups[1].Value)
  }
  $kw = [regex]::Match($y, '(?m)^keywords:\s*\[(.*)\]')
  if ($kw.Success) {
    $n = @(($kw.Groups[1].Value -split ',') | Where-Object { $_.Trim() }).Count
    if ($n -lt 3) { $errors.Add($rel + ' keywords 少于 3 个') }
  }
}
& (Join-Path $PSScriptRoot 'build-index.ps1') -Check | Out-Null
if ($LASTEXITCODE -ne 0) { $errors.Add('INDEX.md 与元数据不一致，请运行 build-index.ps1') }
if ($errors.Count -gt 0) {
  Write-Host ('校验失败，共 ' + $errors.Count + ' 项：')
  $errors | ForEach-Object { Write-Host ('  - ' + $_) }
  exit 1
}
Write-Host '校验通过'
