param(
    [string]$Personas = "layla,malik,anna",
    [string]$Model = "gemini:gemini-3.5-flash-lite",
    [string]$ApkPath = "C:\Users\AS\StudioProjects\streamy\build\app\outputs\flutter-apk\app-release.apk",
    [switch]$Demo,
    [switch]$SkipUpload
)

$ErrorActionPreference = "Stop"
$gh = "C:\Program Files\GitHub CLI\gh.exe"
if (-not (Test-Path $gh)) { $gh = "gh" }
$isGemini = $Model.StartsWith("gemini")

if ($Demo) {
    Write-Host "Running mobile-agent-testers DEMO with model ($Model) on personas: $Personas"
    $demoArgs = @(
        "workflow", "run", "agent-testers.yml",
        "--repo", "naserxxmo/streamy-testers",
        "-f", "model=$Model",
        "-f", "android_personas=$Personas",
        "-f", "ios_personas=none"
    )
    if (-not $isGemini) {
        $demoArgs += @("-f", "llm_base_url=https://openrouter.ai/api")
    }
    & $gh @demoArgs
    Write-Host "Workflow started! Watch live with: & '$gh' run watch --repo naserxxmo/streamy-testers"
    exit 0
}

if (-not $SkipUpload) {
    if (-not (Test-Path $ApkPath)) {
        Write-Error "APK not found at: $ApkPath`nBuild it first in Streamy with: flutter build apk --release --dart-define-from-file=secrets.json"
        exit 1
    }

    Write-Host "Uploading latest APK to release tag 'streamy-apk-latest'..."
    $releaseExists = $true
    try { & $gh release view streamy-apk-latest --repo naserxxmo/streamy-testers *> $null } catch { $releaseExists = $false }
    if (-not $releaseExists) {
        & $gh release create streamy-apk-latest $ApkPath `
            --repo naserxxmo/streamy-testers `
            --title "Streamy Latest Test APK" `
            --notes "Prebuilt APK for automated multi-device QA runs." `
            --prerelease
    } else {
        & $gh release upload streamy-apk-latest $ApkPath --repo naserxxmo/streamy-testers --clobber
    }
}

$apkFileName = Split-Path $ApkPath -Leaf
$apkUrl = "https://github.com/naserxxmo/streamy-testers/releases/download/streamy-apk-latest/$apkFileName"

Write-Host "Triggering Streamy QA on GitHub Actions ($Personas) using model ($Model)..."
$runArgs = @(
    "workflow", "run", "agent-testers.yml",
    "--repo", "naserxxmo/streamy-testers",
    "-f", "app_id=com.nakra.streamy",
    "-f", "brief=briefs/streamy.md",
    "-f", "model=$Model",
    "-f", "android_personas=$Personas",
    "-f", "ios_personas=none",
    "-f", "android_build=curl -fsSL '$apkUrl' -o app.apk",
    "-f", "apk_path=app.apk"
)
if (-not $isGemini) {
    $runArgs += @("-f", "llm_base_url=https://openrouter.ai/api")
}
& $gh @runArgs

Write-Host ""
Write-Host "Done! Watch progress with:"
Write-Host "  & '$gh' run watch --repo naserxxmo/streamy-testers"
Write-Host "After it finishes, collect & decrypt reports:"
Write-Host "  bash scripts/collect.sh (& '$gh' run list --repo naserxxmo/streamy-testers --workflow agent-testers.yml -L 1 --json databaseId -q '.[0].databaseId')"
