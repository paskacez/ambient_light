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
W przypadku ZYCL sprawdź zmianę koloru przyciskami szybkich kolorów. Pozostałe
funkcje są wyłączone, ponieważ ich komendy nie zostały potwierdzone. Wybór
strefy 1 lub 2 jest eksperymentalny i wymaga sprawdzenia na urządzeniu; wybór
„Wszystkie” używa sprawdzonej komendy. Nie testuj resetu fabrycznego, jeśli nie
chcesz skasować ustawień sterownika.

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

- Dla urządzeń rozpoznanych po nazwie `ZYCL` komenda koloru jest tekstem ASCII
  `[06rrggbb]` zapisywanym do `FFE2`. Format wynika z lokalnego przechwycenia
  czerwonego i niebieskiego w oryginalnej aplikacji; działanie tej implementacji
  nadal wymaga testu w samochodzie. Powiadomienia `FFE1` są włączane, ale nie są
  interpretowane. Zasilanie, jasność, funkcje pojazdu i ustawienia techniczne
  są dla ZYCL wyłączone, aby nie wysyłać niepotwierdzonych komend.
- Eksperymentalne komendy `[10rrggbb]` (strefa 1) i `[09rrggbb]` (strefa 2)
  ustalono na podstawie lokalnej analizy aplikacji producenta. Nie potwierdzono
  jeszcze reakcji fizycznego sterownika ani rozmieszczenia stref w samochodzie.
- Suma kontrolna to suma **wszystkich** bajtów payload modulo 256. Dlatego
  komendy zasilania mają sumy `0C` (ON) i `0B` (OFF), w przeciwieństwie do
  przykładowych wartości `08`/`07` z pierwotnej specyfikacji. Należy sprawdzić
  tę interpretację na innych sterownikach; nie dotyczy to komend ZYCL.
- Sterowanie strefami, przełącznik „Aktywne Oświetlenie Ambientowe” oraz efekty
  pozostają wyłączone: nie przekazano formatu ich komend lub identyfikatorów
  trybów. Nie są wysyłane domyślne ani zgadywane wartości.
- Protokół nie określa odczytu stanu ani potwierdzeń. Przełączniki pokazują
  lokalne wartości, a nie odczyt ze sterownika; po połączeniu przyjmowane są
  wartości początkowe interfejsu. Zmiana funkcji pojazdu wysyła oba bajty
  flag i może zastąpić wcześniejsze ustawienia urządzenia. Komunikat o wysłaniu
  nie potwierdza wykonania polecenia przez sterownik.
- Zgodność z konkretnym modułem, reakcje na rozłączenie i wszystkie komendy
  wymagają testów na fizycznym urządzeniu; różne wersje firmware mogą używać
  innych ramek.
