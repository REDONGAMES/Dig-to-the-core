$ErrorActionPreference='Stop'
$base=Split-Path (Get-Process RobloxStudioBeta |Select-Object -First 1).Path
foreach($kind in 'sounds','textures'){
 $dir=Join-Path $base "content/$kind/DTCBoot"
 New-Item -ItemType Directory -Force $dir |Out-Null
 $files=if($kind -eq 'sounds'){@('DTCWing.ogg','DTCDrill.ogg')}else{@('Ink0.png','Ink4.png','Alloy0.png','Alloy1.png','EarthHD.png','MinerHD.png','Panorama.png')}
 foreach($file in $files){Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $dir -Force}
}
