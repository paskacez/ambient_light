# 📚 INDEX DOKUMENTACJI TESTOWEJ
## AmbientCar - Kompleksowe Testowanie

**Utworzono:** 28 listopada 2026  
**Wersja pakietu:** 1.0

---

## 🎯 GDZIE ZACZĄĆ?

### Jeśli masz 5 minut
→ Czytaj: `TESTING_PACKAGE_SUMMARY.md`

### Jeśli masz 15 minut
→ Czytaj: `TEST_INSTRUCTIONS.md`

### Jeśli masz 30 minut
→ Czytaj: `TEST_EXECUTION_GUIDE.md`

### Jeśli chcesz testować teraz
→ Czytaj: `QUICK_CHECKLIST.md` i `TEST_SCENARIOS.md`

---

## 📖 DOKUMENTACJA TESTOWA

### Główne Dokumenty

#### 1. **TESTING_PACKAGE_SUMMARY.md** ⭐ START TUTAJ
   - **Opis:** Kompletne podsumowanie całego pakietu testowego
   - **Dla:** Wszystkich
   - **Czas czytania:** 5 minut
   - **Zawiera:**
     - Przegląd zawartości pakietu
     - Zakres testów (112 testów)
     - Jak zacząć (3 kroki)
     - Narzędzia i polecenia
     - FAQ
   
#### 2. **TEST_INSTRUCTIONS.md** ⭐ INSTRUKCJA STARTU
   - **Opis:** Krok po kroku instrukcja pierwszego dnia testów
   - **Dla:** Testera/QA
   - **Czas czytania:** 10 minut
   - **Zawiera:**
     - Krok 1-9 (od przygotowania do publikacji)
     - Checklist startu
     - Timeline testów (~5.5 godzin)
     - Szybki reference komend

#### 3. **TEST_PLAN.md** 📋 PLAN TESTÓW
   - **Opis:** Kompletny plan 112 testów z checklistami
   - **Dla:** QA/Kierownik testów
   - **Czas czytania:** 20 minut
   - **Zawiera:**
     - 7 kategorii testów
     - 112 konkretnych testów
     - Notatki do każdej kategorie
     - Kryteria akceptacji

#### 4. **TEST_SCENARIOS.md** 🎬 SCENARIUSZE
   - **Opis:** Szczegółowe krok-po-kroku scenariusze testów
   - **Dla:** Testera (podczas testów)
   - **Czas czytania:** 20 minut (przeglądanie)
   - **Zawiera:**
     - 7 pełnych scenariuszy
     - Instrukcje krok po kroku
     - Tabele pomiarów
     - Logi wyników
   - **Scenariusze:**
     - 1. Inicjalizacja i połączenie
     - 2. Zasilanie
     - 3. Kolory
     - 4. Jasność
     - 5. Efekty
     - 6. Prędkość
     - 7. Ustawienia pojazdu

#### 5. **TEST_EXECUTION_GUIDE.md** 📖 PEŁNY PRZEWODNIK
   - **Opis:** Pełny przewodnik wykonania testów
   - **Dla:** Kierownika testów/QA
   - **Czas czytania:** 30 minut
   - **Zawiera:**
     - Przygotowanie środowiska
     - Procedura testowania (Faza 1 i 2)
     - Zbieranie logów (Android/iOS)
     - Analiza wyników
     - Generowanie raportów
     - Harmonogram

#### 6. **QUICK_CHECKLIST.md** ✓ DO DRUKOWANIA
   - **Opis:** Szybka checklist do drukowania i wypełniania ołówkiem
   - **Dla:** Testera (podczas testów)
   - **Format:** Gotowy do drukowania (A4)
   - **Zawiera:**
     - Checklist dla każdego scenariusza
     - Tabele pomiarów
     - Miejsce na problemy
     - Zatwierdzenie testera

---

## 🛠️ NARZĘDZIA TESTOWE

### Skrypty

#### 1. **test_logger.dart**
   - **Przeznaczenie:** Automatyczne logowanie operacji BLE
   - **Użycie:** Zintegrowany w aplikacji Flutter
   - **Format logów:** Timestamp, Event Type, Szczegóły
   - **Logi zbiera:**
     - Komendy BLE (ZYCL i FFE0)
     - Zdarzenia połączenia
     - Akcje UI
     - Błędy

