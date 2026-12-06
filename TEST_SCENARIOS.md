# Scenariusze Testowe - AmbientCar
## Instrukcje krok po kroku dla testów na Android i iOS

---

## PRZYGOTOWANIE ŚRODOWISKA

### Wymagane urządzenia:
- Laptop z zainstalowanymi: Android SDK, Xcode (iOS), Flutter SDK
- Telefon Android (Android 12+)
- Telefon iOS (iOS 15+)
- Sterownik ZYCL podłączony do pojazdu
- Oryginalną aplikację zainstalowaną na obu telefonach
- Nową aplikację zainstalowaną na obu telefonach

### Przygotowanie:
1. Wyłącz WiFi na obu telefonach
2. Włącz Bluetooth na obu telefonach
3. Uruchom sterownik ZYCL
4. Otwórz Terminal/CMD na laptopie
5. Przejdź do folderu projektu: `cd C:\Projects\ambient_light`

---

## SCENARIUSZ 1: INICJALIZACJA I POŁĄCZENIE

### Android - Aplikacja Oryginalna

**Test 1.1: Skanowanie Bluetooth**
```
1. Otwórz aplikację oryginalną na Android
2. Obserwuj ekran główny
3. Sprawdź status: powinno być "OFFLINE" lub "SZUKANIE"
4. Dotknij ikony Bluetooth (lewy górny róg)
5. Poczekaj 10 sekund na skanowanie
6. Sprawdź czy ZYCL pojawił się na liście
7. Zanotuj RSSI (siła sygnału) - np. -50 dBm
8. Zrób zrzut ekranu
```

**Oczekiwany wynik:**
- Lista urządzeń zawiera "ZYCL" lub podobną nazwę
- RSSI jest w rozsądnym zakresie (-90 do -20 dBm)
- Nazwa urządzenia jest czytelna

**Log:**
```
[ANDROID_APP_ORIGINAL] 
- Test: Skanowanie Bluetooth
- Wynik: ZALICZONY / NIEZALICZONY
- Urządzenie znalezione: ZYCL
- RSSI: -XX dBm
- Czas skanowania: XX sekund
```

**Test 1.2: Połączenie**
```
1. Dotknij urządzenia ZYCL na liście
2. Obserwuj postęp łączenia
3. Poczekaj max 10 sekund
4. Sprawdź czy status zmienił się na "AKTYWNE"
5. Ikona Bluetooth powinna być zaznaczona
6. Zrób zrzut ekranu
```

**Oczekiwany wynik:**
- Status zmienia się na "AKTYWNE"
- Ikona Bluetooth pokazuje "podłączono"
- Aplikacja nie zawiesza się

**Log:**
```
[ANDROID_APP_ORIGINAL]
- Test: Połączenie z ZYCL
- Wynik: ZALICZONY / NIEZALICZONY
- Czas połączenia: XX sekund
- Status: AKTYWNE
```

### Android - Aplikacja Nowa

**Test 1.3: Skanowanie Bluetooth**
```
1. Otwórz aplikację nową na Android
2. Powtórz kroki jak w Test 1.1
3. Porównaj wyniki
4. Urządzenia powinny być identyczne
```

**Porównanie:**
- Obie aplikacje znajdują ten sam sterownik: ✓ / ✗
- RSSI jest zbliżone: ✓ / ✗
- Nazwa jest identyczna: ✓ / ✗

**Test 1.4: Połączenie**
```
1. Powtórz Test 1.2 z nową aplikacją
2. Porównaj czas połączenia
3. Porównaj interfejs
```

**Porównanie:**
- Czas połączenia < 10 sekund: ✓ / ✗
- Status zmienia się identycznie: ✓ / ✗
- Interfejs reaguje tak samo: ✓ / ✗

---

## SCENARIUSZ 2: TESTY ZASILANIA

### Android - Obie aplikacje

