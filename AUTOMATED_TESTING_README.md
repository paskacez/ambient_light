cd C:\Projects\ambient_light# 🤖 AmbientCar - Automated Testing System

## 📋 Overview

Kompletny system automatyzacji testów porównawczych aplikacji AmbientCar (oryginalna vs nowa) na platformach Android i iOS. System automatycznie steruje oboma aplikacjami i zbiera logi BLE (Bluetooth Low Energy) do porównania.

**Status: ✅ Gotowy do użytku**

## 🎯 Co robi system?

```
┌─────────────────────────────────────────────────────────────┐
│                    Automation Flow                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Laptop (Windows/macOS/Linux)                              │
│      ↓                                                       │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Test Orchestrator                                   │   │
│  │  ├─ Inicjalizacja (sprawdzenie urządzeń)            │   │
│  │  ├─ Faza 1: Testy Android (Original + New app)      │   │
│  │  ├─ Faza 2: Testy iOS (Original + New app)          │   │
│  │  ├─ Zbieranie logów BLE                             │   │
│  │  └─ Porównanie i generowanie raportów               │   │
│  └─────────────────────────────────────────────────────┘   │
│      ↓                       ↓                              │
│  USB/ADB          WiFi/Wireless                            │
│      ↓                       ↓                              │
│  ┌────────────┐           ┌────────────┐                  │
│  │  Android   │           │   iOS      │                  │
│  │  Phone     │           │  Phone     │                  │
│  │            │           │            │                  │
│  │ App 1 →    │           │  → App 1   │                  │
│  │ App 2 →    │           │  → App 2   │                  │
│  └──────┬─────┘           └──────┬─────┘                  │
│         │          BLE           │                         │
│         └────────────┬───────────┘                         │
│                      ↓                                      │
│              ZYCL Controller                               │
│         (Sterownik oświetlenia)                            │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 🛠️ Wymagania

### Hardware
- ✅ Laptop z systemem operacyjnym (Windows/macOS/Linux)
- ✅ 2 Telefony (Android + iOS) z USB
- ✅ Sterownik ZYCL podłączony BLE
- ✅ Obie aplikacje (oryginalna i nowa) zainstalowane na telefonach

### Software
- ✅ Flutter 3.50+ (sprawdź: `flutter --version`)
- ✅ Dart SDK (w zestawie z Flutter)
- ✅ adb (Android SDK) - dla Android
- ✅ Xcode tools - dla iOS (macOS only)
- ✅ Python 3.8+ (opcjonalnie - do dodatkowych analiz)

### Połączenia
- ✅ USB debugging włączony na obu telefonach
- ✅ Bluetooth włączony i połączony ze sterownikiem ZYCL
- ✅ WiFi (opcjonalnie) do szybszego przesyłania plików

## 📦 Komponenty Systemu

### 1. **BLE Logger** (`lib/services/test_logger.dart`)
Zaawansowany logger, który:
- Zbiera wszystkie komendy BLE wysłane do sterownika
- Zapisuje timestamp, typ komendy i parsowane dane
- Format JSON Lines (łatwy do analizy)
- Separuje logi dla każdej aplikacji i platformy

**Dostępne metody:**
```dart
testLogger.logPowerCommand(bool enabled)
testLogger.logColorCommand(int r, int g, int b, {String zone = 'all'})
testLogger.logBrightnessCommand(String channel, int level)
testLogger.logEffectCommand(String effectType, int effectId)
testLogger.logSpeedCommand(int speed)
testLogger.logVehicleOptionCommand(int command, bool enabled)
```

### 2. **Automated Test Runner** (`test/automated_test_runner.dart`)
Zestaw testów Flutter Driver, które:
- Sterują interfejsem aplikacji automatycznie
- Uruchamiają się sekwencyjnie dla każdej platformy
- Obsługują 112 scenariuszy testowych (56 test-cases × 2 aplikacje)
- Zbierają logi BLE podczas testów

**Kategorie testów:**
- 🔌 Zasilanie (Power) - 8 testów
- 🌈 Kolory (Colors) - 20 testów
- ☀️ Jasność (Brightness) - 12 testów
- ✨ Efekty (Effects) - 36 testów
- ⚡ Prędkość (Speed) - 8 testów
- 🚗 Ustawienia pojazdu (Vehicle Options) - 14 testów
- 👋 Tryby powitania (Welcome Modes) - 8 testów

### 3. **Test Orchestrator** (PowerShell/Bash)
Skript orkestrujący cały proces:
- **Windows:** `test_automation.ps1`
- **Unix/macOS:** `test_automation.sh`

Funkcje:
- Sprawdzenie dostępności urządzeń
- Sekwencyjne uruchamianie testów
- Zbieranie logów z telefonów
- Generowanie HTML raportów

### 4. **BLE Log Comparator** (`compare_ble_logs.dart`)
Narzędzie do porównywania logów:
- Porównuje komendy BLE z obu aplikacji
- Identyfikuje różnice (extra commands, missing commands, mismatches)
- Generuje raport HTML z wizualizacją
- Oblicza pass rate

## 🚀 Quick Start

### Krok 1: Przygotowanie środowiska

```bash
# 1. Sprawdzenie Flutter
flutter --version

