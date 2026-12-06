# 🚀 INSTRUKCJA STARTU TESTÓW
## AmbientCar - Kompleksowe Testowanie Porównawcze

---

## KROK 1: PRZYGOTOWANIE (5 minut)

```bash
# 1. Otwórz Terminal/PowerShell w folderze projektu
cd C:\Projects\ambient_light

# 2. Sprawdź status systemu
flutter doctor

# 3. Sprawdź dostępne urządzenia
adb devices          # Android
xcrun simctl list    # iOS Simulator lub Xcode dla fizycznego

# 4. Zainstaluj zależności
flutter pub get
```

---

## KROK 2: PRZYGOTOWANIE URZĄDZEŃ (10 minut)

### Telefon Android
```
1. Wyłącz WiFi
2. Włącz Bluetooth
3. Otwórz aplikację oryginalną
4. Spróbuj się połączyć z ZYCL (powinno się udać)
5. Zanotuj czy RSSI ~ -50 dBm
6. Rozłącz się
7. Otwórz nową aplikację
8. Spróbuj się połączyć z ZYCL (powinno się udać)
9. Obaj aplikacje powinne działać!
```

### Telefon iOS
```
1. Wyłącz WiFi
2. Włącz Bluetooth
3. Powtórz kroki jak dla Android
```

### Sterownik ZYCL
```
✓ Sterownik włączony
✓ Bluetooth widoczny (blisko telefonu < 1 metr)
✓ Rzeczywiście kontroluje światła (test: włącz/wyłącz zasilanie)
```

---

## KROK 3: ZBIERANIE LOGÓW - START (3 minuty)

### Android - w PowerShell/Terminal

```powershell
# Opcja 1: Użyj skryptu PowerShell (na Windows)
.\Collect-TestLogs.ps1 -AndroidDevice [device-id]

# Opcja 2: Ręcznie
adb devices  # Sprawdź ID urządzenia
adb logcat -v threadtime > test_logs\android_session_$(Get-Date -Format "yyyyMMdd_HHmmss").log
```

### iOS - Opcjonalnie

```bash
# Jeśli jest macOS i Xcode:
xcrun simctl spawn booted log stream > test_logs/ios_session.log

# Jeśli fizyczne iPhone: Xcode → View → Debug Area → Console
```

---

## KROK 4: URUCHOMIENIE TESTÓW (1-2 sekund)

### Otwórz test_dashboard.html

```bash
# Windows
start test_dashboard.html

# macOS
open test_dashboard.html

# Linux
xdg-open test_dashboard.html
```

Dashboard będzie pokazywać postęp testów w real-time.

---

## KROK 5: TESTOWANIE - PROCEDURA

### Przygotuj QUICK_CHECKLIST.md

```bash
# Wydrukuj lub otwórz w edytorze:
# - QUICK_CHECKLIST.md        (do wypełniania wyników)
# - TEST_SCENARIOS.md         (instrukcje do każdego testu)
# - TEST_EXECUTION_GUIDE.md   (szczegółowe procedury)
```

### Procedura testowania

**Dla każdego scenariusza testowego:**

1. Otwórz `TEST_SCENARIOS.md`
2. Czytaj instrukcje krok po kroku
3. Wykonaj test na aplikacji oryginalnej
4. Zanotuj wynik w `QUICK_CHECKLIST.md`
5. Wykonaj test na nowej aplikacji
6. Zanotuj wynik w `QUICK_CHECKLIST.md`
7. Porównaj wyniki
8. Przejdź do następnego scenariusza

**Scenariusze do wykonania:**
- [ ] Scenariusz 1: Inicjalizacja (5 min)
- [ ] Scenariusz 2: Zasilanie (5 min)
- [ ] Scenariusz 3: Kolory (30 min)
- [ ] Scenariusz 4: Jasność (20 min)
- [ ] Scenariusz 5: Efekty (60 min)
- [ ] Scenariusz 6: Prędkość (10 min)
- [ ] Scenariusz 7: Ustawienia pojazdu (20 min)

**Razem na Android: ~150 minut = 2.5 godziny**  
**Razem na iOS: ~150 minut = 2.5 godziny**

---

## KROK 6: GROMADZENIE DANYCH (Podczas testów)

### Każdy test powinien być dokumentowany

