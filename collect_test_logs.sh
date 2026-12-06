#!/bin/bash
# Test Session Recording Script
# Zbiera logi z obu telefonów podczas testów

set -e

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_DIR="test_logs/session_${TIMESTAMP}"
mkdir -p "$LOG_DIR"

echo "==================================="
echo "AmbientCar Test Session Recording"
echo "==================================="
echo "Session: $TIMESTAMP"
echo "Log directory: $LOG_DIR"
echo ""

# Funkcja do zbierania logów z Androida
collect_android_logs() {
  local device=$1
  local output_file="$LOG_DIR/android_${device}_${TIMESTAMP}.log"
  
  echo "Collecting Android logs from device: $device"
  
  # Wyczyść poprzednie logi logcat
  adb -s "$device" logcat -c
  
  # Zbieraj logi w tle
  adb -s "$device" logcat -v threadtime > "$output_file" &
  local logcat_pid=$!
  
  echo "Android logcat PID: $logcat_pid"
  echo "Logs will be saved to: $output_file"
}

# Funkcja do zbierania logów z iOS
collect_ios_logs() {
  local device=$1
  local output_file="$LOG_DIR/ios_${device}_${TIMESTAMP}.log"
  
  echo "Collecting iOS logs from device: $device"
  
  # iOS: Use Console.app lub xcrun simctl (jeśli emulator)
  # Dla fizycznego urządzenia użyj Xcode's Console
  
  echo "Note: iOS logging requires Xcode or macOS console"
  echo "Logs file location: $output_file"
}

# Funkcja do zbierania logów aplikacji Flutter
collect_app_logs() {
  echo "Flutter logs will be captured during test execution"
  
  # Testuj aplikację i zbieraj wyjście
  flutter test --verbose > "$LOG_DIR/flutter_test_${TIMESTAMP}.log" 2>&1 || true
}

# Parsuj argumenty
ANDROID_DEVICE=""
IOS_DEVICE=""
COLLECT_APP_LOGS=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --android)
      ANDROID_DEVICE="$2"
      shift 2
      ;;
    --ios)
      IOS_DEVICE="$2"
      shift 2
      ;;
    --app-logs)
      COLLECT_APP_LOGS=true
      shift
      ;;
    *)
      shift
      ;;
  esac
done

# Zbieraj logi
if [ -n "$ANDROID_DEVICE" ]; then
  collect_android_logs "$ANDROID_DEVICE"
fi

if [ -n "$IOS_DEVICE" ]; then
  collect_ios_logs "$IOS_DEVICE"
fi

if [ "$COLLECT_APP_LOGS" = true ]; then
  collect_app_logs
fi

echo ""
echo "==================================="
echo "Test session ready"
echo "Press Ctrl+C to stop logging"
echo "==================================="
echo ""

# Czekaj na zakończenie przez użytkownika
wait

# Zakończ logcat dla Androida
if [ -n "$ANDROID_DEVICE" ]; then
  adb -s "$ANDROID_DEVICE" logcat -c
  echo "Android logging stopped"
fi

echo "Test session saved to: $LOG_DIR"
ls -lah "$LOG_DIR"
