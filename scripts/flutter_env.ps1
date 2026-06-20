param(
  [ValidateSet('run', 'apk')]
  [string]$Action = 'run',

  [ValidateSet('DEV', 'UAT', 'PROD')]
  [string]$AppEnv = 'DEV',

  [ValidateSet('debug', 'profile', 'release')]
  [string]$Mode = 'debug',

  [switch]$PubGet,
  [switch]$PrintOnly
)

$ErrorActionPreference = 'Stop'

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
