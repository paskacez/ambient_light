# 🧪 SZYBKA CHECKLIST TESTÓW
## AmbientCar - Porównanie Aplikacji

**Data:** ________________  
**Tester:** ________________  
**Urządzenia:** Android ________, iOS ________

---

## CZĘŚĆ 1: INICJALIZACJA (Test 1 - Scenariusz 1)

### Android - Oryg App
- [ ] Skanowanie: ZYCL znaleziony (RSSI: ____)
- [ ] Połączenie: Status = AKTYWNE
- [ ] Czas połączenia: ____ sekund
- [ ] Ikona Bluetooth: Zaznaczona

### Android - Nowa App
- [ ] Skanowanie: ZYCL znaleziony (RSSI: ____)
- [ ] Połączenie: Status = AKTYWNE
- [ ] Czas połączenia: ____ sekund
- [ ] Ikona Bluetooth: Zaznaczona

### iOS - Oryg App
- [ ] Skanowanie: ZYCL znaleziony (RSSI: ____)
- [ ] Połączenie: Status = AKTYWNE
- [ ] Czas połączenia: ____ sekund
- [ ] Ikona Bluetooth: Zaznaczona

### iOS - Nowa App
- [ ] Skanowanie: ZYCL znaleziony (RSSI: ____)
- [ ] Połączenie: Status = AKTYWNE
- [ ] Czas połączenia: ____ sekund
- [ ] Ikona Bluetooth: Zaznaczona

**Wynik Inicjalizacji:**
- Oryg App: [ ] ZALICZONY [ ] NIEZALICZONY
- Nowa App: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 2: ZASILANIE (Test 2 - Scenariusz 2)

### Android
- [ ] Oryg: Włączenie zasilania ON - Czas: ____ ms
- [ ] Oryg: Wyłączenie zasilania OFF - Czas: ____ ms
- [ ] Nowa: Włączenie zasilania ON - Czas: ____ ms
- [ ] Nowa: Wyłączenie zasilania OFF - Czas: ____ ms

### iOS
- [ ] Oryg: Włączenie zasilania ON - Czas: ____ ms
- [ ] Oryg: Wyłączenie zasilania OFF - Czas: ____ ms
- [ ] Nowa: Włączenie zasilania ON - Czas: ____ ms
- [ ] Nowa: Wyłączenie zasilania OFF - Czas: ____ ms

**Wynik Zasilania:**
- Oryg App: [ ] ZALICZONY [ ] NIEZALICZONY
- Nowa App: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 3: KOLORY (Test 3 - Scenariusz 3)

### Presety Kolorów
Legenda: ✓ = Prawidłowy, ✗ = Nieprawidłowy, ~ = Częściowy

| Kolor | Oryg Czas | Nowa Czas | Oryg OK | Nowa OK | Równe |
|-------|-----------|-----------|---------|---------|-------|
| Czerwony | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Niebieski | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Zielony | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Cyjan | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Fioletowy | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Pomarańczowy | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |
| Zimny Biały | ___ ms | ___ ms | ✓✗~ | ✓✗~ | ✓✗ |

### Color Picker
- [ ] Oryg: Color Picker otwiera się
- [ ] Nowa: Color Picker otwiera się
- [ ] Oryg: Niestandardowy kolor wysyła [06RRGGBB]
- [ ] Nowa: Niestandardowy kolor wysyła [06RRGGBB]

### Strefy Kolorów (ZYCL)
- [ ] Oryg: Strefa 1 wysyła [10RRGGBB]
- [ ] Nowa: Strefa 1 wysyła [10RRGGBB]
- [ ] Oryg: Strefa 2 wysyła [09RRGGBB]
- [ ] Nowa: Strefa 2 wysyła [09RRGGBB]

**Wynik Kolorów:**
- Android Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- Android Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 4: JASNOŚĆ (Test 4 - Scenariusz 4)

### Deska Rozdzielcza
- [ ] Oryg: Poziom 0-9 działa
- [ ] Nowa: Poziom 0-9 działa
- [ ] Oryg: Inne kanały bez zmian
- [ ] Nowa: Inne kanały bez zmian

### Drzwi
- [ ] Oryg: Poziom 0-9 działa
- [ ] Nowa: Poziom 0-9 działa
- [ ] Oryg: Inne kanały bez zmian
- [ ] Nowa: Inne kanały bez zmian

### Przestrzeń Nóg
- [ ] Oryg: Poziom 0-9 działa
- [ ] Nowa: Poziom 0-9 działa
- [ ] Oryg: Inne kanały bez zmian
- [ ] Nowa: Inne kanały bez zmian

**Wynik Jasności:**
- Android Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- Android Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 5: EFEKTY (Test 5 - Scenariusz 5)

### Full Color Effects (21 efektów)
- [ ] Oryg: Testowanych 5 efektów - Wszyscy działają
- [ ] Nowa: Testowanych 5 efektów - Wszyscy działają
- [ ] Oryg: Komendy wysyłane [04xx]
- [ ] Nowa: Komendy wysyłane [04xx]