```
Test: Czerwony kolor (Android - App Oryg)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ Aplikacja otwiera się
✓ ZYCL jest podłączony
✓ Dotknięcie "Czerwony" zmienia kolor
✓ Czas odzewu: 120 ms
✓ Kolor jest prawidłowy (RGB: 255,0,0)
✓ W logach: [ZYCL_COMMAND] setColor [06ff0000]

WYNIK: ZALICZONY ✓
```

### Zrzuty ekranu i nagrania

```
Wykonuj screenshots/nagrania dla:
- Każdego koloru
- Każdego efektu
- Każdej istotnej funkcji
- Każdego błędu

Nazwij je:
📸 Screenshots: device_app_test_number.png
📹 Videos: device_app_test_number.mp4

Lokalizacja: test_logs/session_[TIMESTAMP]/media/
```

---

## KROK 7: ZBIERANIE LOGÓW - KONIEC (1 minut)

### Po zakończeniu testów na Android

```powershell
# Zatrzymaj logcat
# Ctrl+C w terminal gdzie działa logcat

# Zbierz Flutter logi (opcjonalnie)
flutter test --verbose > test_logs\flutter_test_$(Get-Date -Format "yyyyMMdd_HHmmss").log
```

### Po zakończeniu testów na iOS

```bash
# Zatrzymaj log stream
# Ctrl+C w terminal

# Wyeksportuj z Xcode (jeśli trzeba)
# Xcode → Window → Devices and Simulators → Console
```

---

## KROK 8: ANALIZA WYNIKÓW (30 minut)

### 1. Sprawdź QUICK_CHECKLIST.md

```
Ile testów zaliczonych? ___/28
Aplikacja oryginalna: ___/14 ✓
Aplikacja nowa: ___/14 ✓
```

### 2. Sprawdź logi BLE

```bash
# Szukaj błędów
grep -i "error\|failed\|exception" test_logs/*/ble_commands*.log

# Porównaj komendy
# Otwórz test_logs/session_[timestamp]/ble_commands_*.log
# Szukaj czy aplikacja oryg i nowa wysyłają identyczne komendy
```

### 3. Sprawdź test_dashboard.html

```
Otwórz test_dashboard.html
Zweryfikuj statystyki:
- Liczba testów: Powinno być 112 (56 Android + 56 iOS)
- Pass rate: Powinno być 100%
- Logi: Powinny być logiczne i bez błędów
```

### 4. Utwórz TEST_RESULTS.md

```bash
# Szablon znajduje się w TEST_EXECUTION_GUIDE.md
# Uzupełnij:
# - Podsumowanie
# - Statystyki
# - Wyniki Android
# - Wyniki iOS
# - Problemy
# - Rekomendacje
```

---

## KROK 9: PUBLIKACJA WYNIKÓW (15 minut)

```bash
# 1. Przenieś wszystkie wyniki
cp QUICK_CHECKLIST.md test_logs/session_$(date +%Y%m%d_%H%M%S)/
cp TEST_RESULTS.md test_logs/session_$(date +%Y%m%d_%H%M%S)/

# 2. Kompresuj logi (opcjonalnie)
tar -czf test_logs/session_$(date +%Y%m%d_%H%M%S).tar.gz test_logs/session_$(date +%Y%m%d_%H%M%S)/

# 3. Wypush wyniki do repozytorium
git add test_logs/ QUICK_CHECKLIST.md TEST_RESULTS.md
git commit -m "Test results - Comparison of original vs new app"
git push origin main
```

---

## ⚡ SZYBKI REFERENCE

### Polecenia ADB

```bash
adb devices                           # Lista urządzeń
adb -s [device-id] logcat            # Logi dla konkretnego urządzenia
adb install app.apk                  # Zainstaluj APK
adb shell am force-stop com.app      # Zatrzymaj aplikację
adb shell dumpsys battery            # Stan baterii
```

### Flutter

```bash
flutter run                           # Uruchom aplikację
flutter run -d [device-id]           # Na konkretnym urządzeniu
flutter test                          # Uruchom testy
flutter test --verbose              # Uruchom testy z logami
flutter clean                        # Wyczyść build
flutter pub get                      # Zainstaluj zależności
```

### Git

```bash
git status                            # Status zmian
git add .                            # Dodaj wszystko
git commit -m "message"              # Zatwierdź
git push                             # Wyślij
git log --oneline                    # Historia
```

---

## 📊 TIMELINE TESTÓW

