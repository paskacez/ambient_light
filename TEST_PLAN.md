# Plan Kompleksowych Testów AmbientCar
## Porównanie Aplikacji Oryginalnej vs Nowej

**Data**: 28 listopada 2026
**Urządzenia**: 
- Laptop (sterowanie)
- Telefon Android (Test 1)
- Telefon iOS (Test 2)
- Sterownik ZYCL (podłączony do pojazdu)

---

## 1. TESTY INICJALIZACJI I POŁĄCZENIA (Oba systemy)

### 1.1 Skanowanie Bluetooth
- [ ] **1.1.1 Android**: Aplikacja wyświetla listę dostępnych urządzeń
- [ ] **1.1.2 iOS**: Aplikacja wyświetla listę dostępnych urządzeń
- [ ] **1.1.3 Android**: Sterownik ZYCL pojawia się w liście
- [ ] **1.1.4 iOS**: Sterownik ZYCL pojawia się w liście
- [ ] **1.1.5 Android**: Obie aplikacje (oryg + nowa) pokazują ten sam sterownik
- [ ] **1.1.6 iOS**: Obie aplikacje (oryg + nowa) pokazują ten sam sterownik

### 1.2 Połączenie z sterownikiem
- [ ] **1.2.1 Android**: Aplikacja łączy się z ZYCL
- [ ] **1.2.2 iOS**: Aplikacja łączy się z ZYCL
- [ ] **1.2.3 Android**: Status zmienia się na "AKTYWNE"
- [ ] **1.2.4 iOS**: Status zmienia się na "AKTYWNE"
- [ ] **1.2.5 Android**: Ponowne połączenie po rozłączeniu działa
- [ ] **1.2.6 iOS**: Ponowne połączenie po rozłączeniu działa
- [ ] **1.2.7 Android**: Obie aplikacje mogą się łączyć (jedna po drugiej)
- [ ] **1.2.8 iOS**: Obie aplikacje mogą się łączyć (jedna po drugiej)

---

## 2. TESTY ZASILANIA (Oba systemy)

### 2.1 Włączanie/Wyłączanie
- [ ] **2.1.1 Android**: Switch zasilania włącza światła (komendy wysyłane)
- [ ] **2.1.2 iOS**: Switch zasilania włącza światła (komendy wysyłane)
- [ ] **2.1.3 Android**: Switch wyłącza światła
- [ ] **2.1.4 iOS**: Switch wyłącza światła
- [ ] **2.1.5 Android**: Oryginalna aplikacja: zasilanie ON/OFF
- [ ] **2.1.6 iOS**: Oryginalna aplikacja: zasilanie ON/OFF
- [ ] **2.1.7 Android**: Nowa aplikacja reaguje identycznie
- [ ] **2.1.8 iOS**: Nowa aplikacja reaguje identycznie

### 2.2 Synchronizacja stanu
- [ ] **2.1.9 Android**: Stan przełącznika zsynchronizowany z rzeczywistością
- [ ] **2.1.10 iOS**: Stan przełącznika zsynchronizowany z rzeczywistością

---

## 3. TESTY KOLORÓW (Oba systemy)

### 3.1 Presety kolorów
Kolory do testowania: Czerwony, Niebieski, Zielony, Cyjan, Fioletowy, Pomarańczowy, Zimny Biały

- [ ] **3.1.1 Android**: Czerwony - światło zmienia się na czerwone
- [ ] **3.1.2 iOS**: Czerwony - światło zmienia się na czerwone
- [ ] **3.1.3 Android**: Niebieski - światło zmienia się na niebieskie
- [ ] **3.1.4 iOS**: Niebieski - światło zmienia się na niebieskie
- [ ] **3.1.5 Android**: Zielony - światło zmienia się na zielone
- [ ] **3.1.6 iOS**: Zielony - światło zmienia się na zielone
- [ ] **3.1.7 Android**: Cyjan, Fioletowy, Pomarańczowy - zmiana widoczna
- [ ] **3.1.8 iOS**: Cyjan, Fioletowy, Pomarańczowy - zmiana widoczna
- [ ] **3.1.9 Android**: Zimny Biały (E6F4FF) - prawidłowy kolor
- [ ] **3.1.10 iOS**: Zimny Biały (E6F4FF) - prawidłowy kolor

