# scripts/up.ps1
$ErrorActionPreference = "Stop"

Write-Host "[compose] starting..." -ForegroundColor Cyan
docker compose up -d --build

Write-Host "[wait] waiting for ide health=healthy ..." -ForegroundColor Yellow
do {
  Start-Sleep -Seconds 2
  try {
    $state = docker inspect --format='{{.State.Health.Status}}' java-ide
  } catch {
    $state = ""
  }
} until ($state -eq "healthy")

# IDE とアプリを開く（必要なら片方だけでもOK）
Start-Process "http://localhost:8443/?folder=/home/dev/workspace"
Start-Process "http://localhost:8080/"

Write-Host "[done] browser opened." -ForegroundColor Green