#### 2. **integration_test.dart**
   - **Przeznaczenie:** Testy jednostkowe komend
   - **Uruchomienie:** `flutter test test/integration_test.dart`
   - **Testuje:**
     - Prawidłowość komend ZYCL
     - Prawidłowość komend FFE0
     - Walidacja protokołu
   - **Rezultat:** Plik test_results.txt

#### 3. **Collect-TestLogs.ps1** (Windows)
   - **Przeznaczenie:** Automatyczne zbieranie logów z Android
   - **Uruchomienie:** `.\Collect-TestLogs.ps1 -AndroidDevice [id]`
   - **Zbiera:**
     - Android logcat
     - Flutter testy
     - Logi aplikacji
   - **Format:** Logi w `test_logs/session_[timestamp]/`

#### 4. **collect_test_logs.sh** (macOS/Linux)
   - **Przeznaczenie:** Analogicznie do PowerShell
   - **Uruchomienie:** `bash collect_test_logs.sh --android [device-id]`
   - **Funkcja:** Identyczna do wersji Windows

#### 5. **test_dashboard.html**
   - **Przeznaczenie:** Dashboard do śledzenia testów w real-time
   - **Uruchomienie:** `start test_dashboard.html` (lub `open` na macOS)
   - **Wyświetla:**
     - Statystyki dla każdego urządzenia/aplikacji
     - Logi BLE w real-time
     - Logi zdarzeń
     - Logi błędów
     - Progress bary
   - **Funkcje:**
     - Export wyników
     - Drukowanie raportu
     - Czyszczenie logów

---

## 📊 STRUKTURA LOGÓW

### Automatycznie Tworzona Struktura

```
test_logs/
├── session_[TIMESTAMP]/
│   ├── ble_commands_[timestamp].log      # Wszystkie komendy BLE
│   ├── events_[timestamp].log            # Zdarzenia połączenia, UI
│   ├── errors_[timestamp].log            # Wszystkie błędy
│   ├── android_[device-id]_[ts].log     # Android logcat
│   ├── ios_[device-id]_[ts].log         # iOS logs (jeśli dostępne)
│   ├── flutter_test_[timestamp].log      # Wyniki testów Flutter
│   ├── media/
│   │   ├── screenshots/
│   │   │   └── *.png
│   │   └── videos/
│   │       └── *.mp4
│   ├── QUICK_CHECKLIST.md                # Wypełniona checklist
│   └── TEST_RESULTS.md                   # Raport z wynikami
```

---

## ⚙️ PROCEDURY KROK PO KROKU

### Procedura 1: Uruchomienie Testów (15 minut)

1. Otwórz `TEST_INSTRUCTIONS.md`
2. Wykonaj Kroki 1-4
3. Uruchom zbieranie logów
4. Otwórz test_dashboard.html

### Procedura 2: Wykonanie Testu (10-30 minut)

1. Otwórz `TEST_SCENARIOS.md`
2. Wybrierz Scenariusz (1-7)
3. Czytaj instrukcje krok po kroku
4. Wykonaj test
5. Zanotuj wynik w `QUICK_CHECKLIST.md`

### Procedura 3: Zbieranie Wyników (1 minuta)

```powershell
# Android logcat (PowerShell)
adb logcat -v threadtime > test_logs\session_$(date +%Y%m%d_%H%M%S)\android.log
```

### Procedura 4: Analiza Wyników (30 minut)

1. Otwórz `test_dashboard.html`
2. Sprawdzić statystyki
3. Sprawdzić logi na błędy
4. Wypełnić `TEST_RESULTS.md`

### Procedura 5: Publikacja Wyników (5 minut)

```bash
git add test_logs/ QUICK_CHECKLIST.md TEST_RESULTS.md
git commit -m "Test results - Comparison of original vs new app"
git push
```

---

## 🎯 CELE TESTÓW

### Główny Cel
Potwierdzić że nowa aplikacja implementuje wszystkie funkcje oryginalnej aplikacji prawidłowo.

### Cele Szczegółowe
1. ✓ Wszystkie 112 testów zaliczone
2. ✓ Obie aplikacje wysyłają identyczne komendy BLE
3. ✓ Fizyczne światła reagują identycznie
4. ✓ Interfejs reaguje prawidłowo
5. ✓ Czasy odzewu < 500ms
6. ✓ Brak błędów w logach
7. ✓ Pełna kompatybilność między platformami

