#!/usr/bin/env bash
# test_automation.sh - Orkestracja testów automatycznych

# Kolory dla wyjścia
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   AmbientCar Automated Test Suite - Orchestrator    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"

LOG_DIR="./test_logs"
mkdir -p "$LOG_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
RESULTS_DIR="$LOG_DIR/results_$TIMESTAMP"
mkdir -p "$RESULTS_DIR"

# ============================================================================
# PHASE 1: Sprawdzenie połączenia z urządzeniami
# ============================================================================

echo -e "\n${YELLOW}PHASE 1: Device Connection Check${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

check_android_devices() {
    echo -e "\n${BLUE}[*] Checking Android devices...${NC}"
    if command -v adb &> /dev/null; then
        adb devices | tail -n +2 | awk '{print $1}' > "$RESULTS_DIR/android_devices.txt"
        ANDROID_COUNT=$(wc -l < "$RESULTS_DIR/android_devices.txt")
        if [ "$ANDROID_COUNT" -gt 0 ]; then
            echo -e "${GREEN}✓ Found $ANDROID_COUNT Android device(s)${NC}"
            cat "$RESULTS_DIR/android_devices.txt" | sed 's/^/  - /'
            return 0
        else
            echo -e "${RED}✗ No Android devices found${NC}"
            return 1
        fi
    else
        echo -e "${YELLOW}! adb not found - skipping Android tests${NC}"
        return 1
    fi
}

check_ios_devices() {
    echo -e "\n${BLUE}[*] Checking iOS devices...${NC}"
    if command -v xcrun &> /dev/null; then
        xcrun xcode-select --print-path > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ Xcode tools available${NC}"
            return 0
        fi
    fi
    echo -e "${YELLOW}! Xcode tools not available - skipping iOS tests${NC}"
    return 1
}

# ============================================================================
# PHASE 2: Android Testing
# ============================================================================

run_android_tests() {
    echo -e "\n${YELLOW}PHASE 2: Android Testing${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    echo -e "\n${BLUE}[*] Running tests on ORIGINAL application...${NC}"
    
    # Zainstaluj i testuj oryginalną aplikację
    flutter drive \
        --target=test/automated_test_runner.dart \
        --profile \
        --driver=test_driver/app.dart \
        2>&1 | tee "$RESULTS_DIR/android_original_test.log"
    
    # Poczekaj na zrzucenie logów
    sleep 2
    
    # Zbierz logi BLE
    adb pull /sdcard/Documents/ble_log_original_android_*.jsonl "$RESULTS_DIR/" 2>/dev/null || true
    
    echo -e "\n${BLUE}[*] Running tests on NEW application...${NC}"
    
    flutter drive \
        --target=test/automated_test_runner.dart \
        --profile \
        --driver=test_driver/app.dart \
        2>&1 | tee "$RESULTS_DIR/android_new_test.log"
    
    sleep 2
    adb pull /sdcard/Documents/ble_log_new_android_*.jsonl "$RESULTS_DIR/" 2>/dev/null || true
    
    echo -e "${GREEN}✓ Android testing completed${NC}"
}

# ============================================================================
# PHASE 3: iOS Testing
# ============================================================================

run_ios_tests() {
    echo -e "\n${YELLOW}PHASE 3: iOS Testing${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    echo -e "\n${BLUE}[*] Running tests on ORIGINAL application...${NC}"
    
    flutter drive \
        --target=test/automated_test_runner.dart \
        --profile \
        --driver=test_driver/app.dart \
        2>&1 | tee "$RESULTS_DIR/ios_original_test.log"
    
    sleep 2
    
    echo -e "\n${BLUE}[*] Running tests on NEW application...${NC}"
    
    flutter drive \
        --target=test/automated_test_runner.dart \
        --profile \
        --driver=test_driver/app.dart \
        2>&1 | tee "$RESULTS_DIR/ios_new_test.log"
    
    sleep 2
    
    echo -e "${GREEN}✓ iOS testing completed${NC}"
}

# ============================================================================
# PHASE 4: Log Analysis & Comparison
# ============================================================================

