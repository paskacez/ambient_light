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

## Agenci i skille Copilota

Projekt zawiera agentów [Flutter Developer](.github/agents/flutter-developer.agent.md)
i [BLE Reviewer](.github/agents/ble-reviewer.agent.md) oraz skille
[flutter-workflow](.github/skills/flutter-workflow/SKILL.md),
[ble-protocol](.github/skills/ble-protocol/SKILL.md),
[ui-ux-design](.github/skills/ui-ux-design/SKILL.md) i
[testing-diagnostics](.github/skills/testing-diagnostics/SKILL.md). W VS Code otwórz projekt
i wybierz agenta w czacie Copilota; skille mogą zostać załadowane automatycznie
lub wybrane przez `/`. Konfigurację można sprawdzić w **Chat: Open
Customizations**. Po dodaniu plików rozpocznij nową sesję, jeśli nie są widoczne.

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

Po udanym połączeniu aplikacja zapisuje lokalnie identyfikator i typ sterownika.
Przy następnym uruchomieniu próbuje połączyć się z nim automatycznie, bez
wysyłania ustawień oświetlenia. Identyfikatory Androida i iOS są niezależne;
na każdym telefonie pierwszy wybór wykonuje się ręcznie. Gdy połączenie się
nie powiedzie, wyszukaj sterownik ponownie. Automatyczne ponowne połączenie
wymaga jeszcze sprawdzenia na obu urządzeniach.

## Protokół i ograniczenia

