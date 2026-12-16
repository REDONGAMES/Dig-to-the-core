# Register the four mine tracks in the existing REDONGAMES Studio sync.
[CmdletBinding()]
param([string]$SyncPath = (Join-Path $env:LOCALAPPDATA 'REDONGAMES\Dig-to-the-core\Sync-DigToTheCoreStudio.ps1'))
$ErrorActionPreference = 'Stop'
$SyncPath = (Resolve-Path -LiteralPath $SyncPath).Path
$text = [IO.File]::ReadAllText($SyncPath)
if ($text.Contains('# DTC mine audio v1')) { return }
$anchor = '    $versions = Join-Path $env:LOCALAPPDATA ''Roblox\Versions'''
if ($text.Split([string[]]@($anchor),[System.StringSplitOptions]::None).Count -ne 2 -or
    !$text.Contains('Copy-VerifiedFile $asset.Source (Join-Path $content $asset.Path) $asset.Hash')) {
    throw 'Review the installed sync version before patching.'
}
$addition = @'
    # DTC mine audio v1
    foreach ($trackName in '19_Soft_Ascent_Clear.ogg','20_Riverwalk_Clear.ogg','22_Golden_Hour_Clear.ogg','23_Open_Miles_Clear.ogg') {
        $trackFile = Join-Path $checkout "studio-audio\$trackName"
        if (Test-Path -LiteralPath $trackFile -PathType Leaf) {
            $assets += [pscustomobject]@{ Path = "sounds\DTCFlow\$trackName"; Source = $trackFile; Hash = (Get-FileHash -LiteralPath $trackFile).Hash }
        }
    }
'@
$new = $text.Replace($anchor,$addition + [Environment]::NewLine + $anchor)
[void][scriptblock]::Create($new)
$backup = $SyncPath + '.before-audio-' + (Get-Date -Format yyyyMMddHHmmss)
Copy-Item -LiteralPath $SyncPath -Destination $backup
[IO.File]::WriteAllText($SyncPath,$new,[Text.UTF8Encoding]::new($true))
Write-Output $backup
