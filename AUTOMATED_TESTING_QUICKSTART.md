# 🚀 Quick Start - Automatyczne Testy AmbientCar

## ⏱️ 5-minutowy Setup

### 1. Terminal: Przygotuj projekt
```powershell
cd C:\Projects\ambient_light
flutter pub get
```

### 2. Sprawdzenie urządzeń
```powershell
# Android
adb devices

# iOS (macOS)
xcrun xcode-select --print-path
```

✅ Powinna być lista podłączonych telefonów

### 3. Uruchom testy (Windows)
```powershell
.\test_automation.ps1 -Platform both -Application both
```

**Opcje:**
- `-Platform android` - Tylko Android
- `-Platform ios` - Tylko iOS
- `-Application original` - Tylko oryginalna aplikacja
- `-Application new` - Tylko nowa aplikacja
- `-SkipDeviceCheck` - Pomiń sprawdzenie urządzeń

### 4. Uruchom testy (macOS/Linux)
```bash
bash test_automation.sh
```

## ✅ Co się stanie?

```
⏱️  ~ 6 godzin pracy automatycznej:

📱 FAZA 1: Android (2.5 h)
  → Testowanie aplikacji oryginalnej (56 testów)
  → Testowanie nowej aplikacji (56 testów)
  → Zbieranie logów BLE
  
📱 FAZA 2: iOS (2.5 h)
  → Testowanie aplikacji oryginalnej (56 testów)
  → Testowanie nowej aplikacji (56 testów)
  → Zbieranie logów BLE

📊 FAZA 3: Analiza (1 h)
  → Porównanie logów
  → Generowanie raportu HTML
  → Raport dostępny w `test_logs/results_*/`
```

## 📊 Wyniki

Wszystkie wyniki w: `test_logs/results_YYYYMMDD_HHMMSS/`

```
test_logs/results_20261128_215430/
├── test_report.html                    ⭐ Otwórz w przeglądarce
├── comparison_report.html              ⭐ Porównanie komend BLE
├── ble_log_original_android_*.jsonl    📄 Logi BLE
├── ble_log_new_android_*.jsonl         📄 Logi BLE
├── ble_log_original_ios_*.jsonl        📄 Logi BLE
└── ble_log_new_ios_*.jsonl             📄 Logi BLE
```

## 🎯 Interpretacja wyników

### ✅ PASS - Co to znaczy?
- Nowa aplikacja wysyła DOKŁADNIE takie same komendy BLE
- Kolejność testów jest identyczna
- Timing jest porównywalny

### ❌ FAIL - Co to oznacza?
- **Missing**: Nowa aplikacja brakuje komendy
- **Extra**: Nowa aplikacja wysyła zbyt wiele komend
- **Mismatch**: Parametry się różnią (np. inny kolor RGB)

## 🔧 Troubleshooting

### ❌ "No devices found"
```powershell
# Android
adb kill-server
adb start-server
adb devices

# iOS (macOS)
xcrun instruments -s devices
```

### ❌ "Flutter Driver timeout"
Poczekaj - może trwać kilka sekund na pierwszy start

### ❌ "BLE logs not collected"
Sprawdź uprawnienia na telefonie:
- Android: Settings → Apps → [App Name] → Permissions
- iOS: Settings → Privacy → Files and Folders

## 📝 Notatki

- 🤖 System testuje AUTOMATYCZNIE - nie musisz nic robić
- 📊 Wszystkie logi są zbierane automatycznie
- 🔄 Możesz uruchomić testy wielokrotnie
- 💾 Wyniki się gromadzą w `test_logs/`
- 🌐 Raporty są dostępne w formacie HTML

## 🎓 Pełne instrukcje

Czytaj: [AUTOMATED_TESTING_README.md](./AUTOMATED_TESTING_README.md)

---

**Gotowy? 🚀 Uruchom: `.\test_automation.ps1`**