### 3.2 Kolor niestandardowy (Color Picker)
- [ ] **3.2.1 Android**: Otwiera się kolor picker
- [ ] **3.2.2 iOS**: Otwiera się kolor picker
- [ ] **3.2.3 Android**: Wybrany kolor wysyła komendę [06RRGGBB]
- [ ] **3.2.4 iOS**: Wybrany kolor wysyła komendę [06RRGGBB]
- [ ] **3.2.5 Android**: Zmiana koloru w picker zmienia oświetlenie w czasie rzeczywistym
- [ ] **3.2.6 iOS**: Zmiana koloru w picker zmienia oświetlenie w czasie rzeczywistym

### 3.3 Strefy kolorów ZYCL (Zone 1 i Zone 2 - opcjonalnie)
- [ ] **3.3.1 Android**: Strefa 1 wysyła komendę [10RRGGBB]
- [ ] **3.3.2 iOS**: Strefa 1 wysyła komendę [10RRGGBB]
- [ ] **3.3.3 Android**: Strefa 2 wysyła komendę [09RRGGBB]
- [ ] **3.3.4 iOS**: Strefa 2 wysyła komendę [09RRGGBB]

---

## 4. TESTY JASNOŚCI (Oba systemy)

### 4.1 Kanały jasności
Kanały: Deska rozdzielcza (0101n), Drzwi (0102n), Przestrzeń nóg (0200n)

- [ ] **4.1.1 Android**: Deska rozdzielcza - zmiana poziomów 0-9
- [ ] **4.1.2 iOS**: Deska rozdzielcza - zmiana poziomów 0-9
- [ ] **4.1.3 Android**: Drzwi - zmiana poziomów 0-9
- [ ] **4.1.4 iOS**: Drzwi - zmiana poziomów 0-9
- [ ] **4.1.5 Android**: Przestrzeń nóg - zmiana poziomów 0-9
- [ ] **4.1.6 iOS**: Przestrzeń nóg - zmiana poziomów 0-9
- [ ] **4.1.7 Android**: Zmiana widoczna w rzeczywistości
- [ ] **4.1.8 iOS**: Zmiana widoczna w rzeczywistości

### 4.2 Niezależne kanały
- [ ] **4.2.1 Android**: Wybranie kanału A wpływa tylko na niego
- [ ] **4.2.2 iOS**: Wybranie kanału A wpływa tylko na niego
- [ ] **4.2.3 Android**: Zmiana poziomu jednego kanału nie zmienia innych
- [ ] **4.2.4 iOS**: Zmiana poziomu jednego kanału nie zmienia innych

---

## 5. TESTY EFEKTÓW (Oba systemy)

### 5.1 Pełnokolorowe efekty (Full Color)
Efekty ID 0-20: Stałe kolory, Oddech, Gradienty, Stroboskop, Rytm muzyki, Tryby sportowe

- [ ] **5.1.1 Android**: Efekt 0 (Kolor stały 1) - komenda [0400]
- [ ] **5.1.2 iOS**: Efekt 0 (Kolor stały 1) - komenda [0400]
- [ ] **5.1.3 Android**: Efekt 3 (Oddech 1) - komenda [0403]
- [ ] **5.1.4 iOS**: Efekt 3 (Oddech 1) - komenda [0403]
- [ ] **5.1.5 Android**: Efekt 6 (Gradient 1) - komenda [0406]
- [ ] **5.1.6 iOS**: Efekt 6 (Gradient 1) - komenda [0406]
- [ ] **5.1.7 Android**: Wszystkie efekty 0-14 wysyłają prawidłowe komendy
- [ ] **5.1.8 iOS**: Wszystkie efekty 0-14 wysyłają prawidłowe komendy
- [ ] **5.1.9 Android**: Efekty działają w rzeczywistości
- [ ] **5.1.10 iOS**: Efekty działają w rzeczywistości

