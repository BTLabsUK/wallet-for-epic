# SPDX-License-Identifier: Apache-2.0
# Shared by build_windows.ps1 and build_windows_release.ps1 (dot-sourced): keeps what a Windows
# build would otherwise download again in every fresh work dir, once per machine.
#
# Cache root: $env:WFE_TOOL_CACHE, else %LOCALAPPDATA%\wfe-build-cache. Nothing in it is trusted
# by name: every file is checked against the SHA-256 the plugin's own CMakeLists.txt pins, and a
# file that does not match is deleted and never used.

function Get-WfeToolCache {
    $root = if ($env:WFE_TOOL_CACHE) { $env:WFE_TOOL_CACHE } else { Join-Path $env:LOCALAPPDATA 'wfe-build-cache' }
    New-Item -ItemType Directory -Force $root | Out-Null
    $root
}

# Build automation: no analytics ping (about 10-30 KB per flutter call, and data sent to Google).
# For this process and the tools it starts only; the machine's Flutter setting is not changed.
function Set-WfeQuietFlutter { $env:FLUTTER_SUPPRESS_ANALYTICS = 'true' }

# The nuget.exe that a Flutter Windows plugin (local_auth_windows) downloads into every build
# folder when it finds none on PATH: its CMakeLists.txt pins the URL and the SHA-256
# (FetchContent_Declare(nuget URL ... URL_HASH SHA256=...)). Read that pin from the resolved
# plugins (needs `flutter pub get` first), keep one verified copy in the cache and put its folder
# on PATH, where the plugin's find_program(NUGET nuget) takes it before it downloads anything.
# -SeedFrom: folders that may hold an earlier download (…\build\windows\x64\_deps\nuget-src); a
# copy there is used when it has the pinned hash, so the first build after this change needs no
# download either. No pin found (the plugin changed): the plugin downloads its own, as before.
function Use-WfeSharedNuget([string]$App, [string[]]$SeedFrom = @()) {
    $config = Join-Path $App '.dart_tool\package_config.json'
    if (-not (Test-Path $config)) { Write-Warning 'shared nuget.exe: no package_config.json (run flutter pub get first)'; return }
    $pins = @{}
    foreach ($p in (Get-Content $config -Raw | ConvertFrom-Json).packages) {
        if ($p.rootUri -notmatch '^file:///') { $p.rootUri = [Uri]::new([Uri]::new((Split-Path $config -Parent) + '\'), $p.rootUri).LocalPath } else { $p.rootUri = ([Uri]$p.rootUri).LocalPath }
        $cm = Join-Path $p.rootUri 'windows\CMakeLists.txt'
        if (-not (Test-Path $cm)) { continue }
        $m = [regex]::Match((Get-Content $cm -Raw), '(?s)FetchContent_Declare\(\s*nuget\s+URL\s+"([^"]+)"\s+URL_HASH\s+SHA256=([0-9a-fA-F]{64})')
        if ($m.Success) { $pins["$($m.Groups[1].Value)|$($m.Groups[2].Value.ToLower())"] = $p.name }
    }
    if ($pins.Count -ne 1) {
        Write-Warning "shared nuget.exe: $($pins.Count) nuget pins in the plugins, not used (each plugin downloads its own)"
        return
    }
    $url, $want = ($pins.Keys | Select-Object -First 1) -split '\|'
    $dir = Join-Path (Join-Path (Get-WfeToolCache) 'nuget') $want
    $exe = Join-Path $dir 'nuget.exe'
    function HashOk($f) { (Test-Path $f) -and ((Get-FileHash $f -Algorithm SHA256).Hash.ToLower() -eq $want) }
    # The tor and notor builds run side by side: one fills the cache, the other waits.
    $lock = New-Object System.Threading.Mutex($false, 'Global\wfe-nuget-cache')
    [void]$lock.WaitOne()
    try {
        if (-not (HashOk $exe)) {
            if (Test-Path $exe) { Remove-Item -Force $exe }
            New-Item -ItemType Directory -Force $dir | Out-Null
            $part = "$exe.part"
            $seed = $SeedFrom | ForEach-Object { Join-Path $_ 'nuget.exe' } | Where-Object { HashOk $_ } | Select-Object -First 1
            if ($seed) {
                Copy-Item $seed $part -Force
                Write-Output "shared nuget.exe: copied from $seed"
            } else {
                Write-Output "shared nuget.exe: downloading $url"
                Invoke-WebRequest -Uri $url -OutFile $part -UseBasicParsing
            }
            if (-not (HashOk $part)) { Remove-Item -Force $part; throw "nuget.exe from $url does not have the pinned SHA-256 $want" }
            Move-Item -Force $part $exe
        }
    } finally { $lock.ReleaseMutex(); $lock.Dispose() }
    $env:Path = "$dir;$env:Path"
    Write-Output "shared nuget.exe: $exe (sha256 $want)"
}
