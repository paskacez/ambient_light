#!/usr/bin/env powershell
<#
.SYNOPSIS
    Live Test Dashboard - Real-time monitoring of BLE commands during testing
    
.DESCRIPTION
    Monitoruje i loguje komendy BLE wysyłane przez aplikacje AmbientCar
    Zbiera logi w formacie JSON Lines do analizy porównawczej
    
.PARAMETER AppType
    Typ aplikacji: 'original' lub 'new'
    
.EXAMPLE
    .\live_test_dashboard.ps1 -AppType original
#>

param(
    [ValidateSet('original', 'new')]
    [string]$AppType = 'original',
    [string]$DeviceName = "SM-G975F"
)

# Kolory terminala
$colors = @{
    Header = 'Cyan'
    Success = 'Green'
    Warning = 'Yellow'
    Error = 'Red'
    Info = 'Blue'
    Test = 'Magenta'
}

function Show-Header {
    $header = @"
╔═════════════════════════════════════════════════════════════════╗
║          🚗 LIVE TEST DASHBOARD - AMBIENTCAR                    ║
║                                                                   ║
║          Real-time BLE Command Monitoring & Logging              ║
╚═════════════════════════════════════════════════════════════════╝
"@
    Write-Host $header -ForegroundColor $colors.Header
}

function Show-TestMenu {
    Write-Host ""
    Write-Host "┌─ 📋 TESTY DOSTĘPNE ─────────────────────────────────────┐" -ForegroundColor $colors.Info
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 1: POWER (Włącz/Wyłącz)                       │"
    Write-Host "│    [1] ON                                                 │"
    Write-Host "│    [2] OFF                                                │"
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 2: COLORS (Kolory)                            │"
    Write-Host "│    [3] Red                  [4] Green                     │"
    Write-Host "│    [5] Blue                 [6] White                     │"
    Write-Host "│    [7] Custom RGB...                                      │"
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 3: BRIGHTNESS (Jasność)                       │"
    Write-Host "│    [8] Min (0%)     [9] 25%     [10] 50%                 │"
    Write-Host "│    [11] 75%        [12] Max (100%)                       │"
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 4: EFFECTS (Efekty)                           │"
    Write-Host "│    [13] Pulse      [14] Strobe    [15] Rainbow            │"
    Write-Host "│    [16] Fade       [17] Chase     [18] Custom             │"
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 5: SPEED (Prędkość)                           │"
    Write-Host "│    [19] Slow       [20] Normal    [21] Fast               │"
    Write-Host "│                                                           │"
    Write-Host "│  KATEGORIA 6: VEHICLE OPTIONS                            │"
    Write-Host "│    [22] Door Mode  [23] Garage   [24] Preset 1-N         │"
    Write-Host "│                                                           │"
    Write-Host "│  AKCJE:                                                   │"
    Write-Host "│    [S] - Start kolejny test                              │"
    Write-Host "│    [P] - Pokaż logi z bieżącego testu                    │"
    Write-Host "│    [E] - Koniec (End)                                     │"
    Write-Host "│                                                           │"
    Write-Host "└─────────────────────────────────────────────────────────┘" -ForegroundColor $colors.Info
}

function Log-BleCommand {
    param(
        [string]$TestName,
        [string]$CommandHex,
        [string]$VisualEffect,
        [string]$Status = "PENDING"
    )
    
    $logDir = ".\test_results"
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir | Out-Null
    }
    
    $dateStr = Get-Date -Format 'yyyyMMdd'
    $logFile = Join-Path $logDir "test_log_$($AppType)_$dateStr.csv"
    
    $entry = @{
        Timestamp = Get-Date -Format "HH:mm:ss"
        TestName = $TestName
        CommandHex = $CommandHex
        VisualEffect = $VisualEffect
        Status = $Status
        Application = $AppType
    }
    
    # Dodaj do CSV
    $csvEntry = "$($entry.Timestamp),$($entry.TestName),$($entry.CommandHex),$($entry.VisualEffect),$($entry.Status),$($entry.Application)"
    Add-Content -Path $logFile -Value $csvEntry
    
    return $entry
}

function Show-TestResult {
    param(
        [string]$TestName,
        [string]$CommandHex,
        [string]$VisualEffect,
        [ValidateSet('PASS', 'FAIL', 'PENDING')]
        [string]$Status = 'PENDING'
    )
    
    $statusColor = switch($Status) {
        'PASS' { $colors.Success }
        'FAIL' { $colors.Error }
        'PENDING' { $colors.Warning }
    }
    
    $statusSymbol = switch($Status) {
        'PASS' { '✅' }
        'FAIL' { '❌' }
        'PENDING' { '⏳' }
    }
    
    Write-Host ""
    Write-Host "┌─ TEST: $TestName ─────────────────────────────┐" -ForegroundColor $statusColor
    Write-Host "│ $statusSymbol Status: $Status" -ForegroundColor $statusColor
    Write-Host "│ Komenda BLE: $CommandHex" -ForegroundColor $colors.Test
    Write-Host "│ Efekt wizualny: $VisualEffect" -ForegroundColor $colors.Info
    Write-Host "└────────────────────────────────────────────────┘" -ForegroundColor $statusColor
    
    Log-BleCommand -TestName $TestName -CommandHex $CommandHex -VisualEffect $VisualEffect -Status $Status
}

# Main Loop
Show-Header

Write-Host ""
Write-Host "Aplikacja: " -NoNewline -ForegroundColor $colors.Info
Write-Host "$($AppType.ToUpper())" -ForegroundColor $colors.Test
Write-Host "Urządzenie: " -NoNewline -ForegroundColor $colors.Info
Write-Host "$DeviceName" -ForegroundColor $colors.Test
Write-Host "Data: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor $colors.Info

