# Install the local OGG files used by the main place in Studio.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$upper = Join-Path $PSScriptRoot '../impact-01/OGG/Upper'
$files = @(
    Get-Item -LiteralPath (Join-Path $PSScriptRoot 'DTC_Sak.ogg')
    Get-Item -LiteralPath (Join-Path $PSScriptRoot 'DTC_DrillSoil.ogg')
    foreach ($i in 1..6) {
        Get-Item -LiteralPath (Join-Path $PSScriptRoot ('DTC_Stone_ASMR_{0:D2}.ogg' -f $i))
    }
    foreach ($i in 1..5) {
        Get-Item -LiteralPath (Join-Path $upper ('DTC_Upper_Hit_{0:D2}.ogg' -f $i))
    }
    Get-Item -LiteralPath (Join-Path $upper 'DTC_Upper_Light_01.ogg')
)
$editors = Get-Process RobloxStudioBeta | Select-Object -ExpandProperty Path -Unique
foreach ($exe in $editors) {
    $dest = Join-Path (Split-Path $exe) 'content/sounds/DTCEffects'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($file in $files) {
        $target = Join-Path $dest $file.Name
        if (!(Test-Path -LiteralPath $target)) {
            Copy-Item -LiteralPath $file.FullName -Destination $target
        }
        if ((Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
            throw "Different local sound already present at $target"
        }
    }
    Write-Output "Verified $($files.Count) mining sounds in $dest"
}
