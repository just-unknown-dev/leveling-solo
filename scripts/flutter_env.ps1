param(
  [ValidateSet('run', 'apk', 'appbundle', 'web')]
  [string]$Action = 'run',

  [string]$AppEnv,

  [ValidateSet('debug', 'profile', 'release')]
  [string]$Mode = 'debug',

  [switch]$PubGet,
  [switch]$PrintOnly
)

$ErrorActionPreference = 'Stop'

function Resolve-AppEnv {
  param([string]$InputEnv)

  if (-not [string]::IsNullOrWhiteSpace($InputEnv)) {
    $resolved = $InputEnv.Trim().ToUpperInvariant()
    if ($resolved -in @('DEV', 'UAT', 'PROD')) {
      return $resolved
    }
    throw "Invalid AppEnv '$InputEnv'. Use DEV, UAT, or PROD."
  }

  while ($true) {
    Write-Host ''
    Write-Host 'Select APP_ENV:'
    Write-Host '  1) DEV'
    Write-Host '  2) UAT'
    Write-Host '  3) PROD'
    $choice = (Read-Host 'Enter choice (1/2/3 or DEV/UAT/PROD)').Trim().ToUpperInvariant()

    switch ($choice) {
      '1' { return 'DEV' }
      '2' { return 'UAT' }
      '3' { return 'PROD' }
      'DEV' { return 'DEV' }
      'UAT' { return 'UAT' }
      'PROD' { return 'PROD' }
      default {
        Write-Host "Invalid selection '$choice'. Use 1/2/3 or DEV/UAT/PROD." -ForegroundColor Yellow
      }
    }
  }
}

$AppEnv = Resolve-AppEnv -InputEnv $AppEnv

# Ensure commands run from the repository root.
$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot

# Prefer the fvm-pinned SDK when present.
$flutter = Join-Path $repoRoot '.fvm/flutter_sdk/bin/flutter.bat'
if (-not (Test-Path $flutter)) { $flutter = 'flutter' }

function Invoke-Flutter {
  param([string[]]$FlutterArgs)
  Write-Host ("Running: flutter " + ($FlutterArgs -join ' '))
  if (-not $PrintOnly) {
    & $flutter @FlutterArgs
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  }
}

try {
  if ($PubGet) { Invoke-Flutter @('pub', 'get') }

  $envName = $AppEnv.ToLowerInvariant()
  $defineArg = "--dart-define-from-file=env/$envName.json"

  if ($Action -eq 'run') {
    $flutterArgs = @('run', $defineArg)
    if ($Mode -eq 'profile') { $flutterArgs += '--profile' }
    if ($Mode -eq 'release') { $flutterArgs += '--release' }
    Invoke-Flutter $flutterArgs
  }
  else {
    $flutterArgs = @('build', $Action, $defineArg)
    if ($Action -ne 'web') { $flutterArgs += "--$Mode" }
    elseif ($Mode -ne 'release') { $flutterArgs += "--$Mode" }

    # Release Android builds are obfuscated; the symbols stay on disk so
    # Crashlytics stack traces can be decoded (see docs/release-checklist.md).
    if ($Mode -eq 'release' -and $Action -ne 'web') {
      $flutterArgs += '--obfuscate'
      $flutterArgs += "--split-debug-info=build/symbols/$envName"
    }
    Invoke-Flutter $flutterArgs
  }
}
finally {
  Pop-Location
}