### 5.2 Efekty Symfonia (Symphony)
Efekty ID 0-27: Symfonie, Smugi, Ogony, Rytm, Tryby sportowe, Synchronizacja

- [ ] **5.2.1 Android**: Efekt 0 (Symfonia 1) - komenda [1E00]
- [ ] **5.2.2 iOS**: Efekt 0 (Symfonia 1) - komenda [1E00]
- [ ] **5.2.3 Android**: Efekt 5 (Smuga 5) - komenda [1E05]
- [ ] **5.2.4 iOS**: Efekt 5 (Smuga 5) - komenda [1E05]
- [ ] **5.2.5 Android**: Wszystkie efekty 0-27 wysyłają prawidłowe komendy
- [ ] **5.2.6 iOS**: Wszystkie efekty 0-27 wysyłają prawidłowe komendy

### 5.3 Szybkie efekty (Quick Effects)
Efekty: Pulsowanie, Tęcza, Stroboskop, Oddech, Fala, Rytm muzyki - komendy [29xx]

- [ ] **5.3.1 Android**: Pulsowanie - komenda [2901]
- [ ] **5.3.2 iOS**: Pulsowanie - komenda [2901]
- [ ] **5.3.3 Android**: Tęcza - komenda [2902]
- [ ] **5.3.4 iOS**: Tęcza - komenda [2902]
- [ ] **5.3.5 Android**: Wszystkie 6 efektów wysyłają prawidłowe komendy
- [ ] **5.3.6 iOS**: Wszystkie 6 efektów wysyłają prawidłowe komendy

---

## 6. TESTY PRĘDKOŚCI (Oba systemy)

### 6.1 Regulacja prędkości
- [ ] **6.1.1 Android**: Suwak prędkości zmienia wartość 1-100
- [ ] **6.1.2 iOS**: Suwak prędkości zmienia wartość 1-100
- [ ] **6.1.3 Android**: Zmiana prędkości wysyła komendę [3Exx]
- [ ] **6.1.4 iOS**: Zmiana prędkości wysyła komendę [3Exx]
- [ ] **6.1.5 Android**: Efekt przyspieszenia widoczny w rzeczywistości
- [ ] **6.1.6 iOS**: Efekt przyspieszenia widoczny w rzeczywistości

---

## 7. TESTY USTAWIEŃ POJAZDU (Oba systemy)

### 7.1 Funkcje pojazdu ZYCL
Komendy: [30xx], [31xx], [32xx], [33xx], [34xx], [35xx], [38xx], [44xx]

- [ ] **7.1.1 Android**: Opcja 0x30 (komenda [3001] / [3000])
- [ ] **7.1.2 iOS**: Opcja 0x30 (komenda [3001] / [3000])
- [ ] **7.1.3 Android**: Opcja 0x31 (komenda [3101] / [3100])
- [ ] **7.1.4 iOS**: Opcja 0x31 (komenda [3101] / [3100])
- [ ] **7.1.5 Android**: Opcje 0x32-0x35, 0x44 wysyłają prawidłowe komendy
- [ ] **7.1.6 iOS**: Opcje 0x32-0x35, 0x44 wysyłają prawidłowe komendy

### 7.2 Tryb powitania (Welcome Mode)
15 trybów (ID 0-14) z predefiniowanymi kolorami - komenda [38xx]

- [ ] **7.2.1 Android**: Tryb 0 (Czerwono-pomarańczowy 1) - komenda [3800]
- [ ] **7.2.2 iOS**: Tryb 0 (Czerwono-pomarańczowy 1) - komenda [3800]
- [ ] **7.2.3 Android**: Tryb 5 (Niebieski 1) - komenda [3805]
- [ ] **7.2.4 iOS**: Tryb 5 (Niebieski 1) - komenda [3805]
- [ ] **7.2.5 Android**: Wszystkie 15 trybów wysyłają prawidłowe komendy
- [ ] **7.2.6 iOS**: Wszystkie 15 trybów wysyłają prawidłowe komendy

