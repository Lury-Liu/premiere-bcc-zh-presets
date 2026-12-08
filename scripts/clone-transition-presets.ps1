param(
  [Parameter(Mandatory=$true)][string]$LibraryPath,
  [Parameter(Mandatory=$true)][string]$TargetsJson,
  [Parameter(Mandatory=$true)][string]$OutPath,
  [string]$TemplateMatch = 'AE.BCC_DISSOLVE'
)
$ErrorActionPreference = 'Stop'

function Get-ObjById($doc, $id) {
  return $doc.SelectSingleNode("//*[@ObjectID='$id']")
}

$lib = New-Object Xml.XmlDocument
$lib.PreserveWhitespace = $true
$lib.Load($LibraryPath)

$tplFp = $null
foreach ($fp in $lib.SelectNodes('//FilterPreset')) {
  $m = $fp.SelectSingleNode('FilterMatchName')
  if ($m -and $m.InnerText -eq $TemplateMatch) { $tplFp = $fp; break }
}
if (-not $tplFp) { throw "Template preset not found: $TemplateMatch" }

$tplItem = $null
foreach ($it in $lib.SelectNodes('//FilterPresetItem')) {
  foreach ($r in $it.SelectNodes('FilterPresets/FilterPreset')) {
    if ($r.GetAttribute('ObjectRef') -eq $tplFp.GetAttribute('ObjectID')) { $tplItem = $it; break }
  }
  if ($tplItem) { break }
}
if (-not $tplItem) { throw 'Template FilterPresetItem not found' }
$compRef = $tplFp.SelectSingleNode('Component/@ObjectRef').Value
$tplComp = Get-ObjById $lib $compRef

$tplTree = $null
foreach ($ti in $lib.SelectNodes('//TreeItem')) {
  $d = $ti.SelectSingleNode('TreeItemBase/Data/@ObjectRef')
  if ($d -and $d.Value -eq $tplItem.GetAttribute('ObjectID')) { $tplTree = $ti; break }
}
if (-not $tplTree) { throw 'Template TreeItem not found' }

$paramIds = @()
foreach ($pp in $tplComp.SelectNodes('.//Params/Param')) { $paramIds += $pp.GetAttribute('ObjectRef') }
$paramEls = @()
foreach ($pRef in $paramIds) {
  $el = Get-ObjById $lib $pRef
  if (-not $el) { throw "Param element missing: $pRef" }
  $paramEls += $el
}

$oldIds = @($tplTree.GetAttribute('ObjectID'), $tplItem.GetAttribute('ObjectID'), $tplFp.GetAttribute('ObjectID'), $tplComp.GetAttribute('ObjectID')) + $paramIds

$targets = [IO.File]::ReadAllText($TargetsJson, [Text.Encoding]::UTF8) | ConvertFrom-Json

$sbItems = New-Object Text.StringBuilder
$sbBlocks = New-Object Text.StringBuilder
$nextId = 5

