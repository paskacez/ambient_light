# System Automatyzacji Testów AmbientCar

## Architektura

```
Laptop (Host)
├── Automation Engine (Python/Dart)
│   ├── Android Controller (adb)
│   ├── iOS Controller (xcodebuild)
│   ├── BLE Log Collector
│   └── Test Runner
├── USB Connection
│   ├── Android Phone → ADB
│   └── iOS Phone → Xcode
└── Bluetooth (BLE)
    ├── Android Phone ↔ ZYCL Controller
    └── iOS Phone ↔ ZYCL Controller
```

## Komponenty do stworzenia

### 1. **BLE Logger Service** (Dart/Flutter)
   - Interceptuje wszystkie komendy BLE wysyłane do ZYCL
   - Zapisuje do pliku/stdout timestamp i komendę
   - Jedyna modyfikacja w aplikacji (non-breaking)

### 2. **UI Automation** (Python + adb/xcrun)
   - Klika elementy UI
   - Czeka na rezultaty
   - Zbiera logi z aplikacji

### 3. **Test Orchestrator** (Python)
   - Uruchamia sekwencyjnie: oryginalna → nowa
   - Synchronizuje testy na obu platformach
   - Zbiera logi
   - Porównuje komendy BLE

### 4. **Result Comparator** (Python)
   - Porównuje logi BLE z obu aplikacji
   - Generuje raport: PASS/FAIL
   - Identyfikuje różnice

### 5. **Report Generator** (Python)
   - Tworzy raport HTML
   - Wykresy porównawcze
   - Export CSV

## Fazy testowania

### Faza 1: Przygotowanie (30 min)
- [ ] Instalacja adb, xcode tools
- [ ] Konfiguracja BLE loggera w aplikacjach
- [ ] Test komunikacji z telefonami
- [ ] Weryfikacja sterownika ZYCL

### Faza 2: Testy Android (2.5 h)
- [ ] Wszystkie 56 scenariuszy × 2 aplikacje
- [ ] Automatyczne zbieranie logów
- [ ] Raport pośredni

### Faza 3: Testy iOS (2.5 h)
- [ ] Wszystkie 56 scenariuszy × 2 aplikacje
- [ ] Automatyczne zbieranie logów
- [ ] Raport pośredni

### Faza 4: Analiza (1 h)
- [ ] Porównanie wyników
- [ ] Identyfikacja różnic
- [ ] Raport finalny

## Status wdrożenia

- [ ] BLE Logger (w aplikacji)
- [ ] ADB/xcrun wrapper
- [ ] Test Runner
- [ ] Comparator
- [ ] Report Generator

## Wymagania

### Sprzęt
- [x] Laptop z Windows 10+
- [x] 2 telefony (Android + iOS) z USB
- [x] Sterownik ZYCL podłączony BLE
- [x] Obie aplikacje zainstalowane

### Software
- [x] Flutter 3.50+
- [ ] Python 3.8+
- [ ] adb (Android SDK)
- [ ] xcode tools (iOS)

## Następne kroki

1. Potwierdzić dostępność Python + adb + xcode
2. Stworzyć BLE Logger (modyfikacja minimal)
3. Stworzyć Test Automation Framework
4. Zsynchronizować uruchamianie testów
5. Wdrożyć Result Comparison
