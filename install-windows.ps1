<#
Links this repo folder into Adobe's per-user CEP extensions folder and
enables PlayerDebugMode (required to load an unsigned/dev CEP extension),
mirroring the manual setup already done for the macOS side of this project.

Run from an ordinary (non-admin) PowerShell prompt, from this folder:
  powershell -ExecutionPolicy Bypass -File .\install-windows.ps1
#>

param(
    [string]$RepoPath = $PSScriptRoot,
    [string]$ExtensionId = "com.sgozel.translatecheck"
)

Write-Host @"
=============================================================================
 SECURITY WARNING -- READ BEFORE CONTINUING (full detail in SECURITY.md)
=============================================================================
This installs an UNSIGNED, DEVELOPMENT Adobe CEP extension. Continuing will:

  1. Enable "PlayerDebugMode" for CSXS.9-12 for your user account. This is
     NOT scoped to this extension -- while enabled, EVERY CEP host app
     (Illustrator, InDesign, Photoshop, Premiere, ...) will load ANY
     unsigned extension it finds, from any source, with no signature
     check, until you turn it back off.
  2. The panel runs its embedded browser with --disable-web-security.
  3. API keys you paste into the panel are stored in plain text in the
     panel's local browser storage, not your OS keychain.
  4. This is unsigned, unaudited, third-party software. No warranty.

You are installing and running this entirely AT YOUR OWN RISK.
=============================================================================
"@

$confirm = Read-Host "Type 'yes' to continue"
if ($confirm -ne "yes") {
    Write-Host "Aborted -- nothing changed."
    exit 1
}

$extensionsDir = Join-Path $env:APPDATA "Adobe\CEP\extensions"
New-Item -ItemType Directory -Path $extensionsDir -Force | Out-Null

$linkPath = Join-Path $extensionsDir $ExtensionId
if (Test-Path $linkPath) {
    Write-Host "Removing existing item at $linkPath"
    Remove-Item $linkPath -Force -Recurse
}
# Directory junction, not a symlink -- doesn't need admin rights or Developer Mode.
New-Item -ItemType Junction -Path $linkPath -Target $RepoPath | Out-Null
Write-Host "Linked $RepoPath -> $linkPath"

foreach ($ver in 9, 10, 11, 12) {
    $key = "HKCU:\Software\Adobe\CSXS.$ver"
    New-Item -Path $key -Force | Out-Null
    New-ItemProperty -Path $key -Name "PlayerDebugMode" -Value "1" -PropertyType String -Force | Out-Null
}
Write-Host "PlayerDebugMode enabled for CSXS.9 through CSXS.12"
Write-Host ""
Write-Host "Restart Illustrator, then check Window > Extensions > Translate & Check."
Write-Host "To remove later: delete the junction above, and the PlayerDebugMode value under HKCU:\Software\Adobe\CSXS.N for N in 9-12."