### Symphony Effects (28 efektów)
- [ ] Oryg: Testowanych 5 efektów - Wszyscy działają
- [ ] Nowa: Testowanych 5 efektów - Wszyscy działają
- [ ] Oryg: Komendy wysyłane [1Exx]
- [ ] Nowa: Komendy wysyłane [1Exx]

### Quick Effects (6 efektów)
- [ ] Oryg: Testowanych 6 efektów - Wszyscy działają
- [ ] Nowa: Testowanych 6 efektów - Wszyscy działają
- [ ] Oryg: Komendy wysyłane [29xx]
- [ ] Nowa: Komendy wysyłane [29xx]

**Wynik Efektów:**
- Android Oryg: [ ] ZALICZONY [ ] NIEZALICZONY (_/55 efektów OK)
- Android Nowa: [ ] ZALICZONY [ ] NIEZALICZONY (_/55 efektów OK)
- iOS Oryg: [ ] ZALICZONY [ ] NIEZALICZONY (_/55 efektów OK)
- iOS Nowa: [ ] ZALICZONY [ ] NIEZALICZONY (_/55 efektów OK)
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 6: PRĘDKOŚĆ (Test 6 - Scenariusz 6)

### Regulacja Prędkości
- [ ] Oryg: Prędkość 1 (wolna) - Widoczna
- [ ] Oryg: Prędkość 50 (średnia) - Widoczna
- [ ] Oryg: Prędkość 100 (szybka) - Widoczna
- [ ] Nowa: Prędkość 1 (wolna) - Widoczna
- [ ] Nowa: Prędkość 50 (średnia) - Widoczna
- [ ] Nowa: Prędkość 100 (szybka) - Widoczna

**Wynik Prędkości:**
- Android Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- Android Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## CZĘŚĆ 7: USTAWIENIA POJAZDU (Test 7 - Scenariusz 7)

### Funkcje Pojazdu
- [ ] Oryg: Testowanych 3 przełączniki - Wszyscy działają
- [ ] Nowa: Testowanych 3 przełączniki - Wszyscy działają
- [ ] Oryg: Komendy wysyłane [30-35xx], [44xx]
- [ ] Nowa: Komendy wysyłane [30-35xx], [44xx]

### Tryby Powitania
- [ ] Oryg: Testowanych 5 trybów - Wszyscy działają
- [ ] Nowa: Testowanych 5 trybów - Wszyscy działają
- [ ] Oryg: Komendy wysyłane [38xx]
- [ ] Nowa: Komendy wysyłane [38xx]

**Wynik Ustawień Pojazdu:**
- Android Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- Android Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Oryg: [ ] ZALICZONY [ ] NIEZALICZONY
- iOS Nowa: [ ] ZALICZONY [ ] NIEZALICZONY
- Porównanie: [ ] IDENTYCZNE [ ] RÓŻNE

---

## PODSUMOWANIE

| Test | Android Oryg | Android Nowa | iOS Oryg | iOS Nowa | Porównanie |
|------|--------------|--------------|----------|----------|-----------|
| Inicjalizacja | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Zasilanie | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Kolory | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Jasność | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Efekty | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Prędkość | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |
| Ustawienia | ✓✗ | ✓✗ | ✓✗ | ✓✗ | RÓWNE/RÓŻNE |

**Łącznie:**
- Testy zaliczone: ___/28
- Aplikacja oryginalna: ___/14 ✓
- Aplikacja nowa: ___/14 ✓
- Spójność pomiędzy aplikacjami: [ ] 100% [ ] > 90% [ ] > 80% [ ] < 80%

---

## PROBLEMY ZNALEZIONE

1. **Problem:** ____________________________
   - Aplikacja: [ ] Oryg [ ] Nowa [ ] Obie
   - Urządzenie: [ ] Android [ ] iOS [ ] Obie
   - Komenda prawidłowa: ___________________
   - Komenda wysłana: ____________________
   - Numer testu: ___

2. **Problem:** ____________________________
   - Aplikacja: [ ] Oryg [ ] Nowa [ ] Obie
   - Urządzenie: [ ] Android [ ] iOS [ ] Obie
   - Komenda prawidłowa: ___________________
   - Komenda wysłana: ____________________
   - Numer testu: ___

3. **Problem:** ____________________________
   - Aplikacja: [ ] Oryg [ ] Nowa [ ] Obie
   - Urządzenie: [ ] Android [ ] iOS [ ] Obie
   - Komenda prawidłowa: ___________________
   - Komenda wysłana: ____________________
   - Numer testu: ___

---

## OBSERWACJE I NOTATKI

```
[Miejsce na dodatkowe notatki]

```

---

## ZATWIERDZENIE

**Tester:** _________________ Data: ___ / ___ / _____  
**Podpis:** _________________________________

**Kierownik:** _________________ Data: ___ / ___ / _____  
**Podpis:** _________________________________

---

**Logi zebrane w:** `test_logs/session_[timestamp]/`  
**Raport dostępny w:** `TEST_RESULTS.md`