| Faza | Opis | Czas | Urządzenie |
|------|------|------|-----------|
| Prep | Przygotowanie | 15 min | Laptop |
| Test | Inicjalizacja | 5 min | Android |
| Test | Zasilanie | 5 min | Android |
| Test | Kolory | 30 min | Android |
| Test | Jasność | 20 min | Android |
| Test | Efekty | 60 min | Android |
| Test | Prędkość | 10 min | Android |
| Test | Ustawienia | 20 min | Android |
| Break | **Przerwa** | 10 min | - |
| Test | Inicjalizacja | 5 min | iOS |
| Test | Zasilanie | 5 min | iOS |
| Test | Kolory | 30 min | iOS |
| Test | Jasność | 20 min | iOS |
| Test | Efekty | 60 min | iOS |
| Test | Prędkość | 10 min | iOS |
| Test | Ustawienia | 20 min | iOS |
| Analysis | Analiza wyników | 30 min | Laptop |
| Report | Raportowanie | 15 min | Laptop |
| **TOTAL** | - | **~5.5 godzin** | - |

---

## ✅ CHECKLIST STARTU

Zanim zaczniesz, upewnij się że:

- [ ] Wszystkie dokumenty przygotowane:
  - [x] TEST_PLAN.md
  - [x] TEST_SCENARIOS.md
  - [x] QUICK_CHECKLIST.md
  - [x] TEST_EXECUTION_GUIDE.md
  - [x] TEST_INSTRUCTIONS.md (ten plik)

- [ ] Urządzenia przygotowane:
  - [ ] Android włączony, Bluetooth włączony
  - [ ] iOS włączony, Bluetooth włączony
  - [ ] Sterownik ZYCL włączony

- [ ] Aplikacje zainstalowane:
  - [ ] Aplikacja oryginalna na Android
  - [ ] Aplikacja nowa na Android
  - [ ] Aplikacja oryginalna na iOS
  - [ ] Aplikacja nowa na iOS

- [ ] Zbieranie logów gotowe:
  - [ ] ADB skonfigurowany
  - [ ] Logi Android zbierane
  - [ ] Logi iOS zbierane (opcjonalnie)

- [ ] Dashboard przygotowany:
  - [ ] test_dashboard.html otworzony
  - [ ] Terminal/PowerShell otwarty

- [ ] Dokumentacja dostępna:
  - [ ] TEST_SCENARIOS.md vidoczna
  - [ ] QUICK_CHECKLIST.md do wypełniania
  - [ ] Pióro i papier (opcjonalnie)

---

## 🎬 CZUJEMY SIĘ GOTOWI?

Jeśli wszystko jest przygotowane, możesz zacząć!

```bash
# 1. Sprawdź czy aplikacje są otwarte na telefonach
# 2. Otwórz QUICK_CHECKLIST.md
# 3. Otwórz TEST_SCENARIOS.md
# 4. Zacznij od Scenariusza 1: Inicjalizacja
# 5. Podążaj krok po kroku

# Po ukończeniu wszystkich testów:
# 1. Zatrzymaj zbieranie logów (Ctrl+C)
# 2. Otwórz test_dashboard.html
# 3. Wyeksportuj wyniki
# 4. Utwórz TEST_RESULTS.md
# 5. Wypush do git
```

---

## 📞 POMOCY!

Jeśli coś pójdzie nie tak:

1. **Aplikacja nie łączy się z ZYCL:**
   - Sprawdź czy Bluetooth jest włączony
   - Sprawdzź czy sterownik jest włączony
   - Spróbuj wyłączyć/włączyć Bluetooth na telefonie
   - Spróbuj wyłączyć/włączyć sterownik

2. **Logi się nie zbierają:**
   - Sprawdź czy `adb devices` pokazuje urządzenie
   - Sprawdź czy aplikacja ma uprawnienia do logów
   - Spróbuj `adb logcat` bez naszego skryptu

3. **Test dashboard nie działa:**
   - Otwórz test_dashboard.html w innej przeglądarce
   - Sprawdź JavaScript console (F12) na błędy
   - Spróbuj odświeżyć stronę (Ctrl+R)

4. **Efekty nie działają:**
   - Sprawdź czy zasilanie jest włączone
   - Sprawdzić czy sterownik obsługuje dany efekt
   - Sprawdź logi BLE czy komenda jest wysyłana

---

**Powodzenia w testowaniu! 🚀**

Generowane: 28 listopada 2026
