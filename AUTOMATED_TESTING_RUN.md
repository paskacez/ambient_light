# 🎬 INSTRUKCJA URUCHOMIENIA - Krok po Kroku

## ✅ Checklist przed testem

Zanim uruchomisz testy, sprawdź czy masz wszystko:

### Hardware
- [ ] Laptop z Windows/macOS/Linux
- [ ] 2 Telefony (Android + iOS)
- [ ] Sterownik ZYCL podłączony BLE
- [ ] Kabel USB do podłączenia telefonów

### Software
- [ ] Flutter zainstalowany (`flutter --version`)
- [ ] adb zainstalowany (`adb --version`)
- [ ] Obie aplikacje zainstalowane na telefonach

### Konfiguracja telefonów
- [ ] Android: USB debugging WŁĄCZONY
- [ ] iOS: Developer Mode WŁĄCZONY
- [ ] Obydwa: Bluetooth WŁĄCZONY
- [ ] Sterownik ZYCL widoczny w Bluetooth

### Połączenia
- [ ] Telefony podłączone via USB
- [ ] Telefony widoczne w `adb devices`
- [ ] Sterownik ZYCL WŁĄCZONY
- [ ] Sterownik ZYCL widoczny w Bluetooth na obydwu telefonach

---

## 🚀 Uruchomienie - 3 proste kroki

### KROK 1: Otwórz PowerShell lub Terminal

```powershell
# Windows
cd C:\Projects\ambient_light
```

```bash
# macOS/Linux
cd C:\Projects\ambient_light
```

### KROK 2: Uruchom test automation

**Opcja A: Wszystkie testy (Android + iOS, Original + New)**
```powershell
.\test_automation.ps1 -Platform both -Application both
```

**Opcja B: Tylko Android**
```powershell
.\test_automation.ps1 -Platform android
```

**Opcja C: Tylko iOS**
```powershell
.\test_automation.ps1 -Platform ios
```

**Opcja D: Tylko oryginalna aplikacja**
```powershell
.\test_automation.ps1 -Application original
```

### KROK 3: Czekaj na wyniki

System automatycznie:
1. ✅ Sprawdzi dostępne urządzenia
2. ✅ Uruchomi testy na Android (2.5 h)
3. ✅ Uruchomi testy na iOS (2.5 h)
4. ✅ Zbierze logi BLE
5. ✅ Porówna wyniki
6. ✅ Wygeneruje raporty HTML

---

## 📊 Gdzie znaleźć wyniki?

Po zakończeniu testów, otwórz katalog:
```
test_logs/results_YYYYMMDD_HHMMSS/
```

### Pliki do otwarcia

**1. test_report.html** ⭐
Podsumowanie testów - otwórz w przeglądarce
- Liczba testów
- Pass/Fail ratio
- Statystyki

**2. comparison_report.html** ⭐
Szczegółowe porównanie komend BLE
- Każda komenda porównana
- PASS/FAIL status
- Różnice (jeśli są)

### Pliki do analizy

- `ble_log_original_android_*.jsonl` - Logi aplikacji oryginalnej (Android)
- `ble_log_new_android_*.jsonl` - Logi nowej aplikacji (Android)
- `ble_log_original_ios_*.jsonl` - Logi aplikacji oryginalnej (iOS)
- `ble_log_new_ios_*.jsonl` - Logi nowej aplikacji (iOS)

---

## 🎯 Interpretacja wyników

### Status: PASS ✅
Nowa aplikacja wysyła DOKŁADNIE takie same komendy BLE co oryginalna.

**Przykład PASS:**
```
✅ [1] MATCH: POWER
   Command: [0701]  ← Identyczne w obu aplikacjach
   
✅ [2] MATCH: COLOR
   Command: [060000FF]  ← Identyczne w obu aplikacjach
```

### Status: FAIL ❌
Nowa aplikacja wysyła inne komendy lub brakuje komend.

