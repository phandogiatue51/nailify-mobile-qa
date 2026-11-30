# ==============================================================================
# Nailify Mobile Automation Test Runner (PowerShell for Windows)
# ==============================================================================

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "💅 Nailify Mobile Automation Test Runner (Maestro)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check ADB connection
try {
    $devices = adb devices
    Write-Host $devices -ForegroundColor Gray
} catch {
    Write-Warning "ADB is not found in PATH. Make sure Android platform-tools is configured."
}

# 2. Ensure artifacts folder exists
if (-not (Test-Path "artifacts/reports")) {
    New-Item -ItemType Directory -Path "artifacts/reports" -Force | Out-Null
}

$flows = @(
    @{ Name = "01_auth_flow.yaml"; Output = "auth-report.xml" },
    @{ Name = "02_search_and_filter.yaml"; Output = "discovery-report.xml" },
    @{ Name = "03_booking_appointment.yaml"; Output = "booking-report.xml" }
)

$i = 1
foreach ($flow in $flows) {
    Write-Host "🚀 [$i/$($flows.Count)] Running $($flow.Name)..." -ForegroundColor Yellow
    $flowPath = "automation/flows/$($flow.Name)"
    $reportPath = "artifacts/reports/$($flow.Output)"

    maestro test $flowPath --format junit --output $reportPath
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Flow $($flow.Name) encountered failures."
    }
    $i++
}

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "✅ Automation Suite Run Complete!" -ForegroundColor Green
Write-Host "📁 Reports generated in artifacts/reports/" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