**Test 2.1: Włączanie zasilania**
```
# Aplikacja Oryginalna
1. Upewnij się że jesteś podłączony do ZYCL
2. Zaobserwuj switch zasilania na górze aplikacji
3. Powinno być wyłączone (OFF)
4. Dotknij switcha
5. Sprawdź czy światła w samochodzie włączają się
6. Obserwuj wnętrze samochodu i doklonicz zmiany
7. Zanotuj czas odzewu (od dotknięcia do zmiany światła)
8. Zrób nagranie wideo (ważne dla porównania!)

# Aplikacja Nowa
9. Wyłącz światła (dotknij switch OFF)
10. Poczekaj 2 sekundy
11. Powtórz kroki 2-8 z nową aplikacją
12. Porównaj czas odzewu i efekt wizualny
```

**Pomiary:**
```
Aplikacja Oryginalna:
- Czas odzewu: XX ms
- Jaskrawość światła: (0-100%)
- Video: original_android_power_on.mp4

Aplikacja Nowa:
- Czas odzewu: XX ms
- Jaskrawość światła: (0-100%)
- Video: new_android_power_on.mp4

Porównanie: IDENTYCZNE / RÓŻNE
```

**Test 2.2: Wyłączanie zasilania**
```
1. Switch powinien być teraz włączony (ON)
2. Dotknij switcha
3. Sprawdź czy światła wyłączają się
4. Zanotuj czas odzewu
5. Powtórz dla obu aplikacji
```

**Pomiary:**
```
Aplikacja Oryginalna:
- Czas odzewu OFF: XX ms
- Wyłączenie światła: TAK/NIE

Aplikacja Nowa:
- Czas odzewu OFF: XX ms
- Wyłączenie światła: TAK/NIE

Porównanie: IDENTYCZNE / RÓŻNE
```

---

## SCENARIUSZ 3: TESTY KOLORÓW

### Android - Aplikacja Oryginalna

**Test 3.1: Presets - Czerwony**
```
1. Upewnij się że zasilanie jest włączone
2. Przejdź do karty "Kolory" (tab Palette)
3. Sprawdź dostępne presety
4. Dotknij "Czerwony"
5. Obserwuj zmianę światła w samochodzie
6. Zanotuj czas odzewu
7. Spróbuj zobaczyć jaki jest dokładnie odcień
8. Zrób zrzut ekranu i wideo
```

**Oczekiwany wynik:**
- Światło zmienia się na CZEWONE
- Czas odzewu < 500ms
- Kolor jest konsystentny na całym oświetleniu

**Log:**
```
[TEST_3.1_ANDROID_ORIGINAL]
Kolor: Czerwony
- Czas odzewu: XX ms
- Kolor właściwy: TAK/NIE
- Jaskrawość: XX%
- Status: ZALICZONY/NIEZALICZONY
```

**Test 3.2: Presets - Niebieski, Zielony, Cyjan, Fioletowy, Pomarańczowy, Zimny Biały**
```
1. Powtórz Test 3.1 dla każdego koloru
2. Czekaj 2 sekundy między zmianami
3. Zanotuj każdy wynik
```

**Test 3.3: Kolor niestandardowy (Color Picker)**
```
1. Poszukaj przycisku "Niestandardowy" lub otwórz Color Picker
2. Wybierz kolor z zakresu kolorów
3. Obserwuj zmianę światła w samochodzie
4. Spróbuj kilka kolorów:
   - Różowy (FF69B4)
   - Pomarańczowy/Żółty (FFA500)
   - Jasnozielony (00FF00)
5. Zanotuj czy aplikacja wysyła komendę [06RRGGBB]
```

**Log:**
```
[TEST_3.3_ANDROID_ORIGINAL]
Color Picker Test:
- Różowy: ZALICZONY/NIEZALICZONY
- Żółty: ZALICZONY/NIEZALICZONY
- Jasnozielony: ZALICZONY/NIEZALICZONY
```

### Android - Aplikacja Nowa