- Dla urządzeń rozpoznanych po nazwie `ZYCL` komendy są tekstem ASCII
  zapisywanym do `FFE2`; `FFE1` jest włączane jako powiadomienia, ale ich treść
  nie jest interpretowana. Zasilanie (`[0701]`/`[0700]`), jasność
  deski (`[0200nn]`), drzwi (`[0101nn]`) i nóg (`[0102nn]`) oraz rodziny
  trybów (`[04nn]`, `[1Enn]`, `[29nn]`) zaobserwowano w oryginalnej aplikacji.
  W testowanym sterowniku jasność i strefy reagowały na te polecenia z oryginału.
  Oryginał wybiera podział jasności „Upper and lower” komendą `[1400]`,
  a „Front and rear” komendą `[1401]`. Przy `[020005]` użytkownik zaobserwował
  przyciemnienie wszystkich stref w pierwszym podziale, a samej deski w drugim;
  w drugim przypadku suwak przeszedł wcześniej przez poziom 4.
  W dalszej próbie „Upper and lower” użytkownik zaobserwował zmianę jasności
  deski i drzwi przy suwaku drzwi oraz samych nóg przy suwaku nóg. Użytkownik
  zmieniał też suwaki podczas obserwacji, więc nie da się przypisać tych reakcji
  wyłącznie do jednego poziomu.
  Opcja zmniejszenia jasności nocą wysyła `[1A00]` po wyłączeniu i `[1A01]`
  po włączeniu. W jednej próbie wyłączenie rozjaśniło wszystkie strefy,
  a ponowne włączenie nie spowodowało widocznej zmiany. W kolejnej próbie,
  przy świecących reflektorach, wyłączenie rozjaśniło ambient, a włączenie
  nieco go przyciemniło; zakres zmiany dla poszczególnych stref nie jest ustalony.
  W testowej wersji AmbientCar przy świecących reflektorach użytkownik również
  zgłosił maksymalną jasność po wyłączeniu opcji i przyciemnienie po jej
  włączeniu; log BLE zawierał kolejno `[1A00]` i `[1A01]`.
  Przy wybranym „Turn on” użytkownik zaobserwował, że przy włączonej opcji
  wyłączenie reflektorów rozjaśniło ambient, a ich włączenie w AUTO go
  przyciemniło. Przy wyłączonej opcji zgłosił maksymalną jasność w obu
  ustawieniach świateł; poziomy nie były mierzone.
  „Force Phone” wysyła `[5101]`, a „Original Car + Phone” `[5100]`:
  w jednej próbie zmiana koloru panelem auta działała tylko w drugim trybie.
  Taką samą reakcję użytkownik zgłosił w testowej wersji AmbientCar; log BLE
  zawierał kolejno `[5101]` i `[5100]`.
  „Follow the headlights” wysyła `[0702]`. W późniejszej próbie na postoju
  użytkownik zaobserwował zgaśnięcie ambientu po ręcznym wyłączeniu reflektorów
  i ponowne jego włączenie po przywróceniu świecących reflektorów w trybie AUTO.
  W testowej wersji AmbientCar użytkownik zgłosił taką samą reakcję; log BLE
  zawierał `[0702]` i późniejsze przywrócenie ręcznego włączenia `[0701]`.
  Przy wybranym „Turn on” ambient pozostał włączony po wyłączeniu reflektorów.
  Są to obserwacje na pojedynczym zestawie, nie odczyt ustawień sterownika.
  W AmbientCar te cztery ustawienia są dostępne po połączeniu ZYCL
  w zakładce „Ustawienia”;
  początkowo żaden wariant nie jest zaznaczony. Wybór oznacza ostatnią wysłaną
  komendę, a nie odczyt stanu. Po wyborze trybu reflektorów zwykłe przełączniki
  zasilania są nieaktywne, ponieważ nie pokazują rzeczywistego stanu światła;
  ręczne włączenie lub wyłączenie wybiera się w ustawieniach. W jednej próbie
  AmbientCar przy podziale góra/dół obniżenie suwaka deski z 9 na 0 zgasiło
  wszystkie strefy, a przy podziale przód/tył zgasiło samą deskę; podniesienie
  do 9 przywracało światło. Wszystkie cztery kontrolki porównano fizycznie
  z oryginalną aplikacją na tym zestawie, w opisanych wyżej warunkach.
  Wejście do panelu fabrycznego oryginału wysłało `[2101]` i otrzymało m.in.
  powiadomienie `[2311011000000000]`. Układ bitów odpowiadał widocznym polom
  diali w tej jednej próbie, ale znaczenie powiadomienia i stan sterownika
  pozostają niepotwierdzone. Zaznaczenie i odznaczenie dialu funkcyjnego 8 bez
  przycisku „Confirm” nie wywołało w obserwowanym przedziale pakietów ATT;
  po ponownym wejściu wszystkie 34 sprawdzone pola odpowiadały zapisowi sprzed
  testu, a powiadomienie diali było takie samo. W tej próbie nie zapisywano
  diali ani nie potwierdzono rzeczywistego stanu sterownika.
  Przy kolejnym wejściu widoczne wartości diali i parametrów pasków nadal
  odpowiadały wcześniejszemu zapisowi UI. Odebrane `[231101100000000000]`
  różniło się długością od wcześniej zapisanego powiadomienia; jego znaczenie
  oraz zgodność wartości UI ze stanem sterownika nadal nie są potwierdzone.
  Za osobną świadomą zgodą jednokrotnie zatwierdzono niezmienione widoczne
  diale: oryginał wysłał `[201101100000000000]`, po czym odebrał `[2E01]`
  i wyświetlił „Success”. Użytkownik zgłosił normalne działanie oświetlenia
  i panelu auta. Po ponownym wejściu do panelu 16 widocznych przełączników
  oraz powiadomienie `[231101100000000000]` odpowiadały wartościom sprzed zapisu.
  Znaczenie poszczególnych pól ramki i pełna konfiguracja sterownika nie są
  zweryfikowane.
  Oryginalna aplikacja użyła `[0Bnn]` dla prędkości (poziomy 1–5) oraz
  `[0C00]` i `[0C01]` dla kierunku animacji; te same ramki wysyła nasza aplikacja.
  W próbie trybu Streamer ustawienia „Effect switching” 1–6 (`[2901]`–`[2906]`)
  zmieniały kolory, zachowując styl animacji; te same ramki i porównywalne
  reakcje zaobserwowano w wersji testowej AmbientCar. W drugiej animacji
  ustawienia 1 i 2 również zmieniały kolory, lecz nie na te same kombinacje co
  w Streamerze. W interfejsie użyto więc neutralnych nazw „Wariant 1–6”.
  W testowanym zestawie potwierdzono działanie powitania (`[30nn]`) i
  ostrzeżenia drzwi (`[31nn]`) w obu aplikacjach. Oryginał wysyła `[38nn]`
  dla koloru powitania i `[3900]`–`[3905]` dla jego sześciu trybów;
  działanie poszczególnych trybów nie zostało jeszcze sprawdzone fizycznie.
  W późniejszej próbie żółta fala nie zatrzymała się mimo wysłania `[3000]`
  z obu aplikacji; przyczyna i stan sterownika pozostają nieznane, a porównanie
  schematów w tej próbie jest nierozstrzygnięte.
  W kolejnej próbie w oryginale niebieska fala również nadal się powtarzała
  mimo przechwyconego `[3000]`, ale później użytkownik zaobserwował jej
  ustanie i powrót wcześniejszej animacji bez kolejnego celowego polecenia;
  dokładny moment i przyczyna nie są znane. W kolejnym powtórzeniu fala nadal
  trwała po około trzech minutach od wyłączenia; przyczyna pozostaje nieznana.
  Po ręcznym resecie wybór czerwieni w oryginale zmienił kolor nóg i klamek,
  ale deska nadal wyświetlała gradient. Końcowe zapisy HCI są zgodne z wysłaniem
  `[06ff0000]`, a następnie `[0400]` przy ponownym wyborze „Monochrome”;
  gradient pozostał. Ponowny wybór „Kolor stały” w naszej aplikacji również
  wysyła `[0400]`. W kolejnej próbie wszystkie strefy świeciły stale na czerwono
  po ponownym wyborze tego trybu w obu aplikacjach; wcześniejszy gradient nie
  wystąpił, więc jego przyczyna pozostaje nieznana.
  W dwóch próbach wymuszonego zamknięcia i ponownego otwarcia aplikacji światło
  pozostało stałe w obu aplikacjach. Oryginał po otwarciu połączył się sam;
  wersja testowa AmbientCar wymagała wybrania wyszukiwania. Dodano ponowną
  próbę połączenia przy starcie, lecz nie została jeszcze sprawdzona sprzętowo.
  Obserwacja nie przesądza zachowania przy innych rodzajach rozłączeń.
  W oryginale `[32nn]` dotyczy radaru, `[33nn]` prędkości, `[34nn]` skrętu,
  `[35nn]` klimatyzacji, a `[44nn]` martwego pola. Na testowanym zestawie
  oryginalna aplikacja zgłaszała brak obsługi tych funkcji; ich działania
  nie potwierdzono.
  Suwak czułości dźwięku oryginału wysyła `[030000]`–`[030009]`. W jednej
  próbie na testowanym zestawie reakcja na głos przy poziomie 9 była wyraźniejsza
  niż przy poziomie 0. W późniejszej próbie Spectrum, przy początkowej wartości
  0 widocznej w interfejsie, efekt tęczy wymagał według użytkownika głośnego
  głosu; po ustawieniu 4 pojawiał się łatwiej, a po ustawieniu 9 także przy
  cichszym głosie. Nie był to pomiar kontrolowany. Po przywróceniu widocznego
  poziomu 0 komendy `[0400]` i `[06a100fc]` nie zatrzymały efektu na desce i
  drzwiach; po wyborze Sync RGB (`[1E18]`) i ponownym wysłaniu fioletu użytkownik
  zgłosił stały fiolet we wszystkich strefach. W porównaniu z AmbientCar użytkownik
  opisał reakcje na głos przy widocznym poziomie początkowym 0 i ustawionych
  poziomach 4 oraz 9 jako takie same. AmbientCar wysłał te same komendy efektu
  i czułości. Po wybraniu Synchronizacji RGB w AmbientCar oraz ponownym otwarciu
  oryginału i wyborze fioletu światło ponownie było stałe we wszystkich strefach;
  oryginał wysłał też przy otwarciu `[0A01]`, którego znaczenie nie jest ustalone.
  Stan sterownika nie jest odczytywany.
  W testowanym zestawie oryginał wybierał kolory ostrzeżenia drzwi komendami
  `[4600]`–`[4603]` (czerwony, żółty, różowy, niebieski). Te same komendy i
  miganie drzwi potwierdzono także w testowej wersji naszej aplikacji.
  Żółty kolor skrętu wysłał `[4501]`, a żółty kolor martwego pola `[4701]`;
  w obu próbach oryginał zgłosił brak obsługi. Nie potwierdzono zapisania tych
  ustawień ani reakcji na skręt lub czujnik, a pozostałych kolorów nie sprawdzono.
  Pozostałe ustawienia pojazdu i identyfikatory funkcji wymagają sprawdzenia.
