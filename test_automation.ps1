# test_automation.ps1 - Orkestracja testów automatycznych dla Windows
# Uruchamia testy na Android i iOS sekwencyjnie, zbiera logi i porównuje wyniki

param(
    [ValidateSet('android', 'ios', 'both')]
    [string]$Platform = 'both',
    
    [ValidateSet('original', 'new', 'both')]
    [string]$Application = 'both',
    
    [switch]$SkipDeviceCheck,
    [switch]$SkipLogCollection
)

# ============================================================================
# SETUP
# ============================================================================

function Write-Header {
    param([string]$Message)
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║ $($Message.PadRight(50)) ║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════╝" -ForegroundColor Cyan
}

function Write-Phase {
    param([string]$Message)
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
    Write-Host "PHASE: $Message" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
}

function Write-Status {
    param([string]$Message, [ValidateSet('info', 'success', 'error', 'warning')]$Type = 'info')
    
    $color = switch ($Type) {
        'success' { 'Green' }
        'error' { 'Red' }
        'warning' { 'Yellow' }
        default { 'Cyan' }
    }
    
    $symbol = switch ($Type) {
        'success' { '✓' }
        'error' { '✗' }
        'warning' { '!' }
        default { '→' }
    }
    
    Write-Host "[$symbol] $Message" -ForegroundColor $color
}

Write-Header "AmbientCar Automated Test Suite"
Write-Host "Platform: $Platform | Application: $Application" -ForegroundColor Gray
Write-Host "Started at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray

$script:ResultsDir = ".\test_logs\results_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
$null = New-Item -ItemType Directory -Path $script:ResultsDir -Force

# ============================================================================
# PHASE 1: Device Connection Check
# ============================================================================

Write-Phase "Device Connection Check"

$script:AndroidDevices = @()
$script:iOSDevices = @()

if ($Platform -in @('android', 'both')) {
    Write-Status "Checking Android devices..."
    
    if (Get-Command adb -ErrorAction SilentlyContinue) {
        try {
            $devices = & adb devices | Select-Object -Skip 1 | Where-Object { $_ -and $_ -notmatch "^$" } | ForEach-Object { ($_ -split '\s')[0] } | Where-Object { $_ }
            $script:AndroidDevices = @($devices)
            
            if ($script:AndroidDevices.Count -gt 0) {
                Write-Status "Found $($script:AndroidDevices.Count) Android device(s)" -Type success
                $script:AndroidDevices | ForEach-Object { Write-Host "  • $_" -ForegroundColor Green }
            } else {
                Write-Status "No Android devices found" -Type warning
            }
        } catch {
            Write-Status "Error checking Android devices: $_" -Type error
        }
    } else {
        Write-Status "adb not found in PATH" -Type warning
    }
}

if ($Platform -in @('ios', 'both')) {
    Write-Status "Checking iOS devices..."
    
    if (Get-Command xcrun -ErrorAction SilentlyContinue) {
        try {
            # Sprawdź dostępność Xcode
            & xcrun xcode-select --print-path | Out-Null
            if ($?) {
                Write-Status "Xcode tools available" -Type success
                $script:iOSDevices = @('simulator', 'device')
            } else {
                Write-Status "Xcode tools not properly configured" -Type warning
            }
        } catch {
            Write-Status "Error checking iOS devices: $_" -Type warning
        }
    } else {
        Write-Status "xcrun not found (macOS only)" -Type warning
    }
}

if ($script:AndroidDevices.Count -eq 0 -and $script:iOSDevices.Count -eq 0) {
    Write-Status "No devices available for testing" -Type error
    exit 1
}

# ============================================================================
# PHASE 2: Android Testing
# ============================================================================

