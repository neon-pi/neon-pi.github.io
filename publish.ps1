# publish.ps1 - copie les dernieres versions construites dans downloads\, refait l'archive
# Raspberry Pi, puis met a jour tailles et empreintes SHA-256 dans index.html.
# A lancer apres chaque nouvelle version, avant git commit / push.
$ErrorActionPreference = "Stop"
$site = $PSScriptRoot
$root = Split-Path $site
$dl = Join-Path $site "downloads"
New-Item -ItemType Directory -Force $dl | Out-Null

# 1. Copie des builds
Copy-Item "$root\neonpi-windows\dist\NeonPi-Setup-1.0.0.exe" $dl -Force
Copy-Item "$root\neonpi\dist\neonpi-menu_1.0.0_all.deb" $dl -Force
Copy-Item "$root\neonpi-android\dist\NeonPi.apk" $dl -Force

# 2. Archive Raspberry Pi (chemins avec "/", fins de ligne Unix, setup-kiosk.sh executable)
Add-Type -AssemblyName System.IO.Compression
$zipPath = Join-Path $dl "neonpi-raspberrypi-1.0.0.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath }
$fs = [IO.File]::Open($zipPath, 'Create')
$zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
foreach ($f in @(@("setup-kiosk.sh", 0x1ED), @("README.md", 0x1A4), @("dist/neonpi-menu_1.0.0_all.deb", 0x1A4))) {
    $bytes = [IO.File]::ReadAllBytes((Join-Path "$root\neonpi" $f[0]))
    if ($f[0] -match '\.(sh|md)$') {
        $bytes = [Text.Encoding]::UTF8.GetBytes(([Text.Encoding]::UTF8.GetString($bytes) -replace "`r`n", "`n"))
    }
    $e = $zip.CreateEntry("neonpi-raspberrypi/" + $f[0])
    $e.ExternalAttributes = (0x8000 -bor $f[1]) -shl 16
    $s = $e.Open(); $s.Write($bytes, 0, $bytes.Length); $s.Close()
}
$zip.Dispose(); $fs.Close()

# 2b. Archive des sources (obligatoire pour la version Android, GPLv3) : sans historique git,
#     sans fichiers de build et SANS la cle de signature.
$srcZip = Join-Path $dl "neonpi-source-1.0.0.zip"
if (Test-Path $srcZip) { Remove-Item $srcZip }
$skipDir = '(^|/)(\.git|build|\.gradle|\.cxx|\.idea|keystore|dist|__pycache__)(/|$)'
$fs = [IO.File]::Open($srcZip, 'Create')
$zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
foreach ($dir in @("neonpi", "neonpi-windows", "neonpi-android")) {
    foreach ($f in Get-ChildItem (Join-Path $root $dir) -Recurse -File -Force) {
        $rel = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
        if ($rel -match $skipDir -or $f.Name -eq 'local.properties' -or $f.Name -eq '.git') { continue }
        $e = $zip.CreateEntry("neonpi-source-1.0.0/" + $rel, [IO.Compression.CompressionLevel]::Optimal)
        $in = $f.OpenRead(); $out = $e.Open(); $in.CopyTo($out); $out.Close(); $in.Close()
    }
}
$zip.Dispose(); $fs.Close()

# 3. Tailles + SHA-256 dans la page, et SHA256SUMS.txt
function Format-Size($n) {
    if ($n -ge 1MB) { return ("{0:N1} Mo" -f ($n / 1MB)).Replace('.', ',') }
    return "{0} Ko" -f [math]::Ceiling($n / 1KB)
}
$htmlPath = Join-Path $site "index.html"
$html = [IO.File]::ReadAllText($htmlPath, [Text.Encoding]::UTF8)
$sums = @()
foreach ($file in Get-ChildItem $dl -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" } | Sort-Object Name) {
    $hash = (Get-FileHash $file.FullName -Algorithm SHA256).Hash.ToLower()
    $sums += "$hash  $($file.Name)"
    $n = [regex]::Escape($file.Name)
    $html = [regex]::Replace($html, "(<span class=""size"" data-file=""$n"">)[^<]*(</span>)", "`${1}$(Format-Size $file.Length)`${2}")
    $html = [regex]::Replace($html, "(<code class=""hash"" data-file=""$n"">)[^<]*(</code>)", "`${1}$hash`${2}")
    "{0,-34} {1,9}  {2}" -f $file.Name, (Format-Size $file.Length), $hash.Substring(0, 16)
}
[IO.File]::WriteAllText($htmlPath, $html, (New-Object Text.UTF8Encoding($false)))
[IO.File]::WriteAllText((Join-Path $dl "SHA256SUMS.txt"), ($sums -join "`n") + "`n")
if (-not (Test-Path "$site\.nojekyll")) { New-Item -ItemType File "$site\.nojekyll" | Out-Null }
"Site pret : $site"