- Komendy `[10rrggbb]` (strefa 1) i `[09rrggbb]` (strefa 2) potwierdzono w
  testowanym zestawie z oryginalną aplikacją. Po ustawieniu czerwieni wszędzie
  niebieska strefa 1 objęła według użytkownika deskę, drzwi i klamki, a nogi
  pozostały czerwone. Następnie zielona strefa 2 objęła nogi z przodu i z tyłu
  oraz dolne schowki tylnych drzwi; deska i przednie drzwi pozostały niebieskie.
  W testowej wersji AmbientCar użytkownik zaobserwował taki sam zakres dla obu
  stref. Po próbie strefy 1 interfejs pokazał później wybór „Wszystkie” mimo
  że użytkownik nie zmieniał wyboru; przyczyna nie została ustalona. W krótkiej
  próbie samego wyboru strefy oraz w kolejnej próbie wysłania koloru nie udało
  się tego odtworzyć; wybór obserwowano przez około 20 sekund w każdej próbie.
  Fizyczny zakres stref może zależeć od sterownika i instalacji.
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
- Komendy panelu fabrycznego nie zostały w pełni zmapowane: zaobserwowano tylko
  jeden zapis niezmienionego układu diali. Parametry pasków, import kodu klienta,
  flashowanie i uczenie przycisków nie zostały zweryfikowane. Aplikacja nie
  wysyła tych komend do czasu ich wystarczającego potwierdzenia.
- Zgodność z konkretnym modułem, reakcje na rozłączenie i wszystkie komendy
  wymagają testów na fizycznym urządzeniu; różne wersje firmware mogą używać
  innych ramek.