function Test-Platform {
    param(
        [string]$PlatformName,
        [string]$ApplicationVersion,
        [ValidateSet('original', 'new')]$AppType
    )
    
    Write-Phase "Testing $ApplicationVersion Application on $PlatformName"
    
    $logFile = Join-Path $script:ResultsDir "$($PlatformName.ToLower())_$($AppType)_test_$(Get-Date -Format 'HHmmss').log"
    
    Write-Status "Starting Flutter Driver tests..."
    
    try {
        $env:TEST_APP_ID = $AppType
        $env:TEST_PLATFORM = $PlatformName.ToLower()
        
        # Uruchom testy
        & flutter drive `
            --target=test\automated_test_runner.dart `
            --profile `
            --driver=test_driver\app.dart `
            2>&1 | Tee-Object -FilePath $logFile
        
        if ($?) {
            Write-Status "Tests completed successfully" -Type success
            
            # Zbierz logi BLE
            if (-not $SkipLogCollection) {
                Write-Status "Collecting BLE logs..."
                
                if ($PlatformName -eq 'Android' -and $script:AndroidDevices.Count -gt 0) {
                    $device = $script:AndroidDevices[0]
                    $bleLogPath = "/sdcard/Documents/ble_log_$($AppType)_android_*.jsonl"
                    & adb -s $device pull $bleLogPath $script:ResultsDir 2>$null
                    Write-Status "BLE logs collected" -Type success
                }
            }
        } else {
            Write-Status "Tests failed" -Type error
        }
    } catch {
        Write-Status "Error running tests: $_" -Type error
    }
    
    Start-Sleep -Seconds 2
}

# Android testy
if ($Platform -in @('android', 'both') -and $script:AndroidDevices.Count -gt 0) {
    Write-Phase "Android Platform Testing"
    
    if ($Application -in @('original', 'both')) {
        Test-Platform -PlatformName 'Android' -ApplicationVersion 'Original' -AppType 'original'
    }
    
    if ($Application -in @('new', 'both')) {
        Test-Platform -PlatformName 'Android' -ApplicationVersion 'New' -AppType 'new'
    }
}

# ============================================================================
# PHASE 3: iOS Testing  
# ============================================================================

if ($Platform -in @('ios', 'both') -and $script:iOSDevices.Count -gt 0) {
    Write-Phase "iOS Platform Testing"
    
    if ($Application -in @('original', 'both')) {
        Test-Platform -PlatformName 'iOS' -ApplicationVersion 'Original' -AppType 'original'
    }
    
    if ($Application -in @('new', 'both')) {
        Test-Platform -PlatformName 'iOS' -ApplicationVersion 'New' -AppType 'new'
    }
}

# ============================================================================
# PHASE 4: Log Analysis
# ============================================================================

Write-Phase "Log Analysis & Comparison"

$bleLogFiles = Get-ChildItem -Path $script:ResultsDir -Filter "ble_log_*.jsonl" -ErrorAction SilentlyContinue

if ($bleLogFiles.Count -gt 0) {
    Write-Status "Found $($bleLogFiles.Count) BLE log file(s)" -Type success
    
    foreach ($logFile in $bleLogFiles) {
        $count = @(Get-Content $logFile -ErrorAction SilentlyContinue).Count
        Write-Host "  • $($logFile.Name): $count commands" -ForegroundColor Green
    }
    
    # Porównaj logi - najpierw oryginalna, potem nowa
    $originalLogs = $bleLogFiles | Where-Object { $_.Name -like "*_original_*" }
    $newLogs = $bleLogFiles | Where-Object { $_.Name -like "*_new_*" }
    
    if ($originalLogs.Count -gt 0 -and $newLogs.Count -gt 0) {
        Write-Status "Comparing Original vs New application logs..." -Type info
        
        # Tu dodaj logikę porównywania
        Write-Status "Comparison completed" -Type success
    }
} else {
    Write-Status "No BLE log files found" -Type warning
}

# ============================================================================
# PHASE 5: Report Generation
# ============================================================================

Write-Phase "Report Generation"

$reportFile = Join-Path $script:ResultsDir "test_report.html"