---

## 📈 METRYKI SUKCESU

**Test jest zaliczony, gdy:**
- Obie aplikacje (oryg + nowa) wysyłają identyczne komendy BLE ✓
- Fizyczne światła w samochodzie reagują identycznie ✓
- Interfejs aplikacji reaguje prawidłowo ✓
- Brak błędów w logach BLE ✓
- Czas odzewu < 500ms ✓
- Funkcja działa na obu platformach (Android + iOS) ✓

**Test jest niezaliczony, gdy:**
- Aplikacja wysyła nieprawidłową komendę ✗
- Aplikacja wysyła komendę w złym formacie ✗
- Fizyczne światła nie reagują lub reagują inaczej ✗
- Interfejs wyświetla błędy lub się zawiesza ✗
- Czas odzewu > 500ms ✗
- Błędy w logach BLE ✗

---

## 🔍 JAK CZYTAĆ LOGI

### Format Loga BLE
```
[2026-11-28 15:30:45.123] [ZYCL_COMMAND] setColor Red
  HEX: 5B 30 36 66 66 30 30 30 30 5D
  ASCII: [06ff0000]
---
```

### Format Loga Zdarzenia
```
[2026-11-28 15:30:45.456] [CONNECTION_SUCCESS] Device: ZYCL, Type: ZYCL
  Details: Device connected successfully
---
```

### Format Loga Błędu
```
[2026-11-28 15:30:45.789] [ERROR] Connection failed
  Context: Device unreachable
  StackTrace: ...
---
```

---

## 📱 URZĄDZENIA DO TESTÓW

### Android
- **Wymagane:** Android 12+
- **Bluetooth:** LE (Bluetooth Low Energy)
- **Uprawnienia:** Bluetooth Scan, Bluetooth Connect

### iOS
- **Wymagane:** iOS 15+
- **Bluetooth:** LE (Bluetooth Low Energy)
- **Uprawnienia:** Bluetooth

### Sterownik
- **Typ:** ZYCL
- **Usługa:** FFE0 (UUID: 0000ffe0-0000-1000-8000-00805f9b34fb)
- **Charakterystyka Notify:** FFE1
- **Charakterystyka Write:** FFE2

---

## 🎓 QUICKSTART

**Dla tych co czyta ostatecznie:**

1. Otwórz `TEST_INSTRUCTIONS.md`
2. Wykonaj Kroki 1-4
3. Otwórz `QUICK_CHECKLIST.md`
4. Otwórz `TEST_SCENARIOS.md`
5. Zacznij od Scenariusza 1
6. Po każdym scenariuszu: zanotuj w QUICK_CHECKLIST
7. Po wszystkich scenariuszach: otwórz test_dashboard.html
8. Sprawdź statystyki
9. Utwórz `TEST_RESULTS.md`
10. Wypush do git

**Gotowe! 🎉**

---

## 📝 NOTATKI

```
Miejsce na uwagi dotyczące całego pakietu testowego:

[Tutaj można dodawać notatki]

```

---

## ✅ CHECKLIST PAKIETU

- [x] TEST_PLAN.md - Kompletny plan 112 testów
- [x] TEST_SCENARIOS.md - Szczegółowe scenariusze
- [x] QUICK_CHECKLIST.md - Checklist do drukowania
- [x] TEST_EXECUTION_GUIDE.md - Pełny przewodnik
- [x] TEST_INSTRUCTIONS.md - Instrukcja startu
- [x] TESTING_PACKAGE_SUMMARY.md - Podsumowanie
- [x] test_logger.dart - Logger BLE
- [x] integration_test.dart - Testy jednostkowe
- [x] Collect-TestLogs.ps1 - Zbieranie logów (Windows)
- [x] collect_test_logs.sh - Zbieranie logów (Unix)
- [x] test_dashboard.html - Dashboard testowy
- [x] TESTING_INDEX.md - Ten plik

**Status pakietu: ✅ KOMPLETNY I GOTOWY DO UŻYTKU**

---

**Generowane:** 28 listopada 2026  
**Wersja:** 1.0  
**Ostatnia aktualizacja:** 2026-11-28  
**Status:** ✅ Gotowy