**Test 3.4-3.6: Powtórz testy 3.1-3.3 z nową aplikacją**
```
1. Otwórz nową aplikację
2. Powtórz wszystkie testy kolorów
3. Porównaj wyniki z aplikacją oryginalną
```

**Porównanie:**
```
Czerwony:
- Oryg: XX ms, Nowa: XX ms, Różnica: XX ms ✓/✗
- Kolor identyczny: ✓/✗

Niebieski:
- Oryg: XX ms, Nowa: XX ms, Różnica: XX ms ✓/✗
- Kolor identyczny: ✓/✗

[... pozostałe kolory ...]

Color Picker:
- Oryg wysyła prawidłową komendę: ✓/✗
- Nowa wysyła prawidłową komendę: ✓/✗
- Wyniki identyczne: ✓/✗
```

---

## SCENARIUSZ 4: TESTY JASNOŚCI

### Android - Obie aplikacje

**Test 4.1: Jasność - Deska rozdzielcza**
```
1. Upewnij się że zasilanie jest włączone
2. Obserwuj diagram wnętrza samochodu
3. Dotknij obszaru DESKA ROZDZIELCZA (środek górny)
4. Powinien pojawić się suwak lub przyciski 0-9
5. Ustaw poziom na 0 (minimum)
6. Obserwuj zmianę światła deski
7. Ustaw poziom na 9 (maximum)
8. Obserwuj zmianę światła deski
9. Zanotuj czy zmiana jest płynna i widoczna
10. Zanotuj czy inne kanały nie zmieniają się
```

**Pomiary:**
```
Aplikacja Oryginalna:
- Poziom 0 → światło wyłącza się: TAK/NIE
- Poziom 9 → światło maksymalne: TAK/NIE
- Płynna zmiana 0→5→9: TAK/NIE
- Inne kanały bez zmian: TAK/NIE

Aplikacja Nowa:
- Poziom 0 → światło wyłącza się: TAK/NIE
- Poziom 9 → światło maksymalne: TAK/NIE
- Płynna zmiana 0→5→9: TAK/NIE
- Inne kanały bez zmian: TAK/NIE

Porównanie: IDENTYCZNE/RÓŻNE
```

**Test 4.2: Jasność - Drzwi**
```
1. Dotknij obszaru DRZWI (lewy/prawy bok)
2. Powtórz Test 4.1 dla drzwi
3. Obserwuj czy zmienia się tylko oświetlenie drzwi
```

**Test 4.3: Jasność - Przestrzeń nóg**
```
1. Dotknij obszaru PRZESTRZEŃ NÓG (dolny bok)
2. Powtórz Test 4.1 dla przestrzeni nóg
3. Obserwuj czy zmienia się tylko oświetlenie nóg
```

**Test 4.4: Niezależność kanałów**
```
1. Ustaw: Deska=9, Drzwi=0, Nogi=5
2. Obserwuj każdy obszar
3. Deska powinna być jasna: TAK/NIE
4. Drzwi powinny być ciemne: TAK/NIE
5. Nogi powinny być średnie: TAK/NIE
```

---

## SCENARIUSZ 5: TESTY EFEKTÓW

### Android - Aplikacja Oryginalna

**Test 5.1: Pełnokolorowe efekty (Full Color Effects)**
```
1. Przejdź do karty "Efekty"
2. Powinni być sekcja "Pełnokolorowe efekty"
3. Powinienieś zobaczyć listę takich jak:
   - Kolor stały 1-3
   - Oddech 1-3
   - Gradient 1-6
   - Stroboskop 1-3
   - Rytm muzyki 1-3
   - Tryb sportowy 1-3

4. Dotknij "Kolor stały 1"
5. Obserwuj zmianę na świetle (powinno być stałe)
6. Zanotuj czas odzewu
7. Dotknij "Oddech 1"
8. Obserwuj pulsowanie światła
9. Zanotuj czas odzewu
10. Powtórz dla min. 5 efektów
```

