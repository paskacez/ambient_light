# Oświetlenie Ambient

Mobilna aplikacja Flutter do sterowników BLE z usługą `FFE0`. Interfejs jest
dostępny w języku polskim.

## Uruchomienie

Zainstaluj Flutter 3.50 lub nowszy, Android SDK lub Xcode i CocoaPods, a następnie uruchom:

```shell
flutter pub get
flutter test
flutter run
```

## Test w samochodzie

Zatrzymaj i zaparkuj samochód przed obsługą aplikacji; nie zmieniaj ustawień
podczas jazdy. Włącz sterownik i Bluetooth w telefonie. W aplikacji wybierz
ikonę Bluetooth, wyszukaj urządzenie o nazwie zawierającej `LED`, `Lenze`,
`Ambient`, `BJ_LED` lub `ZYCL`, a następnie połącz się z nim. Nazwa jest odczytywana
zarówno z reklamy BLE, jak i z nazwy systemowej telefonu. Sterownik ZYCL musi
udostępniać usługę `FFE0`, powiadomienia `FFE1` i zapis bez odpowiedzi `FFE2`.
Pozostałe sterowniki są obsługiwane według pierwotnej specyfikacji `FFE0`/`FFE1`.
Jeżeli sterownik ma inną nazwę, rozwiń listę „Pokaż wszystkie urządzenia BLE”;
połączenie zostanie utrzymane wyłącznie wtedy, gdy urządzenie udostępnia
wymaganą usługę i charakterystykę.
W przypadku ZYCL testuj pojedynczo kolor, jasność, tryby i przełączniki pojazdu
na zaparkowanym samochodzie. Zatrzymaj się, jeśli reakcja sterownika nie
odpowiada wybranej funkcji. Wybór strefy 1 lub 2 pozostaje eksperymentalny.
Nie testuj resetu fabrycznego, jeśli nie chcesz skasować ustawień sterownika.

Debug i testowe pakiety można zbudować poleceniami Fluttera powyżej.
Wersja release przed instalacją lub publikacją musi zostać podpisana własnym
kluczem. Nie publikuj APK podpisanego kluczem developerskim.

Wymagany jest telefon z Bluetooth LE. W Androidzie 12 i nowszych aplikacja
prosi o uprawnienia skanowania i połączenia; w starszych wersjach Androida
wymagana jest lokalizacja i włączone usługi lokalizacji. Na iOS wymagany jest
Bluetooth. W przypadku odmowy nadaj uprawnienia w ustawieniach telefonu.
Wersja iOS wymaga iOS 15 lub nowszego. Przed wydaniem skonfiguruj własne
identyfikatory aplikacji, podpisy Android/iOS oraz dane wydawcy; projekt nie
zawiera kluczy podpisu.

## Protokół i ograniczenia

- Dla urządzeń rozpoznanych po nazwie `ZYCL` komendy są tekstem ASCII
  zapisywanym do `FFE2`; `FFE1` jest włączane jako powiadomienia, ale ich treść
  nie jest interpretowana. Zasilanie (`[0701]`/`[0700]`), jasność
  (`[0101n]`, `[0102n]`, `[0200n]`), rodziny trybów (`[04nn]`, `[1Enn]`,
  `[29nn]`, `[3Enn]`) oraz ustawień pojazdu (`[30nn]`–`[35nn]`, `[38nn]`,
  `[44nn]`) zostały zaobserwowane w dzienniku oryginalnej aplikacji.
  Implementacja umożliwia ich testowanie, ale identyfikatory części funkcji
  nadal trzeba sprawdzić w samochodzie.
- Eksperymentalne komendy `[10rrggbb]` (strefa 1) i `[09rrggbb]` (strefa 2)
  ustalono na podstawie lokalnej analizy aplikacji producenta. Nie potwierdzono
  jeszcze reakcji fizycznego sterownika ani rozmieszczenia stref w samochodzie.
- Suma kontrolna to suma **wszystkich** bajtów payload modulo 256. Dlatego
  komendy zasilania mają sumy `0C` (ON) i `0B` (OFF), w przeciwieństwie do
  przykładowych wartości `08`/`07` z pierwotnej specyfikacji. Należy sprawdzić
  tę interpretację na innych sterownikach; nie dotyczy to komend ZYCL.
- Interfejs nie pokazuje odczytu ustawień ze sterownika. Przełączniki pojazdu
  pokazują wartości zmienione w bieżącej sesji, a poziomy początkowe są tylko
  lokalnymi wartościami domyślnymi.
- Protokół nie określa odczytu stanu ani potwierdzeń. Przełączniki pokazują
  lokalne wartości, a nie odczyt ze sterownika; po połączeniu przyjmowane są
  wartości początkowe interfejsu. Zmiana funkcji pojazdu wysyła oba bajty
  flag i może zastąpić wcześniejsze ustawienia urządzenia. Komunikat o wysłaniu
  nie potwierdza wykonania polecenia przez sterownik.
- Zgodność z konkretnym modułem, reakcje na rozłączenie i wszystkie komendy
  wymagają testów na fizycznym urządzeniu; różne wersje firmware mogą używać
  innych ramek.