**Przykład FAIL - Missing:**
```
❌ [5] MISSING COMMAND in New app
   Original: [3E50]  ← Aplikacja oryginalna wysyła, nowa nie
```

**Przykład FAIL - Mismatch:**
```
❌ [3] MISMATCH: COLOR
   Original: [060000FF]  ← Aplikacja oryginalna wysyła niebieski
   New:      [06FF0000]  ← Nowa aplikacja wysyła czerwony
```

**Przykład FAIL - Extra:**
```
❌ [7] EXTRA COMMAND in New app
   New: [0702]  ← Aplikacja nowa wysyła dodatkową komendę
```

---

## 🔍 Troubleshooting

### ❌ "No devices found"

```powershell
# Sprawdzenie Android
adb devices
# Powinnaś zobaczyć: 
# device_id  device

# Jeśli nic nie widać:
adb kill-server
adb start-server
adb devices
```

### ❌ "Flutter Driver timeout"

Czekaj - pierwszy start może trwać kilka sekund.

Jeśli się powtarza, edytuj `test_automation.ps1` i zmień:
```powershell
Duration(seconds: 3)  # zmień na
Duration(seconds: 10)  # 10 sekund
```

### ❌ "BLE logs not collected"

Sprawdzić uprawnienia na telefonie:

**Android:**
1. Settings → Apps → [App Name]
2. Permissions → Files
3. Ustaw na "Allow"

**iOS:**
1. Settings → Privacy
2. Files and Folders
3. Włącz dostęp dla aplikacji

### ❌ "Port conflict error"

```powershell
# Flutter Driver używa portów 50000+
# Sprawdzić które porty są zajęte:
netstat -aon | findstr :50
# Jeśli zajęte, poczekaj 30 sekund i spróbuj ponownie
```

### ❌ "Compilation error"

```powershell
# Wyczyść cache
flutter clean

# Pobierz nowe zależności
flutter pub get

# Spróbuj ponownie
.\test_automation.ps1
```

---

## ⏱️ Szacunkowe czasy

| Faza | Czas | Opis |
|------|------|------|
| Przygotowanie | 1 min | Sprawdzenie urządzeń |
| Android: Original | 1.25 h | 56 testów |
| Android: New | 1.25 h | 56 testów |
| iOS: Original | 1.25 h | 56 testów |
| iOS: New | 1.25 h | 56 testów |
| Analiza logów | 30 min | Porównanie i generowanie raportów |
| **RAZEM** | **~6 h** | Wszystko automatycznie |

---

## 📝 Notatki

- 🤖 **Automatyczne**: Nie musisz nic robić - system testuje sam
- 🔄 **Powtarzalne**: Możesz uruchomić testy wielokrotnie
- 📊 **Logi**: Wszystkie komendy BLE są logowane automatycznie
- 💾 **Wyniki**: Gromadzą się w `test_logs/results_*/`
- 🌐 **Raporty**: HTML gotowe do otwarcia w przeglądarce

---

## 🎓 Pełne instrukcje

Jeśli potrzebujesz więcej informacji:

1. **[AUTOMATED_TESTING_QUICKSTART.md](./AUTOMATED_TESTING_QUICKSTART.md)** - Quick Start (5 min)
2. **[AUTOMATED_TESTING_README.md](./AUTOMATED_TESTING_README.md)** - Pełna dokumentacja
3. **[AUTOMATED_TESTING_SUMMARY.md](./AUTOMATED_TESTING_SUMMARY.md)** - Przegląd systemu

---

## ✨ Powodzenia!

**Teraz możesz uruchomić testy:**

```powershell
.\test_automation.ps1 -Platform both -Application both
```

**I pozwolić systemowi pracować przez ~6 godzin! 🚀**

Wyniki będą dostępne w `test_logs/results_*/` - otwórz `test_report.html` w przeglądarce.

---

Pytania? Czytaj dokumentację! 📖
