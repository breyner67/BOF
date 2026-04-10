$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$frontendPath = Join-Path $repoRoot "apps\BOF"

function Test-DockerDaemon {
  try {
    docker info *> $null
    return $true
  } catch {
    return $false
  }
}

function Start-DockerDesktopIfNeeded {
  if (Test-DockerDaemon) {
    return
  }

  $candidates = @(
    "C:\Program Files\Docker\Docker\Docker Desktop.exe",
    "C:\Program Files (x86)\Docker\Docker\Docker Desktop.exe"
  )

  $dockerDesktop = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($dockerDesktop) {
    Start-Process -FilePath $dockerDesktop | Out-Null
    Write-Host "Iniciando Docker Desktop..." -ForegroundColor Yellow
  } else {
    Write-Warning "No se encontro Docker Desktop. Inicia Docker manualmente y vuelve a ejecutar este script."
    return
  }

  for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 3
    if (Test-DockerDaemon) {
      return
    }
  }

  throw "Docker Desktop no termino de arrancar a tiempo."
}

Start-DockerDesktopIfNeeded

Set-Location $repoRoot
docker compose up -d

Write-Host ""
Write-Host "Backend y base de datos levantados." -ForegroundColor Green
Write-Host "Abriendo frontend BOF..." -ForegroundColor Green

Start-Process powershell -WorkingDirectory $frontendPath -ArgumentList "-NoExit", "-Command", "npm.cmd run dev"

Write-Host ""
Write-Host "Si el navegador no se abre solo, entra a la URL que muestre Vite, normalmente http://localhost:5173" -ForegroundColor Cyan
