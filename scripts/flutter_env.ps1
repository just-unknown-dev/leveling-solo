param(
  [ValidateSet('run', 'apk')]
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

try {
  if ($PubGet) {
    Write-Host 'Running: flutter pub get'
    if (-not $PrintOnly) {
      & flutter pub get
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
  }

  $defineArg = "--dart-define=APP_ENV=$AppEnv"

  if ($Action -eq 'run') {
    $args = @('run', $defineArg)
    if ($Mode -eq 'profile') { $args += '--profile' }
    if ($Mode -eq 'release') { $args += '--release' }

    Write-Host ("Running: flutter " + ($args -join ' '))
    if (-not $PrintOnly) {
      & flutter @args
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
  }

  if ($Action -eq 'apk') {
    $args = @('build', 'apk', $defineArg)
    if ($Mode -eq 'debug') { $args += '--debug' }
    if ($Mode -eq 'profile') { $args += '--profile' }
    if ($Mode -eq 'release') { $args += '--release' }

    Write-Host ("Running: flutter " + ($args -join ' '))
    if (-not $PrintOnly) {
      & flutter @args
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
  }
}
finally {
  Pop-Location
}
