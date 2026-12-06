# INSTRUKCJA WYKONANIA TESTÓW
## AmbientCar - Porównanie Aplikacji Oryginalnej vs Nowej

**Utworzono:** 28 listopada 2026  
**Cel:** Pełne testowanie porównawcze funkcjonalności na Android i iOS  
**Urządzenia:** 2 telefony + laptop + sterownik ZYCL

---

## 📋 SPIS TREŚCI

1. [Przygotowanie Środowiska](#przygotowanie-środowiska)
2. [Procedura Testowania](#procedura-testowania)
3. [Zbieranie Logów](#zbieranie-logów)
4. [Analiza Wyników](#analiza-wyników)
5. [Raportowanie](#raportowanie)

---

## 🔧 PRZYGOTOWANIE ŚRODOWISKA

### Hardware

- [ ] Laptop z dostępem do Android SDK i Xcode
- [ ] Telefon Android (Android 12+)
- [ ] Telefon iOS (iOS 15+)
- [ ] Sterownik ZYCL włączony i działający
- [ ] Połączenie wszystkich urządzeń

### Software

```bash
# 1. Zainstaluj Flutter (jeśli nie jest)
flutter --version  # Powinno być 3.50+

# 2. Zainstaluj zależności projektu
cd C:\Projects\ambient_light
flutter pub get

# 3. Zainstaluj obie aplikacje na telefonach
# Aplikacja oryginalna - pobierz z App Store/Play Store
# Aplikacja nowa - zbuduj i zainstaluj z projektu
flutter run  # Android
flutter run -d [iOS device ID]  # iOS
```

### Konfiguracja

- [ ] Wyłącz WiFi na obu telefonach
- [ ] Włącz Bluetooth na obu telefonach
- [ ] Włącz sterownik ZYCL
- [ ] Spróbuj połączyć oba telefony - jedno powinno się podłączyć
- [ ] Uruchom Terminal/PowerShell na laptopie
- [ ] Sprawdź dostępność ADB dla Android: `adb devices`
- [ ] Otwórz test_dashboard.html w przeglądarce

---

## 🧪 PROCEDURA TESTOWANIA

### Faza 1: Android (3-4 godziny)

#### Etap 1.1: Inicjalizacja (15 minut)

**Aplikacja Oryginalna:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 1
2. Wykonaj Test 1.1: Skanowanie Bluetooth
3. Zanotuj wyniki w TEST_PLAN.md
4. Wykonaj Test 1.2: Połączenie
5. Zanotuj wyniki

**Aplikacja Nowa:**
6. Wykonaj testy 1.3-1.4 z nową aplikacją
7. Porównaj wyniki w kolumnie "Porównanie"

#### Etap 1.2: Zasilanie (10 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 2
2. Wykonaj testy 2.1-2.2 dla obu aplikacji
3. Zanotuj czasy odzewu
4. Zrób nagrania wideo (jeśli możliwe)

#### Etap 1.3: Kolory (45 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 3
2. Testuj wszystkie presety: Czerwony, Niebieski, Zielony, Cyjan, Fioletowy, Pomarańczowy, Zimny Biały
3. Testuj Color Picker
4. Testuj strefy (jeśli dostępne)
5. Zanotuj wszystkie wyniki
6. Porównaj wyniki między aplikacjami

#### Etap 1.4: Jasność (30 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 4
2. Testuj trzy kanały: Deska rozdzielcza, Drzwi, Przestrzeń nóg
3. Testuj poziomy 0-9 dla każdego kanału
4. Testuj niezależność kanałów
5. Zanotuj wszystkie wyniki

#### Etap 1.5: Efekty (60 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 5
2. Testuj Pełnokolorowe efekty (21 efektów)
3. Testuj Efekty Symfonia (28 efektów)
4. Testuj Szybkie efekty (6 efektów)
5. Zanotuj wszystkie wyniki
6. Porównaj wyniki między aplikacjami

#### Etap 1.6: Prędkość (15 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 6
2. Testuj regulację prędkości efektów
3. Obserwuj płynną zmianę od minimum do maksimum
4. Zanotuj wyniki

#### Etap 1.7: Ustawienia pojazdu (30 minut)

**Obie aplikacje:**
1. Otwórz `TEST_SCENARIOS.md` - Scenariusz 7
2. Testuj funkcje pojazdu
3. Testuj tryby powitania
4. Zanotuj wszystkie wyniki

#### Etap 1.8: Zbieranie logów Android (10 minut)

```powershell
# PowerShell
Collect-TestLogs.ps1 -AndroidDevice [device-id] -AppLogs

# Lub ręcznie:
adb logcat -v threadtime > test_logs\android_final_$(Get-Date -Format "yyyyMMdd_HHmmss").log
```

---

### Faza 2: iOS (3-4 godziny)

#### Etap 2.1-2.8: Powtórz wszystkie scenariusze z iOS

**Instrukcja:**
1. Powtórz wszystkie testy z Fazy 1 na iPhone'ach
2. Interfejs iOS może wyglądać inaczej, ale funkcjonalność powinna być identyczna
3. Zanotuj wszystkie różnice w interfejsie
4. Porównaj czasy odzewu między Android a iOS

#### Etap 2.9: Zbieranie logów iOS (10 minut)

```bash
# macOS/Linux - jeśli dostępne
xcrun simctl spawn booted log stream --predicate 'process == "AmbientCar"' > test_logs/ios_final.log

# Windows - alternatywa:
# Wyeksportuj logi z Xcode Console
```

---

## 📊 ZBIERANIE LOGÓW

### Automatyczne logowanie podczas testów

Projekt zawiera TestLogger do automatycznego logowania wszystkich operacji BLE.

**Format logu:**
```
[HH:MM:SS.mmm] [EVENT_TYPE] Opisanie zdarzenia
  Dodatkowe szczegóły
---
```

### Ręczne zbieranie logów

#### Android

```powershell
# 1. Zbierz logcat przed testem
adb logcat -c  # Wyczyść poprzednie logi
adb logcat -v threadtime > logs\android_session_before.log &

# 2. Wykonaj testy

# 3. Zatrzymaj logcat
# Ctrl+C w terminal gdzie działa logcat

# 4. Zbierz Flutter logs
flutter test --verbose > logs\flutter_test.log
```

#### iOS

```bash
# 1. Otwórz Xcode
# 2. Przejdź do View → Debug Area → Activate Console
# 3. Wykonaj testy
# 4. Wyeksportuj logi z Console

# Alternatywa - Command line (jeśli iOS Simulator):
xcrun simctl spawn booted log stream > logs/ios_session.log
```

### Lokalizacja logów

Wszystkie logi będą zapisane w:
```
test_logs/
├── session_[TIMESTAMP]/
│   ├── android_[device-id]_[timestamp].log
│   ├── ios_[device-id]_[timestamp].log
│   ├── ble_commands_[timestamp].log
│   ├── events_[timestamp].log
│   └── errors_[timestamp].log
```

---

## 📈 ANALIZA WYNIKÓW

### Sprawdzenie wyników dla każdego testu

**Krok 1: Otwórz TEST_PLAN.md**
- Każdy test ma sekcję "ZALICZONY / NIEZALICZONY"
- Zaznacz rezultat

**Krok 2: Porównanie wyników**
- Aplikacja oryginalna: X testów zaliczonych
- Aplikacja nowa: Y testów zaliczonych
- Różnice: Z testów

**Krok 3: Analiza logów BLE**

```bash
# Szukaj w logach identycznych komend
grep -i "setColor" logs/*/ble_commands*.log

# Porównaj sekwencje komend
diff logs/android_original_ble.log logs/android_new_ble.log

# Zbierz statystyki
grep "ZALICZONY" TEST_PLAN.md | wc -l
```

**Krok 4: Raportowanie różnic**

Jeśli znajdziesz różnice, zanotuj:
- [ ] Która aplikacja ma różnicę
- [ ] Która funkcja nie działa
- [ ] Jaka jest komenda prawidłowa vs nieprawidłowa
- [ ] Czy można naprawić w kodzie

### Kryteria akceptacji

**Test ZALICZONY, gdy:**
- Obie aplikacje wysyłają identyczne komendy BLE ✓
- Fizyczne światła reagują identycznie ✓
- Interfejs reaguje prawidłowo ✓
- Brak błędów w logach ✓
- Czas odzewu < 500ms ✓

**Test NIEZALICZONY, gdy:**
- Aplikacja wysyła nieprawidłową komendę ✗
- Fizyczne światła nie reagują lub reagują inaczej ✗
- Interfejs wyświetla błędy ✗
- Błędy w logach ✗
- Nieakceptowalny czas odzewu ✗

---

## 📋 RAPORTOWANIE

### Generowanie raportu

**1. Automatyczne:**
```bash
# Otwórz test_dashboard.html w przeglądarce
start test_dashboard.html

# Wyeksportuj wyniki
# Kliknij "Export Results" na stronie
```

**2. Ręczne:**

Utwórz plik `TEST_RESULTS.md`:

```markdown
# Wyniki Testów AmbientCar

## Podsumowanie
- Data testu: [data]
- Tester: [imię]
- Urządzenia: Android [model], iOS [model]
- Sterownik: ZYCL

## Statystyki
- Całkowita liczba testów: 112 (56 na Android + 56 na iOS)
- Testy zaliczone: X/112 (Y%)
- Testy niezaliczone: Z/112 (W%)

## Wyniki Android
### Aplikacja Oryginalna
- Inicjalizacja: 2/2 ✓
- Zasilanie: 2/2 ✓
- Kolory: 10/10 ✓
- Jasność: 4/4 ✓
- Efekty: 55/55 ✓
- Prędkość: 1/1 ✓
- Ustawienia: 7/7 ✓
**Razem: 81/81 (100%)**

### Aplikacja Nowa
- Inicjalizacja: 2/2 ✓
- Zasilanie: 2/2 ✓
- Kolory: 10/10 ✓
- Jasność: 4/4 ✓
- Efekty: 55/55 ✓
- Prędkość: 1/1 ✓
- Ustawienia: 7/7 ✓
**Razem: 81/81 (100%)**

## Wyniki iOS
[... identycznie jak Android ...]

## Problemy i obserwacje

### Problem 1
- Aplikacja: [oryg/nowa]
- Test: [nazwa testu]
- Opis: [co nie działa]
- Komenda prawidłowa: [komenda]
- Komenda wysłana: [komenda]
- Rekomendacja: [naprawa]

### Obserwacja 1
- Aplikacja: [oryg/nowa]
- Obserwacja: [coś ciekawego]

## Rekomendacje

1. [Rekomendacja 1]
2. [Rekomendacja 2]
3. [Rekomendacja 3]

## Zatwierdzenie

- Tester: _________________ Data: _________
- Kierownik: _____________ Data: _________
```

### Publikacja wyników

```bash
# Skopiuj TEST_RESULTS.md do dokumentacji
cp TEST_RESULTS.md docs/test_results_2026-11-28.md

# Skopiuj logi
cp -r test_logs/ docs/logs_2026-11-28/

# Skopiuj nagrania wideo (jeśli są)
cp *.mp4 docs/videos/

# Wypush do repozytorium
git add docs/
git commit -m "Test results for 2026-11-28"
git push
```

---

## ⏱️ HARMONOGRAM TESTÓW

**Dzień 1 (Android):** 4 godziny
- Faza 1 (wszystkie etapy): 15 min + 10 min + 45 min + 30 min + 60 min + 15 min + 30 min + 10 min = 215 minut ≈ 3.5 godziny

**Dzień 2 (iOS):** 4 godziny
- Faza 2 (wszystkie etapy): ~3.5 godziny

**Dzień 3 (Analiza):** 2 godziny
- Analiza logów
- Raportowanie
- Publikacja wyników

**Razem:** ~10 godzin pracy testowej

---

## 🎯 CHECKLISTY

### Przed rozpoczęciem testów

- [ ] Środowisko przygotowane
- [ ] Obie aplikacje zainstalowane
- [ ] Sterownik włączony
- [ ] Bluetooth włączony na telefonach
- [ ] Terminal/PowerShell otwarty
- [ ] test_dashboard.html otwarty w przeglądarce
- [ ] TEST_PLAN.md przygotowany do wypełniania
- [ ] TEST_SCENARIOS.md dostępny do czytania
- [ ] Logi są zbierane

### Po ukończeniu każdej fazy

- [ ] Wszystkie testy zostały wykonane
- [ ] Wyniki zanotowane w TEST_PLAN.md
- [ ] Logi zebrane
- [ ] Nagrania wideo wykonane (jeśli możliwe)
- [ ] Porównania między aplikacjami zrobione

### Przed publikacją wyników

- [ ] TEST_RESULTS.md ukończony
- [ ] Logi wyeksportowane
- [ ] Problemy zaraportowane
- [ ] Rekomendacje napisane
- [ ] Wszystko wypushowane do git

---

## 📞 WSPARCIE

Jeśli napotkasz problemy:

1. Sprawdź `TEST_SCENARIOS.md` - może zawierać rozwiązanie
2. Sprawdź logi w `test_logs/` - mogą zawierać komunikat o błędzie
3. Sprawdź `README.md` - zawiera dodatkowe informacje o aplikacji
4. Zrób zrzut ekranu i zanotuj czas
5. Spróbuj powtórzyć test

---

## 📝 NOTATKI

```
Miejsce na notatki podczas testów:

[Tutaj można dodawać notatki ad-hoc]

```

---

**Powodzenia w testowaniu! 🎉**
