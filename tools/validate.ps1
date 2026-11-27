<#
.SYNOPSIS
  Compile-validates CyberBane MADMAX together with Cyberbane against an installed Cyberpunk 2077.

.DESCRIPTION
  Builds an isolated sandbox holding Codeware's scripts, Mod Settings (unless -NoModSettings), Cyberbane (unless
  -NoCyberbane) and MADMAX, and compiles it with scc against a private copy of the game's script cache. Nothing in the
  game folder is touched. scc often lingers after a compile error instead of exiting, so it is polled and stopped rather
  than waited on. Runs tools/check_loc.py and tools/checks.py first.

  Check all four before a release: with Cyberbane, without it (MADMAX must compile to nothing, never break the install),
  without Mod Settings, and on every game patch MADMAX claims (point -GameDir/-Cache/-Scc at the 2.31 toolchain).

.EXAMPLE
  ./tools/validate.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Cyberpunk 2077" -CyberbaneDir "..\CyberBane"
#>
param(
  [Parameter(Mandatory = $true)] [string]$GameDir,
  [string]$CyberbaneDir = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'CyberBane'),
  [string]$Scc = '',
  [string]$Cache = '',
  [string]$CodewareScripts = '',
  [string]$ModSettingsDir = '',
  [switch]$NoCyberbane,
  [switch]$NoModSettings,
  [int]$TimeoutSeconds = 240
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$mm = Join-Path $root 'src/r6/scripts/CyberbaneMadmax'
$cb = Join-Path $CyberbaneDir 'src/r6/scripts/Cyberbane'
if (-not $Scc) { $Scc = Join-Path $GameDir 'engine/tools/scc.exe' }
if (-not $Cache) { $Cache = Join-Path $GameDir 'r6/cache/final.redscripts' }
if (-not $CodewareScripts) { $CodewareScripts = Join-Path $GameDir 'red4ext/plugins/Codeware/Scripts' }
if (-not $ModSettingsDir) { $ModSettingsDir = Join-Path $GameDir 'red4ext/plugins/mod_settings' }

$needed = @($Scc, $Cache, $CodewareScripts, $mm)
if (-not $NoCyberbane) { $needed += $cb }
if (-not $NoModSettings) { $needed += $ModSettingsDir }
foreach ($p in $needed) {
  if (-not (Test-Path $p)) { throw "Required path not found: $p" }
}

& python -I (Join-Path $PSScriptRoot 'check_loc.py')
if ($LASTEXITCODE -ne 0) { throw "Localization check failed." }
& python -I (Join-Path $PSScriptRoot 'checks.py')
if ($LASTEXITCODE -ne 0) { throw "A build check failed (removed scripts, abilities, wraps, talk ids or settings)." }

$sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ("madmax-validate-" + [Guid]::NewGuid().ToString('N'))
$scripts = Join-Path $sandbox 'scripts'
try {
  New-Item -ItemType Directory -Path $scripts -Force | Out-Null
  Copy-Item $CodewareScripts (Join-Path $scripts 'Codeware') -Recurse
  if (-not $NoModSettings) {
    New-Item -ItemType Directory -Path (Join-Path $scripts 'mod_settings') -Force | Out-Null
    Copy-Item (Join-Path $ModSettingsDir '*.reds') (Join-Path $scripts 'mod_settings')
  }
  if (-not $NoCyberbane) { Copy-Item $cb (Join-Path $scripts 'Cyberbane') -Recurse }
  Copy-Item $mm (Join-Path $scripts 'CyberbaneMadmax') -Recurse
  $base = Join-Path $sandbox 'base.redscripts'
  Copy-Item $Cache $base
  $out = Join-Path $sandbox 'out.redscripts'
  $log = Join-Path $sandbox 'scc.out'

  Write-Host "Compiling (Cyberbane: $(-not $NoCyberbane), Mod Settings: $(-not $NoModSettings)) against $Cache ..."
  $proc = Start-Process -FilePath $Scc -ArgumentList @('-compile', "`"$scripts`"", '-outputCacheFile', "`"$out`"", "`"$base`"") `
    -WorkingDirectory $sandbox -RedirectStandardOutput $log -RedirectStandardError (Join-Path $sandbox 'scc.err') `
    -PassThru -NoNewWindow
  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 500
    if ((Test-Path $out) -and ((Get-Item $out).Length -gt 0)) { Start-Sleep -Seconds 1; break }
    if ($proc.HasExited) { break }
    if ((Test-Path $log) -and (Select-String -Path $log -Pattern 'ERROR' -Quiet)) {
      $before = (Get-Item $log).Length; Start-Sleep -Seconds 8
      if ((Get-Item $log).Length -eq $before) { break }
    }
  }
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }

  $problems = @()
  if (Test-Path $log) { $problems = Select-String -Path $log -Pattern 'ERROR|WARN|UNRESOLVED|NO_MATCHING' }
  foreach ($p in $problems) { Write-Host $p.Line }
  if ((Test-Path $out) -and ((Get-Item $out).Length -gt 0)) {
    Write-Host "`nOK: compiles cleanly." -ForegroundColor Green
  } else {
    throw "Compilation failed (no output produced). See the errors above."
  }
}
finally {
  if (Test-Path $sandbox) { Remove-Item $sandbox -Recurse -Force -ErrorAction SilentlyContinue }
}
