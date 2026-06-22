# vLLM stop script
Write-Host "Stopping vLLM service..." -ForegroundColor Yellow

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
docker compose -f "$scriptDir\docker-compose.yml" down

if ($LASTEXITCODE -eq 0) {
    Write-Host "vLLM service stopped" -ForegroundColor Green
} else {
    Write-Host "Failed to stop service" -ForegroundColor Red
}