**Log:**
```
[TEST_5.1_ANDROID_ORIGINAL]
Full Color Effects:
- Kolor stały 1: ZALICZONY/NIEZALICZONY (XX ms)
- Oddech 1: ZALICZONY/NIEZALICZONY (XX ms)
- Gradient 1: ZALICZONY/NIEZALICZONY (XX ms)
- Stroboskop 1: ZALICZONY/NIEZALICZONY (XX ms)
- Rytm muzyki 1: ZALICZONY/NIEZALICZONY (XX ms)
```

**Test 5.2: Efekty Symfonia (Symphony Effects)**
```
1. Poszukaj sekcji "Efekty Symfonia"
2. Powinienieś zobaczyć listę 28 efektów
3. Dotknij "Symfonia 1"
4. Obserwuj efekt (animacja/sekwencja świateł)
5. Powtórz dla min. 5 efektów
6. Zanotuj czy każdy efekt jest różny i działa
```

**Test 5.3: Szybkie efekty (Quick Effects)**
```
1. Poszukaj sekcji "Szybkie efekty"
2. Powinienieś zobaczyć 6 efektów:
   - Pulsowanie
   - Tęcza
   - Stroboskop
   - Oddech
   - Fala
   - Rytm muzyki

3. Dotknij każdego i obserwuj efekt
4. Zanotuj czy każdy efekt działa
```

### Android - Aplikacja Nowa

**Test 5.4-5.6: Powtórz testy 5.1-5.3 z nową aplikacją**
```
1. Powtórz wszystkie testy efektów z nową aplikacją
2. Porównaj wyniki
```

**Porównanie:**
```
Full Color Effects:
- Orygina: X efektów działa, Y nie
- Nowa: X efektów działa, Y nie
- Wyniki identyczne: TAK/NIE

Symphony Effects:
- Orygina: X efektów działa, Y nie
- Nowa: X efektów działa, Y nie
- Wyniki identyczne: TAK/NIE

Quick Effects:
- Orygina: X efektów działa, Y nie
- Nowa: X efektów działa, Y nie
- Wyniki identyczne: TAK/NIE
```

---

## SCENARIUSZ 6: TESTY PRĘDKOŚCI

### Android - Obie aplikacje

**Test 6.1: Regulacja prędkości efektu**
```
1. Ustaw efekt "Oddech" lub inny animowany
2. Poszukaj suwaka prędkości
3. Ustaw prędkość na minimum (1)
4. Obserwuj efekt (powinien być wolny)
5. Zanotuj typ animacji
6. Ustaw prędkość na medium (50)
7. Obserwuj zmianę
8. Ustaw prędkość na maximum (100)
9. Obserwuj zmianę (powinien być szybki)
10. Zanotuj różnice dla obu aplikacji
```

**Pomiary:**
```
Aplikacja Oryginalna:
- Prędkość 1: Efekt wolny, widoczny: TAK/NIE
- Prędkość 50: Efekt średni: TAK/NIE
- Prędkość 100: Efekt szybki: TAK/NIE
- Płynna zmiana: TAK/NIE

Aplikacja Nowa:
- Prędkość 1: Efekt wolny, widoczny: TAK/NIE
- Prędkość 50: Efekt średni: TAK/NIE
- Prędkość 100: Efekt szybki: TAK/NIE
- Płynna zmiana: TAK/NIE

Porównanie: IDENTYCZNE/RÓŻNE
```

---

## SCENARIUSZ 7: TESTY USTAWIEŃ POJAZDU

### Android - Aplikacja Oryginalna

