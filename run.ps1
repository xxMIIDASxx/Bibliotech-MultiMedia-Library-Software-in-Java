# Build and run from project root (working directory must stay here for .dat files).
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$outDir = Join-Path $root "out"
$libDir = Join-Path $root "lib"
if (-not (Test-Path $libDir) -or -not (Get-ChildItem $libDir -Filter "*.jar" -ErrorAction SilentlyContinue)) {
    Write-Error "Missing lib\*.jar (JLine). Required for masked passwords."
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
Set-Location $root
java -cp "$outDir;$cp" com.bibliotech.Main