### 7.3 Kontrolki sterowania pojazdem (Legacy FFE0)
- [ ] **7.3.1 Android**: Trigger bit x zmienia flags
- [ ] **7.3.2 iOS**: Trigger bit x zmienia flags
- [ ] **7.3.3 Android**: Zmiana flags wysyła komendę
- [ ] **7.3.4 iOS**: Zmiana flags wysyła komendę

---

## 8. TESTY USTAWIEŃ (Oba systemy)

### 8.1 Panel fabryczny
- [ ] **8.1.1 Android**: Dostęp po wprowadzeniu PIN
- [ ] **8.1.2 iOS**: Dostęp po wprowadzeniu PIN
- [ ] **8.1.3 Android**: Pola widoczne ale nieaktywne
- [ ] **8.1.4 iOS**: Pola widoczne ale nieaktywne
- [ ] **8.1.5 Android**: Brak wysyłania komend bez potwierdzenia
- [ ] **8.1.6 iOS**: Brak wysyłania komend bez potwierdzenia

### 8.2 Ustawienia aplikacji
- [ ] **8.2.1 Android**: Wyświetlenie informacji o wersji
- [ ] **8.2.2 iOS**: Wyświetlenie informacji o wersji
- [ ] **8.2.3 Android**: Opcje debugowania (jeśli dostępne)
- [ ] **8.2.4 iOS**: Opcje debugowania (jeśli dostępne)

---

## 9. TESTY INTERFEJSU I UX (Oba systemy)

### 9.1 Responsywność
- [ ] **9.1.1 Android**: Nie zamraża się przy wysyłaniu komend
- [ ] **9.1.2 iOS**: Nie zamraża się przy wysyłaniu komend
- [ ] **9.1.3 Android**: Szybki czas odzewu (< 500ms)
- [ ] **9.1.4 iOS**: Szybki czas odzewu (< 500ms)

### 9.2 Wizualne
- [ ] **9.2.1 Android**: Pasek postępu podczas skanowania
- [ ] **9.2.2 iOS**: Pasek postępu podczas skanowania
- [ ] **9.2.3 Android**: Ikona Bluetooth zmienia się na "podłączono"
- [ ] **9.2.4 iOS**: Ikona Bluetooth zmienia się na "podłączono"
- [ ] **9.2.5 Android**: Status wyświetla prawidłowe informacje
- [ ] **9.2.6 iOS**: Status wyświetla prawidłowe informacje

### 9.3 Diagram wnętrza
- [ ] **9.3.1 Android**: Wyświetlany prawidłowo z bieżącym kolorem
- [ ] **9.3.2 iOS**: Wyświetlany prawidłowo z bieżącym kolorem
- [ ] **9.3.3 Android**: Dotknięcie obszarów zmienia jasność
- [ ] **9.3.4 iOS**: Dotknięcie obszarów zmienia jasność

---

## 10. TESTY WYDAJNOŚCI I STABILNOŚCI (Oba systemy)

### 10.1 Stress testy
- [ ] **10.1.1 Android**: Szybka zmiana kolorów (10x) nie powoduje błędu
- [ ] **10.1.2 iOS**: Szybka zmiana kolorów (10x) nie powoduje błędu
- [ ] **10.1.3 Android**: Szybka zmiana efektów (10x) nie powoduje błędu
- [ ] **10.1.4 iOS**: Szybka zmiana efektów (10x) nie powoduje błędu
- [ ] **10.1.5 Android**: Zmiana wszystkich parametrów jednocześnie
- [ ] **10.1.6 iOS**: Zmiana wszystkich parametrów jednocześnie

### 10.2 Rozłączenie i ponowne połączenie
- [ ] **10.2.1 Android**: Wyłączenie/włączenie sterownika
- [ ] **10.2.2 iOS**: Wyłączenie/włączenie sterownika
- [ ] **10.2.3 Android**: Ponowne połączenie działa prawidłowo
- [ ] **10.2.4 iOS**: Ponowne połączenie działa prawidłowo
- [ ] **10.2.5 Android**: Brak zawieszenia aplikacji
- [ ] **10.2.6 iOS**: Brak zawieszenia aplikacji

