$a = Get-Content 'data\bccplus-28.json' -Raw -Encoding UTF8 | ConvertFrom-Json
$b = Get-Content 'data\obsolete-61.json' -Raw -Encoding UTF8 | ConvertFrom-Json
$sb = New-Object Text.StringBuilder
[void]$sb.AppendLine('BCC 转场中英文对照表')
[void]$sb.AppendLine('（预设名可直接在 PR 效果面板 - 预设 中搜索）')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('一、新版 BCC+ 转场（' + $a.Count + ' 个）')
[void]$sb.AppendLine(('{0,-24} {1,-34} {2}' -f '中文预设名', '匹配名', 'PR 内显示名'))
foreach ($x in $a) { [void]$sb.AppendLine(('{0,-24} {1,-34} {2}' -f $x.cn, $x.match, '')) }
[void]$sb.AppendLine('')
[void]$sb.AppendLine('二、旧版 Obsolete 转场（' + $b.Count + ' 个）')
[void]$sb.AppendLine(('{0,-24} {1,-34} {2}' -f '中文预设名', '匹配名', 'PR 内显示名'))
foreach ($x in $b) { [void]$sb.AppendLine(('{0,-24} {1,-34} {2}' -f $x.cn, $x.match, $x.display)) }
$utf8NoBom = New-Object Text.UTF8Encoding($false)
[IO.File]::WriteAllText((Join-Path (Get-Location) 'data\BCC-transitions-chinese.txt'), $sb.ToString(), $utf8NoBom)
'written data\BCC-transitions-chinese.txt'