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
Typ protokołu wynika ze sterownika, nie z marki samochodu. Przy rozpoznanej
nazwie Lenze lub ZYCL aplikacja wybiera odpowiedni protokół. Dla innych nazw
zapyta o wybór; nie wybieraj go, jeśli nie znasz typu sterownika. Jeżeli
sterownik ma inną nazwę, rozwiń listę „Pokaż wszystkie urządzenia BLE”.
Połączenie zostanie utrzymane wyłącznie wtedy, gdy urządzenie udostępnia
wymaganą usługę i charakterystykę.
W przypadku ZYCL testuj pojedynczo kolor, jasność, tryby i przełączniki pojazdu
na zaparkowanym samochodzie. Zatrzymaj się, jeśli reakcja sterownika nie
odpowiada wybranej funkcji. Wybór strefy 1 lub 2 pozostaje eksperymentalny.
Konfiguracje pojazdu, w tym ustawienia DIP, zależą od konkretnego zestawu i
modelu auta. Nie stosuj ustawień z instrukcji dla innej marki.
Nie testuj resetu fabrycznego, jeśli nie chcesz skasować ustawień sterownika.
Panel fabryczny jest dostępny z zakładki „Ustawienia” po kodzie PIN. Do czasu
potwierdzenia ramek w komunikacji BLE jego pola służą wyłącznie do przygotowania
konfiguracji; import, uczenie przycisków i „Start flashing” nie wysyłają komend.

Debug i testowe pakiety można zbudować poleceniami Fluttera powyżej.
Wersja release przed instalacją lub publikacją musi zostać podpisana własnym
kluczem. Nie publikuj APK podpisanego kluczem developerskim.

## Bezpłatny test na fizycznym iPhonie z Windows

Repozytorium zawiera workflow Codemagic `ios_unsigned`. Buduje on aplikację
iOS na chmurowym macOS, uruchamia `flutter analyze` i `flutter test`, a następnie
tworzy niespisany pakiet `AmbientCar-unsigned.ipa`. Niespisany IPA nie uruchomi
się sam na iPhonie — AltStore podpisuje go lokalnie przez darmowe Apple ID.
Nie jest to TestFlight. Apple ogranicza darmowy podpis do 7 dni i maksymalnie
trzech sideloadowanych aplikacji na urządzeniu; przed wygaśnięciem odśwież
aplikacje w AltStore, gdy AltServer działa na tym samym komputerze/sieci.

### Przygotowanie buildu w Codemagic

1. Zapisz i wypchnij zmiany projektu wraz z plikiem `codemagic.yaml` do
   repozytorium GitHub.
2. Utwórz bezpłatne konto w [Codemagic](https://codemagic.io/) i dodaj
   aplikację, łącząc ją z repozytorium GitHub. Źródła projektu będą pobierane
   przez usługę Codemagic na czas buildu; nie dodawaj do repozytorium haseł,
   certyfikatów ani innych sekretów.
3. W Codemagic wybierz gałąź zawierającą `codemagic.yaml`, wykryj konfigurację
   i uruchom workflow **AmbientCar iOS (unsigned IPA for AltStore)**.
4. Po udanym buildzie pobierz artefakt `AmbientCar-unsigned.ipa`.

Plan indywidualny Codemagic ma bezpłatny limit minut macOS, który może się
zmienić; sprawdź bieżący [cennik](https://codemagic.io/pricing/). Ten workflow
nie używa certyfikatów Apple ani TestFlight.

### Instalacja i test BLE przez AltStore

1. Na Windowsie zainstaluj iTunes oraz iCloud bezpośrednio ze strony Apple
   (nie wersje Microsoft Store), a następnie [AltServer dla Windows](https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows).
   Postępuj według aktualnej instrukcji AltStore.
2. Podłącz iPhone'a do komputera, odblokuj go i zaakceptuj pytanie o zaufanie.
   W AltServer wybierz **Install AltStore** i swój telefon. Dane Apple ID
   wpisuj wyłącznie w AltServer; nie wysyłaj ich w wiadomości ani do Codemagic.
3. Na iPhonie zaufaj profilowi deweloperskiemu dla swojego Apple ID. Włącz
   **Tryb deweloperski** w Ustawieniach → Prywatność i ochrona, jeśli iOS o to
   poprosi, i uruchom ponownie telefon.
4. Przenieś `AmbientCar-unsigned.ipa` na iPhone'a — pobierz go bezpośrednio
   przez Safari do aplikacji Pliki albo użyj iCloud Drive. Otwórz AltStore,
   przejdź do **My Apps**, wybierz `+` i wskaż plik IPA. Po zakończeniu
   instalacji otwórz AmbientCar i zezwól na Bluetooth.
5. Na postoju połącz się ze sterownikiem, sprawdź skanowanie, połączenie oraz
   zmianę koloru (np. czerwony, potem niebieski). Zapisz, czy aplikacja łączy
   się ponownie po rozłączeniu. Nie testuj ustawień fabrycznych podczas jazdy.
6. Co najmniej raz na 7 dni otwórz AltStore i wybierz **Refresh All**, gdy
   AltServer działa na komputerze. AltStore opisuje limity i odświeżanie w
   [swoim FAQ](https://faq.altstore.io/altstore-classic/your-altstore).

Budowanie iOS lokalnie w tym projekcie nie było możliwe w Windows. Pierwszy
build Codemagic potwierdzi, że workflow i natywne zależności iOS kompilują się
poprawnie; do momentu instalacji i testu na Twoim iPhonie działanie BLE na iOS
pozostaje niezweryfikowane.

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
- Komendy panelu fabrycznego (diale, parametry pasków, import kodu klienta,
  flashowanie i uczenie przycisków) nie zostały potwierdzone. Aplikacja nie
  wysyła ich, dopóki nie zostaną zmapowane na podstawie przechwyconej
  komunikacji oryginalnej aplikacji.
- Zgodność z konkretnym modułem, reakcje na rozłączenie i wszystkie komendy
  wymagają testów na fizycznym urządzeniu; różne wersje firmware mogą używać
  innych ramek.
