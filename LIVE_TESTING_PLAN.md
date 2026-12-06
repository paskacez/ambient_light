# 🚗 LIVE TESTING PLAN - Android w Samochodzie

## ✅ Status
- **Telefon**: SM G975F (Samsung Galaxy S10) - Android 12
- **Połączenie**: USB + Bluetooth do ZYCL sterownika
- **Aplikacje**: Oryginalna + Nowa zainstalowane
- **Lokacja**: Samochód - real-time testowanie

---

## 📋 FAZA 1: APLIKACJA ORYGINALNA

### Krok 1: Uruchomić aplikację oryginalną
```bash
# Z laptopa - uruchamiamy aplikację
adb shell am start -n "com.example.ambient_original/.MainActivity"
```

### Krok 2: TESTY FUNKCJONALNOŚCI

#### ✅ Test 1: POWER (Włącz/Wyłącz)
1. Otwórz aplikację oryginalną
2. Poszukaj przycisku **Power** / **On/Off**
3. **Kliknij ON** - powinien się zaświecić sterownik w samochodzie
   - Zanotuj: Jaką komendę wysłała? (będzie formatu [XXXX])
   - Zanotuj: Efekt na samochodzie (światło)
4. **Kliknij OFF** - powinno wyłączyć
   - Zanotuj: Komenda
   - Zanotuj: Efekt

#### ✅ Test 2: COLOR (Kolory)
1. Poszukaj ustawień kolorów (RGB, HSV, presets)
2. Testuj każdy kolor:
   - Red
   - Green
   - Blue
   - White
   - Custom (jeśli dostępny)
3. Dla każdego zanotuj:
   - Komenda wysłana
   - Zmiana koloru w samochodzie

#### ✅ Test 3: BRIGHTNESS (Jasność)
1. Testuj suwak/przyciski jasności
2. Ustaw: Min → 25% → 50% → 75% → Max
3. Zanotuj każdą komendę i efekt

#### ✅ Test 4: EFFECTS (Efekty)
1. Testuj każdy efekt w aplikacji:
   - Pulse/Breathing
   - Strobe/Flash
   - Rainbow
   - Fade
   - Chase
   - Custom animations
2. Dla każdego zanotuj komendę i wizualny efekt

#### ✅ Test 5: SPEED (Prędkość efektów)
1. Testuj suwak prędkości (Min → Max)
2. Obserwuj zmianę szybkości animacji
3. Zanotuj komendy

#### ✅ Test 6: VEHICLE OPTIONS
1. Testuj opcje pojazdu (jeśli dostępne):
   - Door open/close sensors
   - Garage mode
   - Custom presets
2. Zanotuj komendę i efekt

---

## 📋 FAZA 2: APLIKACJA NOWA

Powtórz wszystkie testy z FAZY 1 dla aplikacji nowej:
```bash
adb shell am start -n "com.example.ambient_new/.MainActivity"
```

**WAŻNE**: Testuj dokładnie te same sekwencje co w aplikacji oryginalnej!

---

## 📊 Schemat zbierania danych

### Format logowania (do CSV lub notatnika)

```
Test_Nr | Aplikacja | Funkcja | Operacja | Komenda_BLE | Efekt_Wizualny | Status
--------|-----------|---------|----------|-------------|-----------------|--------
1       | Original  | Power   | ON       | [07FF]      | Light ON        | ✅ PASS
2       | Original  | Power   | OFF      | [07FE]      | Light OFF       | ✅ PASS
3       | Original  | Color   | Red      | [06FF0000]  | Red light       | ✅ PASS
...
50      | New       | Power   | ON       | [07FF]      | Light ON        | ✅ PASS
...
```

---

## 🔧 Narzędzia pomocnicze

### 1. Zbieranie logów z logcat (w terminal):
```bash
adb logcat | grep -E "BLE|ZYCL|color|brightness|effect" > ble_logs_live.txt
```

### 2. Zrzucenie logów z telefonu:
```bash
adb shell cat /sdcard/Documents/ble_log_original_android_*.jsonl > original_logs.jsonl
adb shell cat /sdcard/Documents/ble_log_new_android_*.jsonl > new_logs.jsonl
```

### 3. Porównanie wyników (kiedy skończysz):
```bash
dart run compare_ble_logs.dart original_logs.jsonl new_logs.jsonl
```

---

## ⏱️ Szacunkowy czas

- **Test pojedynczej funkcji**: 30-60 sekund
- **FAZA 1 (Original)**: ~30-45 minut (56 testów)
- **FAZA 2 (New)**: ~30-45 minut (56 testów)
- **RAZEM**: ~1.5-2 godziny

---

## 📝 Instrukcje dla Ciebie w samochodzie

### Zanim zabydzę testować:

1. ✅ Sprawdź czy telefon jest w odpowiedniej pozycji (dobrze widoczny)
2. ✅ Sprawdź czy Bluetooth sterownika ZYCL jest włączony
3. ✅ Sprawdź czy aplikacja oryginalna się uruchomi
4. ✅ Sprawdź czy aplikacja nowa się uruchomi
5. ✅ Przygotuj notatnik do ręcznego logowania (lub będę logował z laptopa)

### Podczas testów:

1. 📱 Ja: Uruchamiam aplikację z laptopa
2. 🚗 Ty: Obserwujesz sterownik ZYCL w samochodzie
3. 📋 Ja/Ty: Notujesz efekty (zmiana koloru, włączenie/wyłączenie, etc.)
4. ✅ Powtarzamy dla każdej funkcji

---

## 🎯 Koniec testów

Po ukończeniu:
1. Zbierz logi z telefonu (flutter_logger zapisał JSON)
2. Wyślij logi do laptopa
3. Zabydzę porównać Original vs New
4. Zabydzę wygenerować raport HTML

---

## 🆘 Problemy?

- **Aplikacja nie chce się uruchomić**: Sprawdź pakiet w ustawieniach
- **Bluetooth nie łączy**: Wyłącz/włącz Bluetooth na telefonie
- **Sterownik nie reaguje**: Sprawdź baterie, połączenie
- **Logi nie są zbierane**: Sprawdź uprawnienia na telefonie (Docs folder)

---

## ✨ Zaczynamy!

Czekam na Twoje potwierdzenie i gotowość do testów!