# 2. Sprawdzenie ADB (Android)
adb devices

# 3. Przygotowanie projektu
cd C:\Projects\ambient_light
flutter pub get
```

### Krok 2: Przygotowanie telefonów

**Android:**
1. Włącz USB debugging: Settings → Developer Options → USB Debugging
2. Połącz przez USB
3. Zainstaluj obie aplikacje (oryginalną i nową)
4. Włącz Bluetooth i połącz ze sterownikiem ZYCL

**iOS:**
1. Połącz przez USB/WiFi
2. Zainstaluj obie aplikacje (oryginalną i nową)
3. Włącz Bluetooth i połącz ze sterownikiem ZYCL

### Krok 3: Uruchomienie testów

#### Na Windows:
```powershell
# Uruchom skrypt PowerShell
.\test_automation.ps1 -Platform both -Application both

# Opcje:
# -Platform: android | ios | both
# -Application: original | new | both
# -SkipDeviceCheck: pomiń sprawdzenie urządzeń
# -SkipLogCollection: pomiń zbieranie logów
```

#### Na macOS/Linux:
```bash
# Uruchom skrypt Bash
bash test_automation.sh

# Uruchom flutter driver bezpośrednio (zaawansowane)
flutter drive \
    --target=test/automated_test_runner.dart \
    --profile \
    --driver=test_driver/app.dart
```

## 📊 Wyniki i Raporty

### Lokalizacja plików
```
test_logs/results_YYYYMMDD_HHMMSS/
├── android_original_test.log       # Logi testów aplikacji oryginalnej (Android)
├── android_new_test.log             # Logi testów nowej aplikacji (Android)
├── ble_log_original_android_*.jsonl # Logi BLE - oryginalna aplikacja (Android)
├── ble_log_new_android_*.jsonl      # Logi BLE - nowa aplikacja (Android)
├── ios_original_test.log            # Logi testów aplikacji oryginalnej (iOS)
├── ios_new_test.log                 # Logi testów nowej aplikacji (iOS)
├── ble_log_original_ios_*.jsonl     # Logi BLE - oryginalna aplikacja (iOS)
├── ble_log_new_ios_*.jsonl          # Logi BLE - nowa aplikacja (iOS)
├── test_report.html                 # Raport HTML z podsumowaniem
└── comparison_report.html           # Raport porównawczy komend BLE
```

### Analiza logów BLE

Każdy plik BLE log jest w formacie JSON Lines (jeden JSON na linię):

```json
{
  "timestamp": "2026-11-28T21:15:30.123456",
  "timestamp_ms": 1701188130123,
  "command": "[0701]",
  "hex_command": "0701",
  "type": "power",
  "parsed_data": {"enabled": true},
  "application_id": "new",
  "platform": "android"
}
```

### Porównanie logów

```bash
# Porównaj logi z obu aplikacji
dart compare_ble_logs.dart \
    test_logs/results_20261128_211500/ble_log_original_android_*.jsonl \
    test_logs/results_20261128_211500/ble_log_new_android_*.jsonl \
    output/comparison_report.html
```

## 📈 Interpretacja wyników

### Status PASS ✅
- Nowa aplikacja wysyła dokładnie te same komendy BLE co oryginalna
- Kolejność komend jest identyczna
- Timing (z dokładnością do milisekund) jest podobny

### Status FAIL ❌
- **Missing Command**: Nowa aplikacja nie wysyła komendy, którą wysyła oryginalna
- **Extra Command**: Nowa aplikacja wysyła dodatkową komendę
- **Mismatch**: Obie aplikacje wysyłają komendę tego samego typu, ale z różnymi parametrami

## 🔍 Troubleshooting

### Problem: "No devices found"
```bash
# Android
adb devices                    # Sprawdzenie dostępnych urządzeń
adb disconnect                 # Reset połączenia
adb connect <device_ip>        # Połącz przez WiFi