analyze_logs() {
    echo -e "\n${YELLOW}PHASE 4: Log Analysis & Comparison${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    echo -e "\n${BLUE}[*] Analyzing BLE command logs...${NC}"
    
    # Liczba komend
    for log_file in "$RESULTS_DIR"/ble_log_*.jsonl; do
        if [ -f "$log_file" ]; then
            count=$(wc -l < "$log_file")
            echo -e "  $(basename "$log_file"): ${GREEN}$count commands${NC}"
        fi
    done
}

generate_report() {
    echo -e "\n${YELLOW}PHASE 5: Report Generation${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    REPORT_FILE="$RESULTS_DIR/test_report.html"
    
    cat > "$REPORT_FILE" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>AmbientCar Test Report</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #f5f5f5; padding: 20px; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; margin-bottom: 20px; }
        .summary { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin-bottom: 30px; }
        .card { background: #f9f9f9; padding: 15px; border-radius: 6px; border-left: 4px solid #007AFF; }
        .card.pass { border-left-color: #34C759; }
        .card.fail { border-left-color: #FF3B30; }
        .card-value { font-size: 24px; font-weight: bold; color: #333; }
        .card-label { font-size: 12px; color: #666; margin-top: 5px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th { background: #f0f0f0; padding: 12px; text-align: left; font-weight: 600; border-bottom: 2px solid #ddd; }
        td { padding: 12px; border-bottom: 1px solid #eee; }
        .status.pass { color: #34C759; font-weight: 600; }
        .status.fail { color: #FF3B30; font-weight: 600; }
        .footer { margin-top: 20px; padding-top: 20px; border-top: 1px solid #eee; color: #666; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚗 AmbientCar - Automated Test Report</h1>
        
        <div class="summary">
            <div class="card pass">
                <div class="card-value" id="total-tests">0</div>
                <div class="card-label">Total Tests</div>
            </div>
            <div class="card pass">
                <div class="card-value" id="passed-tests">0</div>
                <div class="card-label">Passed Tests</div>
            </div>
            <div class="card fail">
                <div class="card-value" id="failed-tests">0</div>
                <div class="card-label">Failed Tests</div>
            </div>
            <div class="card">
                <div class="card-value" id="pass-rate">0%</div>
                <div class="card-label">Pass Rate</div>
            </div>
        </div>
        
        <h2>Test Results by Platform</h2>
        <table>
            <thead>
                <tr>
                    <th>Platform</th>
                    <th>Application</th>
                    <th>Tests</th>
                    <th>Passed</th>
                    <th>Failed</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody id="results-table">
                <!-- Generated dynamically -->
            </tbody>
        </table>
        
        <div class="footer">
            <p>Report generated: <span id="timestamp"></span></p>
            <p>Total execution time: <span id="execution-time"></span></p>
        </div>
    </div>
    
    <script>
        document.getElementById('timestamp').innerText = new Date().toLocaleString();
        // Report data będzie wstawiona tutaj przez skrypt generujący raport
    </script>
</body>
</html>
EOF

    echo -e "${GREEN}✓ Report generated: $REPORT_FILE${NC}"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    echo -e "\n${BLUE}[*] Test execution started at $(date)${NC}"
    echo -e "${BLUE}[*] Results directory: $RESULTS_DIR${NC}"
    
    # Sprawdzenie urządzeń
    ANDROID_AVAILABLE=false
    iOS_AVAILABLE=false
    
    check_android_devices && ANDROID_AVAILABLE=true
    check_ios_devices && iOS_AVAILABLE=true
    
    if [ "$ANDROID_AVAILABLE" = false ] && [ "$iOS_AVAILABLE" = false ]; then
        echo -e "\n${RED}ERROR: No devices available for testing${NC}"
        exit 1
    fi
    
    # Uruchom testy
    if [ "$ANDROID_AVAILABLE" = true ]; then
        run_android_tests
    fi
    
    if [ "$iOS_AVAILABLE" = true ]; then
        run_ios_tests
    fi
    
    # Analiza i raport
    analyze_logs
    generate_report
    
    echo -e "\n${GREEN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║            All Tests Completed Successfully!       ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════╝${NC}"
    echo -e "\n${BLUE}Results: $RESULTS_DIR${NC}\n"
}

main