**Test 7.1: Funkcje pojazdu**
```
1. Przejdź do karty "Pojazd"
2. Powinienieś zobaczyć sekcję "Funkcje pojazdu"
3. Powinienieś zobaczyć listę przełączników
4. Każdy przełącznik powinien mieć opis, np:
   - Automatyczne wył. po wyłączeniu silnika
   - Efekt otwarcia drzwi
   - Efekt zamknięcia drzwi
   - [itp.]

5. Dotknij przełącznika 1 (włącz)
6. Zaobserwuj czy pojawia się zmiana (może być subtelna)
7. Dotknij przełącznika 1 (wyłącz)
8. Zaobserwuj zmianę
9. Powtórz dla min. 3 przełączników
```

**Log:**
```
[TEST_7.1_ANDROID_ORIGINAL]
Vehicle Options:
- Opcja 1: Zmienia się TAK/NIE
- Opcja 2: Zmienia się TAK/NIE
- Opcja 3: Zmienia się TAK/NIE
- Status: ZALICZONY/NIEZALICZONY
```

**Test 7.2: Tryb powitania (Welcome Mode)**
```
1. Poszukaj sekcji "Tryb powitania"
2. Powinienieś zobaczyć listę 15 trybów z kolorami
3. Dotknij "Czerwono-pomarańczowy 1"
4. Obserwuj efekt w samochodzie
5. Powtórz dla 5 trybów
6. Zanotuj czy każdy ma inny kolor
```

**Log:**
```
[TEST_7.2_ANDROID_ORIGINAL]
Welcome Modes:
- Czerwono-pomarańczowy 1: Kolor poprawny TAK/NIE
- Niebieski 1: Kolor poprawny TAK/NIE
- Różowy: Kolor poprawny TAK/NIE
- Status: ZALICZONY/NIEZALICZONY
```

### Android - Aplikacja Nowa

**Test 7.3-7.4: Powtórz testy 7.1-7.2 z nową aplikacją**

---

## SCENARIUSZ 8: TESTY iOS

### iOS - Aplikacja Oryginalna

**Test 8.1-8.7: Powtórz wszystkie testy 1.1-7.4 na iOS**
```
Uwaga: Procedura jest identyczna, ale interfejs iOS może wyglądać inaczej
1. Utwórz identyczne logi dla iOS
2. Porównaj wyniki Android vs iOS
3. Obserwuj czy funkcjonalność jest identyczna
```

---

## ZBIERANIE LOGÓW

### Polecenia do uruchomienia w Terminal/PowerShell

**Android - Zbieranie logów logcat:**
```powershell
# PowerShell (Windows)
adb logcat -v threadtime > logs\android_session_$(Get-Date -Format "yyyyMMdd_HHmmss").log

# Bash (macOS/Linux)
adb logcat -v threadtime > logs/android_session_$(date +%Y%m%d_%H%M%S).log
```

**iOS - Zbieranie logów (requires Xcode):**
```bash
xcrun simctl spawn booted log stream --predicate 'process == "AmbientCar"' > logs/ios_session_$(date +%Y%m%d_%H%M%S).log
```

**Flutter - Zbieranie testów:**
```bash
flutter test --verbose > logs/flutter_test_$(date +%Y%m%d_%H%M%S).log
```

---

## NOTATKI Z TESTÓW

```
=== NOTATKI OGÓLNE ===
Data testu: ________________
Tester: ________________
Warunki: Samochód zaparko
wany, Bluetooth włączony, Sterownik włączony

Android:
- Urządzenie: ________________
- Wersja systemu: ________________
- Wersja aplikacji (oryg): ________________
- Wersja aplikacji (nowa): ________________

iOS:
- Urządzenie: ________________
- Wersja systemu: ________________
- Wersja aplikacji (oryg): ________________
- Wersja aplikacji (nowa): ________________

=== WYNIKI OGÓLNE ===
Wszystkie testy zaliczone: TAK / NIE
Liczba zaliczonych testów: ___/___
Liczba niezaliczonych testów: ___/___

=== PROBLEMY ===
1. ________________
2. ________________
3. ________________

=== REKOMENDACJE ===
1. ________________
2. ________________
3. ________________
```

---

## KONIEC SCENARIUSZY TESTOWYCH