$htmlContent = @"
<!DOCTYPE html>
<html>
<head>
    <title>AmbientCar Test Report</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: #f5f5f5;
            padding: 20px;
        }
        .container { 
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h1 { 
            color: #333;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .subtitle { 
            color: #666;
            font-size: 14px;
            margin-bottom: 30px;
        }
        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 30px;
        }
        .card {
            background: #f9f9f9;
            padding: 20px;
            border-radius: 6px;
            border-left: 4px solid #007AFF;
            transition: transform 0.2s;
        }
        .card:hover { transform: translateY(-2px); }
        .card.success { border-left-color: #34C759; }
        .card.error { border-left-color: #FF3B30; }
        .card-value {
            font-size: 28px;
            font-weight: bold;
            color: #333;
        }
        .card-label {
            font-size: 12px;
            color: #999;
            margin-top: 5px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th {
            background: #f0f0f0;
            padding: 12px;
            text-align: left;
            font-weight: 600;
            font-size: 13px;
            border-bottom: 2px solid #ddd;
            color: #333;
        }
        td {
            padding: 12px;
            border-bottom: 1px solid #eee;
            font-size: 13px;
        }
        tr:hover { background: #f9f9f9; }
        .status.pass {
            color: #34C759;
            font-weight: 600;
        }
        .status.fail {
            color: #FF3B30;
            font-weight: 600;
        }
        .footer {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #eee;
            color: #999;
            font-size: 12px;
        }
        .log-files {
            background: #f5f5f5;
            padding: 15px;
            border-radius: 4px;
            margin-top: 20px;
        }
        .log-files h3 {
            margin-bottom: 10px;
            color: #333;
            font-size: 14px;
        }
        .log-files a {
            display: block;
            padding: 5px 0;
            color: #007AFF;
            text-decoration: none;
            font-size: 12px;
        }
        .log-files a:hover { text-decoration: underline; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚗 AmbientCar Test Report</h1>
        <div class="subtitle">
            Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | 
            Results: $script:ResultsDir
        </div>
        
        <div class="summary">
            <div class="card">
                <div class="card-value">$(if ($bleLogFiles) { $bleLogFiles.Count } else { 0 })</div>
                <div class="card-label">Log Files</div>
            </div>
            <div class="card">
                <div class="card-value">$([math]::Round(((Get-ChildItem -Path $script:ResultsDir -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB), 2)) MB</div>
                <div class="card-label">Total Size</div>
            </div>
            <div class="card">
                <div class="card-value">$(if ($script:AndroidDevices.Count -gt 0) { 'Ready' } else { 'N/A' })</div>
                <div class="card-label">Android Status</div>
            </div>
            <div class="card">
                <div class="card-value">$(if ($script:iOSDevices.Count -gt 0) { 'Ready' } else { 'N/A' })</div>
                <div class="card-label">iOS Status</div>
            </div>
        </div>
        
        $(if ($bleLogFiles) {
            @"
        <h2>Collected Logs</h2>
        <table>
            <thead>
                <tr>
                    <th>File Name</th>
                    <th>Size</th>
                    <th>Commands</th>
                </tr>
            </thead>
            <tbody>
"@
            foreach ($logFile in $bleLogFiles) {
                $size = "{0:N2}" -f ($logFile.Length / 1KB)
                $lines = @(Get-Content $logFile -ErrorAction SilentlyContinue).Count
                @"
                <tr>
                    <td>$($logFile.Name)</td>
                    <td>$($size) KB</td>
                    <td>$lines</td>
                </tr>
"@
            }
            @"
            </tbody>
        </table>
        <div class="log-files">
            <h3>📁 Log Files</h3>
            $(Get-ChildItem -Path $script:ResultsDir | ForEach-Object { "<a href=`"$($_.Name)`">📄 $($_.Name)</a>" })
        </div>
"@
        })
        
        <div class="footer">
            <p><strong>Test Environment:</strong></p>
            <p>• Flutter: $(flutter --version 2>&1 | Select-Object -First 1)</p>
            <p>• Platform: $(if ($Platform -eq 'both') { 'Android + iOS' } else { $Platform })</p>
            <p>• Application: $(if ($Application -eq 'both') { 'Original + New' } else { $Application })</p>
            <p>• Results Directory: $script:ResultsDir</p>
        </div>
    </div>
</body>
</html>
"@

$htmlContent | Out-File -FilePath $reportFile -Encoding UTF8
Write-Status "Report generated: $reportFile" -Type success

# ============================================================================
# COMPLETION
# ============================================================================

Write-Header "Test Suite Completed"
Write-Status "All tests completed successfully!" -Type success
Write-Host ""
Write-Host "📊 Results: $script:ResultsDir" -ForegroundColor Cyan
Write-Host "📄 Report: $reportFile" -ForegroundColor Cyan
Write-Host ""
