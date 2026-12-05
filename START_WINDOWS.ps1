$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Invoke-Checked { param([scriptblock]$Command) & $Command; if ($LASTEXITCODE -ne 0) { throw "Command failed: $Command" } }
if (!(Test-Path .\web\index.html)) {
    Invoke-Checked { flutter create . --project-name adviseme --org lb.edu.usek --platforms web }
}
$config = '.\lib\firebase_options.dart'
if (!(Test-Path $config) -or (Get-Content $config -Raw) -match 'REPLACE_WITH_YOUR') {
    $candidates = @(
        "$HOME\Downloads\AdviseMe_V8.2\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V8.1\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V8\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V7.1\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V7.1\AdviseMe_Redesigned\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V7_Download\AdviseMe_Redesigned\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_V7\AdviseMe_Redesigned\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_Full_Redesign\AdviseMe_Redesigned\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_Redesigned\adviseme\lib\firebase_options.dart",
        "$HOME\Downloads\adviseme_profile_setup (1)\adviseme\lib\firebase_options.dart",
        "$HOME\Downloads\AdviseMe_v5\adviseme\lib\firebase_options.dart"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            $contents = Get-Content $candidate -Raw
            if ($contents -match 'adviseme-6a26a' -and $contents -notmatch 'REPLACE_WITH_YOUR' -and $contents -match 'kIsWeb') {
                Copy-Item $candidate $config -Force
                Write-Host 'Reused existing Firebase configuration.' -ForegroundColor Green
                break
            }
        }
    }
}
if (!(Test-Path $config) -or (Get-Content $config -Raw) -match 'REPLACE_WITH_YOUR') {
    Invoke-Checked { dart pub global run flutterfire_cli:flutterfire configure --project=adviseme-6a26a --platforms=web }
}
if (!(Test-Path $config) -or (Get-Content $config -Raw) -match 'REPLACE_WITH_YOUR' -or (Get-Content $config -Raw) -notmatch 'adviseme-6a26a') { throw 'Valid Firebase configuration for adviseme-6a26a required.' }
Invoke-Checked { flutter pub get }
Invoke-Checked { flutter run -d chrome }