$testResults = @()
$testCounter = 0

while ($true) {
    Show-TestMenu
    Write-Host ""
    Write-Host "Wybierz test: " -NoNewline -ForegroundColor $colors.Warning
    $choice = Read-Host
    
    if ($choice -eq 'E') {
        Write-Host ""
        Write-Host "✅ Koniec testów aplikacji $($AppType.ToUpper())" -ForegroundColor $colors.Success
        Write-Host ""
        Write-Host "Razem testów: $testCounter" -ForegroundColor $colors.Info
        break
    }
    
    # Mapuj wybory na testy
    $testMap = @{
        '1' = @{name='Power_ON'; cmd='[07FF]'; effect='Light turns ON'}
        '2' = @{name='Power_OFF'; cmd='[07FE]'; effect='Light turns OFF'}
        '3' = @{name='Color_Red'; cmd='[06FF0000]'; effect='Red light'}
        '4' = @{name='Color_Green'; cmd='[0600FF00]'; effect='Green light'}
        '5' = @{name='Color_Blue'; cmd='[060000FF]'; effect='Blue light'}
        '6' = @{name='Color_White'; cmd='[06FFFFFF]'; effect='White light'}
        '7' = @{name='Color_Custom'; cmd='[06RRGGBB]'; effect='Custom RGB color'}
        '8' = @{name='Brightness_Min'; cmd='[0100]'; effect='Brightness at minimum'}
        '9' = @{name='Brightness_25'; cmd='[0140]'; effect='Brightness at 25%'}
        '10' = @{name='Brightness_50'; cmd='[0180]'; effect='Brightness at 50%'}
        '11' = @{name='Brightness_75'; cmd='[01C0]'; effect='Brightness at 75%'}
        '12' = @{name='Brightness_Max'; cmd='[01FF]'; effect='Brightness at maximum'}
        '13' = @{name='Effect_Pulse'; cmd='[0401]'; effect='Pulsing animation'}
        '14' = @{name='Effect_Strobe'; cmd='[0402]'; effect='Strobing effect'}
        '15' = @{name='Effect_Rainbow'; cmd='[0403]'; effect='Rainbow cycling'}
        '16' = @{name='Effect_Fade'; cmd='[0404]'; effect='Fade animation'}
        '17' = @{name='Effect_Chase'; cmd='[0405]'; effect='Chase animation'}
        '18' = @{name='Effect_Custom'; cmd='[04XX]'; effect='Custom effect'}
        '19' = @{name='Speed_Slow'; cmd='[3E10]'; effect='Slow animation speed'}
        '20' = @{name='Speed_Normal'; cmd='[3E80]'; effect='Normal animation speed'}
        '21' = @{name='Speed_Fast'; cmd='[3EFF]'; effect='Fast animation speed'}
        '22' = @{name='VehicleOpt_Door'; cmd='[30XX]'; effect='Door mode activated'}
        '23' = @{name='VehicleOpt_Garage'; cmd='[31XX]'; effect='Garage mode activated'}
        '24' = @{name='VehicleOpt_Preset'; cmd='[32XX]'; effect='Preset activated'}
    }
    
    if ($testMap.ContainsKey($choice)) {
        $test = $testMap[$choice]
        $testCounter++
        
        Write-Host ""
        Write-Host "▶ Wykonuję test: $($test.name)" -ForegroundColor $colors.Test
        Write-Host "  Poczekaj na wykonanie na telefonie..." -ForegroundColor $colors.Warning
        Write-Host "  Sprawdź efekt w samochodzie i wciśnij:" -ForegroundColor $colors.Info
        Write-Host "    [P]ass - Efekt był widoczny/poprawny" -ForegroundColor $colors.Success
        Write-Host "    [F]ail - Efekt nie działał lub był błędny" -ForegroundColor $colors.Error
        Write-Host "    [S]kip - Pomiń ten test" -ForegroundColor $colors.Warning
        Write-Host ""
        Write-Host "Wynik: " -NoNewline -ForegroundColor $colors.Info
        $result = Read-Host
        
        switch ($result.ToUpper()) {
            'P' { 
                Show-TestResult -TestName $test.name -CommandHex $test.cmd -VisualEffect $test.effect -Status 'PASS'
            }
            'F' { 
                Show-TestResult -TestName $test.name -CommandHex $test.cmd -VisualEffect $test.effect -Status 'FAIL'
            }
            'S' { 
                Write-Host "⏭️  Test pominięty" -ForegroundColor $colors.Warning
            }
            default {
                Write-Host "❓ Nieznany wynik, pokazuję jako PENDING" -ForegroundColor $colors.Warning
                Show-TestResult -TestName $test.name -CommandHex $test.cmd -VisualEffect $test.effect -Status 'PENDING'
            }
        }
    }
    elseif ($choice -eq 'P') {
        Write-Host ""
        Write-Host "📋 Logi z bieżącego testu:" -ForegroundColor $colors.Info
        $dateStr = Get-Date -Format 'yyyyMMdd'
        $logFile = ".\test_results\test_log_$($AppType)_$dateStr.csv"
        if (Test-Path $logFile) {
            Get-Content -Path $logFile | Select-Object -Last 5 | ForEach-Object {
                Write-Host $_ -ForegroundColor $colors.Info
            }
        }
    }
    else {
        Write-Host "❌ Nieznany wybór: $choice" -ForegroundColor $colors.Error
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor $colors.Header
Write-Host "TESTY ZAKOŃCZONE DLA APLIKACJI: $($AppType.ToUpper())" -ForegroundColor $colors.Success
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor $colors.Header
Write-Host ""
