<#
.SYNOPSIS
  Compile-validates CyberBane MADMAX together with Cyberbane against an installed Cyberpunk 2077.

.DESCRIPTION
  Builds an isolated sandbox holding Codeware's scripts, Mod Settings (unless -NoModSettings), Cyberbane (unless
  -NoCyberbane) and MADMAX, and compiles it with scc against a private copy of the game's script cache. Nothing in the
  game folder is touched. scc often lingers after a compile error instead of exiting, so it is polled and stopped rather
  than waited on. Runs tools/check_loc.py and tools/checks.py first.

  Check all of these before a release: with Cyberbane, without it (MADMAX must compile to nothing, never break the
  install), without Mod Settings, on every game patch MADMAX claims (point -GameDir/-Cache/-Scc at the 2.31 toolchain),
  and against every Cyberbane release MADMAX says it runs on (-CyberbaneRelease <commit>: Cyberbane as it was released,
  taken from its repo). Today's Cyberbane carries every newer API call, so a call added after a release compiles against
  it and still stops every script mod for a player on that release (Corpo 1.0.0 did, with TurfHolder on 2.7.5-2.8.9).

.EXAMPLE
  ./tools/validate.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Cyberpunk 2077" -CyberbaneDir "..\CyberBane"
#>
param(
  [Parameter(Mandatory = $true)] [string]$GameDir,
  # Beside this repo when not given. Set below: Windows PowerShell has no $PSScriptRoot yet here under -File.
  [string]$CyberbaneDir = '',
  [string]$Scc = '',
  [string]$Cache = '',
  [string]$CodewareScripts = '',
  [string]$ModSettingsDir = '',
  [switch]$NoCyberbane,
  [switch]$NoModSettings,
  [string]$CyberbaneRelease = '',
  [int]$TimeoutSeconds = 240
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $CyberbaneDir) { $CyberbaneDir = Join-Path (Split-Path -Parent $root) 'CyberBane' }
$mm = Join-Path $root 'src/r6/scripts/CyberbaneMadmax'
$cb = Join-Path $CyberbaneDir 'src/r6/scripts/Cyberbane'
# Cyberbane as released at that commit, from its repo, in place of the working tree.
$snap = ''
if ($CyberbaneRelease -and -not $NoCyberbane) {
  $snap = Join-Path ([System.IO.Path]::GetTempPath()) ("madmax-cb-" + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $snap -Force | Out-Null
  $zip = Join-Path $snap 'cb.zip'
  & git -C $CyberbaneDir archive --format=zip -o $zip $CyberbaneRelease src/r6/scripts/Cyberbane
  if ($LASTEXITCODE -ne 0) { throw "git archive of Cyberbane at $CyberbaneRelease failed." }
  Expand-Archive -Path $zip -DestinationPath $snap -Force
  $cb = Join-Path $snap 'src/r6/scripts/Cyberbane'
  Write-Host "Against Cyberbane as released at $CyberbaneRelease."
}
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
# No Codeware reflection value is asked a question every object can answer (CyberBane's tools/check_reflection.py).
$reflection = Join-Path $CyberbaneDir 'tools/check_reflection.py'
if (Test-Path $reflection) {
  & python -I $reflection $mm
  if ($LASTEXITCODE -ne 0) { throw "check_reflection.py failed." }
}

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
  if ($snap -and (Test-Path $snap)) { Remove-Item $snap -Recurse -Force -ErrorAction SilentlyContinue }
}
