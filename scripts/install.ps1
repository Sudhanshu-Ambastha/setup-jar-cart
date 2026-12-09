$ErrorActionPreference = "Stop"

$version = $env:VERSION
$asset = $env:ASSET
$cacheHit = $env:CACHE_HIT
$toolCache = $env:RUNNER_TOOL_CACHE
$runnerArch = $env:RUNNER_ARCH

if (-not $version -or -not $asset -or -not $toolCache -or -not $runnerArch) {
    throw "Missing required environment variables (VERSION, ASSET, RUNNER_TOOL_CACHE, RUNNER_ARCH)."
}

$installDir = Join-Path $toolCache "jarcart/$version/$runnerArch"
$binDir = Join-Path $installDir "bin"
$targetExe = Join-Path $binDir "jar-cart.exe"
$targetJcrExe = Join-Path $binDir "jcr.exe"

if ($cacheHit -ne "true" -or -not (Test-Path $binDir)) {
    $baseUrl = "https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v$version"
    $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("setup-jar-cart-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

    try {
        $archivePath = Join-Path $tmpDir $asset
        $shaPath = "$archivePath.sha256"

        Write-Host "Downloading $asset..."
        Invoke-WebRequest -Uri "$baseUrl/$asset" -OutFile $archivePath
        Invoke-WebRequest -Uri "$baseUrl/$asset.sha256" -OutFile $shaPath

        $expectedSha = ((Get-Content -Path $shaPath -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
        $actualSha = (Get-FileHash -Path $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()

        if ($expectedSha -ne $actualSha) {
            Write-Output "::error::SHA-256 mismatch for $asset! Expected $expectedSha, got $actualSha"
            exit 1
        }
        Write-Host "Verified SHA-256: $actualSha"

        New-Item -ItemType Directory -Path $binDir -Force | Out-Null
        Expand-Archive -Path $archivePath -DestinationPath $tmpDir -Force

        $extractedExe = Join-Path $tmpDir "jarcart-$version/bin/jar-cart.exe"
        $extractedJcrExe = Join-Path $tmpDir "jarcart-$version/bin/jcr.exe"

        Copy-Item -Path $extractedExe -Destination $targetExe -Force
        if (Test-Path $extractedJcrExe) {
            Copy-Item -Path $extractedJcrExe -Destination $targetJcrExe -Force
        }
        else {
            Copy-Item -Path $targetExe -Destination $targetJcrExe -Force
        }
    }
    finally {
        if (Test-Path $tmpDir) {
            Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
else {
    Write-Host "Restored jar-cart v$version from tool cache"
    if (-not (Test-Path $targetJcrExe) -and (Test-Path $targetExe)) {
        Copy-Item -Path $targetExe -Destination $targetJcrExe -Force
    }
}

Add-Content -Path $env:GITHUB_PATH -Value $binDir
Add-Content -Path $env:GITHUB_OUTPUT -Value "bin-path=$binDir"