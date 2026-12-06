# Test Session Recording Script dla Windows
# Zbiera logi z obu telefonów podczas testów

param(
    [string]$AndroidDevice,
    [string]$IosDevice,
    [switch]$AppLogs,
    [switch]$ClearLogs
)

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logDir = "test_logs\session_$timestamp"

# Utwórz katalog logów
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir | Out-Null
}

Write-Host "=================================="
Write-Host "AmbientCar Test Session Recording"
Write-Host "=================================="
Write-Host "Session: $timestamp"
Write-Host "Log directory: $logDir"
Write-Host ""

# Funkcja do zbierania logów Android
function Collect-AndroidLogs {
    param([string]$Device)
    
    if ([string]::IsNullOrEmpty($Device)) {
        $devices = adb devices | Select-Object -Skip 1 | Where-Object { $_ -match 'device$' } | ForEach-Object { $_.Split()[0] }
        if ($devices) {
            $Device = $devices[0]
        } else {
            Write-Host "Brak urządzeń Android!" -ForegroundColor Red
            return
        }
    }
    
    $outputFile = "$logDir\android_${Device}_$timestamp.log"
    Write-Host "Zbieranie logów Android z urządzenia: $Device"
    
    # Wyczyść poprzednie logi
    & adb -s $Device logcat -c
    
    # Zbieraj logi
    Write-Host "Zbieranie logów do: $outputFile"
    $logcatProcess = Start-Process -FilePath adb -ArgumentList "-s $Device logcat -v threadtime" -RedirectStandardOutput $outputFile -NoNewWindow -PassThru
    
    Write-Host "Android logcat PID: $($logcatProcess.Id)"
    return $logcatProcess.Id
}

# Funkcja do zbierania logów iOS
function Collect-IosLogs {
    param([string]$Device)
    
    $outputFile = "$logDir\ios_${Device}_$timestamp.log"
    Write-Host "Zbieranie logów iOS z urządzenia: $Device"
    Write-Host "Uwaga: Logowanie iOS wymaga Xcode lub macOS Console"
    
    # Spróbuj użyć xcrun jeśli jest dostępny
    if (Get-Command xcrun -ErrorAction SilentlyContinue) {
        Write-Host "Zbieranie logów do: $outputFile"
        # iOS logging - zależy od setup
    } else {
        Write-Host "xcrun nie znalezione. iOS logging nie jest możliwy z Windows" -ForegroundColor Yellow
    }
}

# Funkcja do zbierania logów Flutter
function Collect-FlutterLogs {
    Write-Host "Uruchamianie testów Flutter..."
    $testOutputFile = "$logDir\flutter_test_$timestamp.log"
    
    # Uruchom testy Flutter
    flutter test --verbose 2>&1 | Tee-Object -FilePath $testOutputFile
}

# Zbieraj logi
if ([string]::IsNullOrEmpty($AndroidDevice) -and [string]::IsNullOrEmpty($IosDevice) -and -not $AppLogs) {
    # Domyślnie szukaj Android
    Write-Host "Szukanie urządzeń Android..."
    $androidPid = Collect-AndroidLogs ""
} else {
    if (-not [string]::IsNullOrEmpty($AndroidDevice)) {
        $androidPid = Collect-AndroidLogs $AndroidDevice
    }
    
    if (-not [string]::IsNullOrEmpty($IosDevice)) {
        Collect-IosLogs $IosDevice
    }
}

if ($AppLogs) {
    Collect-FlutterLogs
}

Write-Host ""
Write-Host "=================================="
Write-Host "Sesja testowa gotowa"
Write-Host "Trwa zbieranie logów..."
Write-Host "=================================="
Write-Host ""

# Funkcja do czyszczenia
function Stop-Logging {
    Write-Host ""
    Write-Host "Zatrzymywanie logowania..."
    
    if ($androidPid) {
        try {
            Stop-Process -Id $androidPid -ErrorAction SilentlyContinue
            Write-Host "Logowanie Android zatrzymane"
        } catch {}
    }
    
    Write-Host "Sesja testowa zapisana do: $logDir"
    Get-ChildItem -Path $logDir -Recurse | Select-Object FullName, Length, LastWriteTime | Format-Table
}

# Rejestruj Ctrl+C handler
$null = Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action { Stop-Logging }

# Czekaj na przerwanie
while ($true) {
    Start-Sleep -Seconds 1
}