for ($t = 0; $t -lt $targets.Count; $t++) {
  $cn = $targets[$t].cn
  $mn = $targets[$t].match
  $dn = $targets[$t].display
  if (-not $dn) { $dn = $mn }

  $map = @{}
  foreach ($oid in $oldIds) {
    $map[$oid] = [string]$nextId
    $nextId++
  }
  $newTreeId = $map[$tplTree.GetAttribute('ObjectID')]

  function Remap([string]$xml, $map) {
    $rxIds = [regex]::new('(ObjectID|ObjectRef)="(-?\d+)"')
    return $rxIds.Replace($xml, [System.Text.RegularExpressions.MatchEvaluator]{
      param($m)
      $v = $m.Groups[2].Value
      if ($map.ContainsKey($v)) { return $m.Groups[1].Value + '="' + $map[$v] + '"' }
      return $m.Value
    })
  }

  $cx = Remap $tplTree.OuterXml $map
  $ix = Remap $tplItem.OuterXml $map
  $fx = Remap $tplFp.OuterXml $map
  $kx = Remap $tplComp.OuterXml $map
  $px = @()
  foreach ($el in $paramEls) { $px += Remap $el.OuterXml $map }

  $rxName = [regex]::new('(<Name>)[^<]*(</Name>)')
  $cx = $rxName.Replace($cx, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Groups[1].Value + $cn + $m.Groups[2].Value }, 1)

  $newUid = [guid]::NewGuid().ToString()
  $cx = $cx -replace '(?<=<MZ\.EffectPresets\.PresetUID>)[^<]*', $newUid

  $fx = $fx -replace '(?<=<FilterMatchName>)[^<]*', $mn
  $kx = $kx -replace '(?<=<MatchName>)[^<]*', $mn
  $kx = $kx -replace '(?<=<DisplayName>)[^<]*', (' ' + $dn)

  [void]$sbItems.AppendLine("`t`t`t<Item Index=`"$t`" ObjectRef=`"$newTreeId`"/>")
  [void]$sbBlocks.AppendLine($cx)
  [void]$sbBlocks.AppendLine($ix)
  [void]$sbBlocks.AppendLine($fx)
  [void]$sbBlocks.AppendLine($kx)
  foreach ($p in $px) { [void]$sbBlocks.AppendLine($p) }
}

$presetsBinName = [char]0x9884 + [char]0x8BBE
$xml = @"
<?xml version="1.0" encoding="UTF-8"?>
<PremiereData Version="3">
`t<Tree ObjectRef="1"/>
`t<Tree ObjectID="1" ClassID="177f2841-dd5b-43bd-9d9a-79e231bd47dd" Version="1">
`t`t<Node Version="1">
`t`t</Node>
`t`t<RootBin ObjectRef="2"/>
`t</Tree>
`t<BinTreeItem ObjectID="2" ClassID="5e0f46fa-384f-4c09-bc53-0b8e2b7005b5" Version="4">
`t`t<Items Version="1">
`t`t`t<Item Index="0" ObjectRef="3"/>
`t`t</Items>
`t`t<Expanded>false</Expanded>
`t`t<Sorted>false</Sorted>
`t`t<TreeItemBase Version="4">
`t`t`t<Node Version="1">
`t`t`t</Node>
`t`t`t<Name>Root</Name>
`t`t`t<Locked>false</Locked>
`t`t</TreeItemBase>
`t</BinTreeItem>
`t<BinTreeItem ObjectID="3" ClassID="5e0f46fa-384f-4c09-bc53-0b8e2b7005b5" Version="4">
`t`t<Items Version="1">
$($sbItems.ToString().TrimEnd())
`t`t</Items>
`t`t<Expanded>true</Expanded>
`t`t<Sorted>true</Sorted>
`t`t<TreeItemBase Version="4">
`t`t`t<Node Version="1">
`t`t`t`t<Properties Version="1">
`t`t`t`t`t<HandlerEffects.EffectItemTree.PresetsBin>1</HandlerEffects.EffectItemTree.PresetsBin>
`t`t`t`t</Properties>
`t`t`t</Node>
`t`t`t<Name>$presetsBinName</Name>
`t`t`t<Data ObjectRef="4"/>
`t`t`t<Locked>false</Locked>
`t`t</TreeItemBase>
`t</BinTreeItem>
`t<EffectBinItem ObjectID="4" ClassID="5f513d71-0018-4405-a10b-bf5597f99960" Version="1">
`t`t<Flavor>1</Flavor>
`t</EffectBinItem>
$($sbBlocks.ToString().TrimEnd())
</PremiereData>
"@

$check = New-Object Xml.XmlDocument
$check.LoadXml($xml)
$utf8NoBom = New-Object Text.UTF8Encoding($false)
[IO.File]::WriteAllText($OutPath, $xml, $utf8NoBom)
Write-Output ("OK presets={0} objects={1} template-params={2} out={3}" -f $targets.Count, $check.SelectNodes('/*/*').Count, $paramEls.Count, $OutPath)