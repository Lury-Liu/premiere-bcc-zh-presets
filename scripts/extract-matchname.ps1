param([string]$Dir = 'C:\Program Files\Adobe\Common\Plug-ins\7.0\MediaCore\BorisFX\Continuum')
[Console]::OutputEncoding=[Text.Encoding]::UTF8
$dir = $Dir
$names = @('BCCBlur.aex','BCCFilmGlow.aex','BCCGlow.aex','BCCLensFlare.aex','BCCCubicLens.aex')
function Get-Strings([string]$path) {
  $b = [IO.File]::ReadAllBytes($path)
  $sb = New-Object Text.StringBuilder
  $out = New-Object System.Collections.Generic.List[string]
  foreach ($byte in $b) {
    if ($byte -ge 32 -and $byte -le 126) { [void]$sb.Append([char]$byte) }
    else { if ($sb.Length -ge 5) { $out.Add($sb.ToString()) }; [void]$sb.Clear() }
  }
  if ($sb.Length -ge 5) { $out.Add($sb.ToString()) }
  return $out
}
foreach ($n in $names) {
  $p = Join-Path $dir $n
  if (-not (Test-Path $p)) { Write-Output "($n not found)"; continue }
  Write-Output ("=== {0} ===" -f $n)
  $s = Get-Strings $p
  $s | Where-Object { $_ -match '^(BCC|bcc|AE\.|\{)' -or $_ -match '(?i)matchname|plugin name|effect name' } | Select-Object -Unique | Select-Object -First 12 | ForEach-Object { "  " + $_ }
}