### 10.3 Zużycie baterii
- [ ] **10.3.1 Android**: Monitorowanie zużycia baterii podczas sesji 15 minut
- [ ] **10.3.2 iOS**: Monitorowanie zużycia baterii podczas sesji 15 minut

---

## 11. TESTY KOMPATYBILNOŚCI (Oba systemy)

### 11.1 Wersje systemu operacyjnego
- [ ] **11.1.1 Android**: Sprawdzić wersję (12+)
- [ ] **11.1.2 iOS**: Sprawdzić wersję (15+)
- [ ] **11.1.3 Android**: Aplikacja działa na bieżącej wersji
- [ ] **11.1.4 iOS**: Aplikacja działa na bieżącej wersji

### 11.2 Uprawnienia
- [ ] **11.2.1 Android**: Prośba o uprawnienia Bluetooth/skanowania
- [ ] **11.2.2 iOS**: Prośba o uprawnienia Bluetooth
- [ ] **11.2.3 Android**: Odmowa uprawnień = prawidłowy komunikat błędu
- [ ] **11.2.4 iOS**: Odmowa uprawnień = prawidłowy komunikat błędu

---

## 12. TESTY LOGÓW I DEBUGOWANIA (Oba systemy)

### 12.1 Logowanie komend BLE
- [ ] **12.1.1 Android**: Każda wysłana komenda jest zalogowana
- [ ] **12.1.2 iOS**: Każda wysłana komenda jest zalogowana
- [ ] **12.1.3 Android**: Format loga: [ZYCL_COMMAND] lub [FFE0_COMMAND]
- [ ] **12.1.4 iOS**: Format loga: [ZYCL_COMMAND] lub [FFE0_COMMAND]

### 12.2 Logowanie zdarzeń
- [ ] **12.2.1 Android**: Logowanie skanowania
- [ ] **12.2.2 iOS**: Logowanie skanowania
- [ ] **12.2.3 Android**: Logowanie połączenia/rozłączenia
- [ ] **12.2.4 iOS**: Logowanie połączenia/rozłączenia
- [ ] **12.2.5 Android**: Logowanie błędów
- [ ] **12.2.6 iOS**: Logowanie błędów

---

## NOTATKI Z TESTÓW

### Android:
```
Data testu: ___________
Urządzenie: ___________
Wersja systemu: ___________
Wersja aplikacji (oryg): ___________
Wersja aplikacji (nowa): ___________

Wyniki:
(będą wypełniane podczas testów)
```

### iOS:
```
Data testu: ___________
Urządzenie: ___________
Wersja systemu: ___________
Wersja aplikacji (oryg): ___________
Wersja aplikacji (nowa): ___________

Wyniki:
(będą wypełniane podczas testów)
```

---

## LOGI TESTÓW

Wszystkie logi będą zapisane w: `test_logs/`

Struktura:
```
test_logs/
├── android_session_[timestamp].log
├── ios_session_[timestamp].log
├── ble_commands_[timestamp].log
└── errors_[timestamp].log
```

---

## KRYTERIA AKCEPTACJI

**Test uważa się za zaliczony, gdy:**
1. Obie aplikacje (oryg + nowa) wysyłają identyczne komendy BLE
2. Fizyczne światła reagują identycznie
3. Interfejs aplikacji reaguje prawidłowo
4. Brak błędów w logach
5. Odpowiedni czas odzewu (< 500ms)
6. Brak zawieszenia lub spadku wydajności

**Test uważa się za niezaliczony, gdy:**
1. Aplikacja wysyła nieprawidłową komendę
2. Fizyczne światła nie reagują lub reagują inaczej
3. Interfejs wyświetla błędy
4. Błędy w logach
5. Nieakceptowalny czas odzewu
6. Zawieszenie lub spadek wydajności

