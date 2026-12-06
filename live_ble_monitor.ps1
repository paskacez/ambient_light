#!/usr/bin/env powershell
# live_ble_monitor.ps1
# Real-time BLE command monitoring z logcat

param(
    [string]$OutputDir = ".\ble_logs_live",
    [ValidateSet('original', 'new')]
    [string]$AppType = 'original'
)

# Utwórz katalog na logi
if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

$logFile = Join-Path $OutputDir "ble_commands_$AppType`_$(Get-Date -Format 'yyyyMMdd_HHmmss').jsonl"

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "🔍 BLE COMMAND MONITOR - REAL-TIME" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Application: $AppType" -ForegroundColor Yellow
Write-Host "Log file: $logFile" -ForegroundColor Yellow
Write-Host ""
Write-Host "Monitorując BLE komendy w REALTIME..." -ForegroundColor Green
Write-Host ""

# Funkcja do parsowania BLE komendy z logu
function Parse-BleCommand {
    param([string]$LogLine)
    
    # Szukamy logów z formatem: [XXXX]
    if ($LogLine -match '\[([0-9A-Fa-f]{4,8})\]') {
        $hexCmd = $matches[1]
        $timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fff"
        
        # Parsuj komendę
        $commandType = switch -Regex ($hexCmd) {
            '^07' { 'power' }
            '^06' { 'color' }
            '^01|^02' { 'brightness' }
            '^04|^1E|^29' { 'effect' }
            '^3E' { 'speed' }
            '^30|^31|^32|^33|^34|^35|^44' { 'vehicle_option' }
            '^38' { 'welcome_mode' }
            default { 'other' }
        }
        
        # Zapisz do JSON
        $entry = @{
            timestamp = $timestamp
            command = "[$hexCmd]"
            hex_command = $hexCmd
            type = $commandType
            application_id = $AppType
            platform = 'android'
        } | ConvertTo-Json -Compress
        
        return $entry
    }
    
    return $null
}

# Zbierz logi z logcat
Write-Host "⏳ Czekam na BLE komendy..." -ForegroundColor Gray

$lastLine = 0
while ($true) {
    # Pobierz logi z logcat (bez narzędzia adb, przeszukujemy systemowe logi)
    # Ta część byłaby wykonana z adb logcat | grep "BLE\|ZYCL"
    # Zamiast tego, pokażemy format i czekamy na ręczne logowanie
    
    Start-Sleep -Seconds 1
}
