<#
.SYNOPSIS
  Interactive (or parameter-driven) builder for the mobile pentest image on Windows.
.EXAMPLE
  .\build.ps1
  .\build.ps1 -Profile lean
  .\build.ps1 -Profile full -Tag mobile-pentest:full
  .\build.ps1 -Profile custom -Android 1 -Ios 1 -Dynamic 1 -Recon 1 -Mobsf 0 -Ghidra 0 -Sdk 0
#>
param(
    [ValidateSet("lean","full","custom")] [string]$Profile = "",
    [string]$Tag = "",
    [int]$Android = 1, [int]$Ios = 1, [int]$Dynamic = 1,
    [int]$Recon = 1, [int]$Mobsf = 1, [int]$Ghidra = 1, [int]$Sdk = 1
)

Set-Location $PSScriptRoot

function Ask-YN($prompt, $def) {
    $hint = if ($def -eq 1) { "Y/n" } else { "y/N" }
    $ans = Read-Host "  $prompt [$hint]"
    if ([string]::IsNullOrWhiteSpace($ans)) { return $def }
    if ($ans -match '^(y|yes|1)$') { return 1 } else { return 0 }
}

if ([string]::IsNullOrWhiteSpace($Profile)) {
    Write-Host "=============================================="
    Write-Host "  Mobile Pentest Environment - image builder"
    Write-Host "=============================================="
    Write-Host ""
    Write-Host "  1) lean    ~2GB   Android static + Frida/objection + scanners + adb"
    Write-Host "  2) full    ~6GB+  everything"
    Write-Host "  3) custom  pick tool groups yourself"
    Write-Host ""
    $sel = Read-Host "  Selection [1/2/3] (default 2)"
    switch ($sel) { "1" { $Profile = "lean" } "3" { $Profile = "custom" } default { $Profile = "full" } }
}

$buildArgs = @("--build-arg", "PROFILE=$Profile")

if ($Profile -eq "custom") {
    Write-Host ""
    Write-Host "  Custom profile - choose tool groups:"
    $Android = Ask-YN "Android static (apktool, jadx, dex2jar, smali)" $Android
    $Ios     = Ask-YN "iOS tools (libimobiledevice, ipatool, frida-ios-dump, bagbak, fsmon)" $Ios
    $Dynamic = Ask-YN "Dynamic/instrumentation (radare2, drozer, house, medusa, RMS, frida-server)" $Dynamic
    $Recon   = Ask-YN "Recon/scanners (nuclei, semgrep, mvt, trufflehog, apkleaks)" $Recon
    $Mobsf   = Ask-YN "MobSF web framework (large)" $Mobsf
    $Ghidra  = Ask-YN "Ghidra reverse-engineering suite (large)" $Ghidra
    $Sdk     = Ask-YN "Full Android SDK / build-tools (large)" $Sdk
    $buildArgs += @(
        "--build-arg","INSTALL_ANDROID=$Android",
        "--build-arg","INSTALL_IOS=$Ios",
        "--build-arg","INSTALL_DYNAMIC=$Dynamic",
        "--build-arg","INSTALL_RECON=$Recon",
        "--build-arg","INSTALL_MOBSF=$Mobsf",
        "--build-arg","INSTALL_GHIDRA=$Ghidra",
        "--build-arg","INSTALL_SDK=$Sdk"
    )
}

if ([string]::IsNullOrWhiteSpace($Tag)) { $Tag = "mobile-pentest:$Profile" }

Write-Host ""
Write-Host "  Building image '$Tag' (profile: $Profile)"
docker build @buildArgs -t $Tag .

Write-Host ""
Write-Host "  Done. Launch it with:"
Write-Host "    docker run -it --rm -v `${PWD}:/workspace $Tag"
