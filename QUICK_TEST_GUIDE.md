# 🚗 QUICK START - LIVE TESTING W SAMOCHODZIE

## Co mamy:
- ✅ Telefon Android (SM G975F) w samochodzie
- ✅ Podłączenie USB + Bluetooth do ZYCL sterownika
- ✅ Obie aplikacje zainstalowane (oryginalna + nowa)
- ✅ Komputer z Flutter/Dart

---

## 🎯 FAZA 1: APLIKACJA ORYGINALNA (Original App)

### Krok 1: Otwórz terminal na laptopie w projekcie
```
cd C:\Projects\ambient_light
```

### Krok 2: Zabydzę aplikację z laptopa
```
flutter run -d SM-G975F
```
(To uruchomi aplikację oryginalną na telefonie)

### Krok 3: Gdy aplikacja się uruchomi, zabydzę dashboard do testów
```
.\live_test_dashboard.ps1 -AppType original
```

### Krok 4: Na dashboardzie wybieraj testy
Każdy test to inny przycisk w aplikacji:
- `[1]` - Power ON
- `[2]` - Power OFF
- `[3-6]` - Kolory (Red, Green, Blue, White)
- `[7]` - Custom RGB
- `[8-12]` - Jasność (Min, 25%, 50%, 75%, Max)
- `[13-18]` - Efekty (Pulse, Strobe, Rainbow, Fade, Chase, Custom)
- `[19-21]` - Prędkość (Slow, Normal, Fast)
- `[22-24]` - Opcje pojazdu

### Krok 5: Dla każdego testu:
1. **Czytaj instrukcję na dashboardzie**
2. **Kliknij przycisk w aplikacji na telefonie**
3. **Obserwuj efekt w samochodzie** (zmiana koloru, włączenie/wyłączenie, animacja)
4. **Wciśnij P (Pass) lub F (Fail)** na komputerze
   - **P** = Efekt był poprawny ✅
   - **F** = Efekt nie działał ❌

---

## 🎯 FAZA 2: APLIKACJA NOWA (New App)

Gdy skończysz FAZĘ 1:

### Krok 1: Zabydzę aplikację nową
```
flutter run -d SM-G975F --release
```
(lub zmień packagename w flutter run)

### Krok 2: Powtórz FAZĘ 1 z dashboardem
```
.\live_test_dashboard.ps1 -AppType new
```

### Krok 3: Wykonaj DOKŁADNIE TE SAME TESTY co w FAZIE 1

---

## 📊 Wyniki

Po obu fazach:

### Logi będą w:
- `test_results/test_log_original_YYYYMMDD.csv` - Testy aplikacji oryginalnej
- `test_results/test_log_new_YYYYMMDD.csv` - Testy aplikacji nowej

### Porównanie:
```
dart run compare_ble_logs.dart test_results/
```

Zabydzę wygenerować raport HTML pokazujący:
- ✅ Jakie testy przeszły na obu aplikacjach
- ❌ Jakie testy się różnią
- 📊 Podsumowanie różnic

---

## ⏱️ Szacunkowy czas

- **Jedno aplikacja**: 45-60 minut
- **Obie aplikacje**: 90-120 minut (1.5-2 godziny)

---

## 🆘 Problemy?

### Aplikacja nie uruchamia się:
```
adb devices
```
Sprawdź czy telefon widnieje na liście

### Bluetooth nie łączy:
Wyłącz/włącz Bluetooth na telefonie i w samochodzie

### Sterownik ZYCL nie reaguje:
Sprawdź baterie i połączenie w samochodzie

### Chcesz zobaczyć logi z telefonu:
```
adb shell cat /sdcard/Documents/ble_log_*.jsonl
```

---

## ✨ Zaczynamy!

```
# Terminal 1: Uruchomić aplikację
cd C:\Projects\ambient_light
flutter run -d SM-G975F

# Terminal 2 (lub gdy aplikacja się uruchomi): Dashboard
.\live_test_dashboard.ps1 -AppType original
```

**GOTOWY? 🚀**

