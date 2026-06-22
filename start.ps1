# vLLM Docker launcher
# Prerequisites: Docker Desktop + WSL2 + NVIDIA Container Toolkit

param(
    [int]$Port = 8000,
    [string]$Model = "Qwen/Qwen3-14B-AWQ"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  vLLM Qwen3 Docker Launcher" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Check Docker
Write-Host "`n[1/4] Checking Docker..." -ForegroundColor Yellow
try {
    docker info *>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error: Docker is not running. Please start Docker Desktop." -ForegroundColor Red
        exit 1
    }
    Write-Host "  Docker is running" -ForegroundColor Green
} catch {
    Write-Host "Error: Docker is not installed or not running." -ForegroundColor Red
    exit 1
}

# Check NVIDIA GPU
Write-Host "`n[2/4] Checking NVIDIA GPU..." -ForegroundColor Yellow
try {
    $gpu_test = docker run --rm --gpus all nvidia/cuda:12.1.0-base-ubuntu22.04 nvidia-smi 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Warning: GPU test failed, continuing anyway..." -ForegroundColor Magenta
    } else {
        Write-Host "  GPU available" -ForegroundColor Green
    }
} catch {
    Write-Host "Warning: Could not verify GPU. Ensure NVIDIA Container Toolkit is installed." -ForegroundColor Magenta
}

# Create HF cache directory
Write-Host "`n[3/4] Preparing model cache directory..." -ForegroundColor Yellow
$hf_cache = "$env:USERPROFILE\.cache\huggingface"
if (-not (Test-Path $hf_cache)) {
    New-Item -ItemType Directory -Path $hf_cache -Force | Out-Null
    Write-Host "  Created: $hf_cache" -ForegroundColor Green
} else {
    Write-Host "  Cache directory exists: $hf_cache" -ForegroundColor Green
}

# Start vLLM
Write-Host "`n[4/4] Starting vLLM service..." -ForegroundColor Yellow
Write-Host "  Model: $Model" -ForegroundColor White
Write-Host "  Port: $Port" -ForegroundColor White
Write-Host "  GPU memory utilization: 92%" -ForegroundColor White
Write-Host "  Max context: 4096 tokens" -ForegroundColor White
Write-Host ""

$env:HF_HOME = $hf_cache
$env:MODEL_NAME = $Model
$env:VLLM_PORT = $Port

docker compose -f "$PSScriptRoot\docker-compose.yml" up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  vLLM started successfully!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "API:          http://localhost:$Port/v1" -ForegroundColor Cyan
    Write-Host "Health:       http://localhost:$Port/health" -ForegroundColor Cyan
    Write-Host "Models:       http://localhost:$Port/v1/models" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Test:" -ForegroundColor Yellow
    Write-Host "  .\test.ps1" -ForegroundColor Gray
    Write-Host ""
    Write-Host "View logs:    docker logs -f vllm-qwen3-14b" -ForegroundColor Gray
    Write-Host "Stop:         docker compose -f `"$PSScriptRoot\docker-compose.yml`" down" -ForegroundColor Gray
    Write-Host "Chat UI:      python serve.py  ->  http://localhost:8080" -ForegroundColor Gray
    Write-Host ""
    Write-Host "First startup may download the model. Wait 5-15 minutes..." -ForegroundColor Magenta
} else {
    Write-Host "`nStartup failed. Check logs." -ForegroundColor Red
}