# iOS
xcrun xcode-select --print-path # Sprawdź Xcode
ios-deploy -c                  # Lista urządzeń
```

### Problem: "Flutter Driver timeout"
```bash
# Zwiększ timeout w test_automation.ps1 / test_automation.sh
# Zmień Duration(seconds: 3) na Duration(seconds: 5+)
```

### Problem: "BLE logs not found"
```bash
# Sprawdzić czy aplikacja ma uprawnienia do zapisu
# Android: Settings → Apps → [App Name] → Permissions → Files
# iOS: Settings → Privacy → Files and Folders
```

### Problem: "Port conflict"
```bash
# Flutter driver używa portu 50000+
# Sprawdzić czy port jest wolny
netstat -an | grep 50000  # Linux/macOS
netstat -aon | findstr :50000  # Windows
```

## 🔧 Zaawansowana konfiguracja

### Dodanie nowych testów

Edytuj `test/automated_test_runner.dart`:

```dart
testWidgets('999_my_custom_test', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Twoja logika testowania
  testLogger.logColorCommand(255, 0, 0); // Red
  
  // Asercje
  expect(find.byType(SomeWidget), findsOneWidget);
});
```

### Niestandardowe porównanie logów

Stwórz skrypt Dart:

```dart
import 'package:ambient_light/services/test_logger.dart';

void main() {
  final log1 = File('log1.jsonl').readAsLinesSync();
  final log2 = File('log2.jsonl').readAsLinesSync();
  
  // Niestandardowa logika porównywania
  final comparison = compareCustom(log1, log2);
  print(comparison);
}
```

## 📚 Dokumentacja

- **[TEST_PLAN.md](./TEST_PLAN.md)** - Kompletny plan 112 testów
- **[TEST_SCENARIOS.md](./TEST_SCENARIOS.md)** - Szczegółowe scenariusze
- **[test_automation_system.md](./test_automation_system.md)** - Architektura systemu

## 🎯 Ścieżka testowania

```
Dzień 1: Przygotowanie (1 godzina)
├─ Sprawdzenie sprzętu i software
├─ Instalacja aplikacji
├─ Konfiguracja logów
└─ Test komunikacji BLE

Dzień 2: Android Testing (2.5 godziny)
├─ Aplikacja oryginalna (56 testów)
├─ Aplikacja nowa (56 testów)
└─ Zbieranie logów BLE

Dzień 3: iOS Testing (2.5 godziny)
├─ Aplikacja oryginalna (56 testów)
├─ Aplikacja nowa (56 testów)
└─ Zbieranie logów BLE

Dzień 4: Analiza (1 godzina)
├─ Porównanie logów BLE
├─ Generowanie raportów
└─ Raportowanie wyników
```

## 📞 Support

W przypadku problemów:

1. Sprawdź `test_automation_system.md` - Architecture section
2. Wyświetl logi z `test_logs/` katalogu
3. Uruchom: `flutter doctor -v` - sprawdzenie konfiguracji
4. Skontaktuj się z zespołem z pełnym logiem błędu

## 📝 Notatki

- System automatycznie tworzy katalog `test_logs/results_*/` z wszystkimi wynikami
- Każdy test jest niezależny i może być powtórzony
- Logi są przechowywane w formacie JSON Lines dla łatwej analizy
- System wspiera testowanie sekwencyjne (najpierw oryginalna, potem nowa)
- Wszystkie raporty są generowane automatycznie w formacie HTML

## ✅ Checklist przed testem

- [ ] Flutter zainstalowany i skonfigurowany
- [ ] Telefony podłączone via USB
- [ ] USB debugging włączony
- [ ] Bluetooth włączony na obu telefonach
- [ ] Obie aplikacje zainstalowane
- [ ] Sterownik ZYCL włączony i widoczny w Bluetooth
- [ ] ADB devices pokazuje telefony
- [ ] `flutter pub get` wykonany
- [ ] `test_automation.ps1` lub `test_automation.sh` jest spusteczalny
- [ ] Dysk ma co najmniej 500 MB wolnego miejsca

---

**Powodzenia w testowaniu! 🚀**

Jeśli testy się pomyślnie uruchomią, otrzymasz:
- 📊 Raport HTML z podsumowaniem
- 📄 Pliki logów BLE w formacie JSON
- 🔄 Raport porównawczy (oryginalna vs nowa)
- ✅ Automatyczne potwierdzenie pass/fail dla każdego testu
