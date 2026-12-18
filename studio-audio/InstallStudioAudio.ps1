$ErrorActionPreference = "Stop"
$studio = Get-Process RobloxStudioBeta | Select-Object -ExpandProperty Path -Unique
foreach ($exe in $studio) {
    $dest = Join-Path (Split-Path $exe) "content\sounds\DTCFlow"
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($name in "19_Soft_Ascent_Clear.ogg","20_Riverwalk_Clear.ogg","22_Golden_Hour_Clear.ogg","23_Open_Miles_Clear.ogg","CoreFinale.ogg") {
        $source = Join-Path $PSScriptRoot $name
        $target = Join-Path $dest $name
        if ((Test-Path -LiteralPath $target) -and (Get-FileHash $target).Hash -eq (Get-FileHash $source).Hash) { continue }
        Copy-Item -LiteralPath $source -Destination $target
        if ((Get-FileHash $target).Hash -ne (Get-FileHash $source).Hash) { throw $name }
    }
    Write-Output $dest
}
