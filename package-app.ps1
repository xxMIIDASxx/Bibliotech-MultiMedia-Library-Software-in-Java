# Build a Windows app with jpackage (JDK 17+). Run from project root.
# Default: pack\release\Bibliotech\Bibliotech.exe (no WiX).
# Optional: -Installer -> pack\release\Bibliotech-2.0.exe (requires WiX 3+ on PATH).
param(
    [switch]$Installer
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$outDir = Join-Path $root "out"
$libDir = Join-Path $root "lib"
$stage = Join-Path $root "pack\stage"
$release = Join-Path $root "pack\release"

if (-not (Get-Command javac -ErrorAction SilentlyContinue)) {
    Write-Error "JDK introuvable (javac). Installez un JDK complet."
    exit 1
}
$javaBin = Split-Path -Parent (Get-Command java).Source
$jpackage = Join-Path $javaBin "jpackage.exe"
if (-not (Test-Path $jpackage)) {
    Write-Error "jpackage.exe introuvable. Utilisez un JDK 17+ (pas seulement un JRE)."
    exit 1
}
if (-not (Test-Path $libDir) -or -not (Get-ChildItem $libDir -Filter "*.jar" -ErrorAction SilentlyContinue)) {
    Write-Error "Dossier lib\ manquant ou sans JAR (JLine requis)."
    exit 1
}

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$sources = (Get-ChildItem -Path (Join-Path $root "com\bibliotech") -Filter "*.java").FullName
$cp = (@(Get-ChildItem $libDir -Filter "*.jar" | ForEach-Object { $_.FullName })) -join ";"
javac -encoding UTF-8 -cp $cp -d $outDir $sources
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$resSrc = Join-Path $root "com\bibliotech\resources"
$resDst = Join-Path $outDir "com\bibliotech\resources"
if (Test-Path $resSrc) {
    New-Item -ItemType Directory -Force -Path $resDst | Out-Null
    Copy-Item -Force (Join-Path $resSrc "*") $resDst
}

Remove-Item -Recurse -Force $stage -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item -Force (Join-Path $libDir "*.jar") $stage

$libNames = @(Get-ChildItem $stage -Filter "*.jar" | Where-Object { $_.Name -ne "bibliotech.jar" } | ForEach-Object { $_.Name })
$classPath = $libNames -join " "
$manifest = Join-Path $stage "MANIFEST.MF"
@"
Manifest-Version: 1.0
Main-Class: com.bibliotech.Main
Class-Path: $classPath

"@ | Set-Content -LiteralPath $manifest -Encoding ASCII

$jarExe = Join-Path $javaBin "jar.exe"
& $jarExe --create --file (Join-Path $stage "bibliotech.jar") --manifest $manifest -C $outDir .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Remove-Item -Force $manifest

New-Item -ItemType Directory -Force -Path $release | Out-Null
if ($Installer) {
    & $jpackage `
        --type exe `
        --name Bibliotech `
        --app-version 2.0 `
        --vendor Bibliotech `
        --description "Bibliotech - gestion de mediatheque" `
        --dest $release `
        --input $stage `
        --main-jar bibliotech.jar `
        --java-options "-Dfile.encoding=UTF-8" `
        --win-shortcut `
        --win-menu `
        --win-dir-chooser
} else {
    & $jpackage `
        --type app-image `
        --name Bibliotech `
        --app-version 2.0 `
        --vendor Bibliotech `
        --description "Bibliotech - gestion de mediatheque" `
        --dest $release `
        --input $stage `
        --main-jar bibliotech.jar `
        --java-options "-Dfile.encoding=UTF-8"
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($Installer) {
    Write-Host "Termine : installeur dans $release"
} else {
    $launcher = Join-Path $release "Bibliotech\Bibliotech.exe"
    Write-Host "Termine : executable $launcher"
}
