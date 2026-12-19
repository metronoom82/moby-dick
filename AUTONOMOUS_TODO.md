# Zelfstandig uitvoerbare vervolgpunten

Deze lijst bevat werk dat ik op de actieve branch kan voorbereiden en uitvoeren zonder nieuwe inhoudelijke keuzes. Ik commit of push niet. De eerste-ochtend-scène blijft ongekoppeld.

## Al uitgevoerd

- [x] De romanpassages over de Chapel, de preek, de Monday packet en de Pequod geraadpleegd; de route is ontbijt/herberg → regenstraat → Chapel → packet-overtocht → Nantucket → Pequod.
- [x] Mapples preek gekoppeld aan de latere scheepskeuze.
- [x] Adventure-keuze toegevoegd bij de haven: Devil-Dam, Tit-bit of Pequod. De verkeerde keuzes houden Ishmael aan de kade; de Pequod brengt hem aan boord.
- [x] Keuzeknoppen en een geautomatiseerde flow-regressietest toegevoegd.
- [x] Mapples pulpit-masker en de linkerrail-occlusie op het dek gecorrigeerd.
- [x] Twee gedenkplaten geometry-first op de kapelwand aangebracht, plus een optionele inspectiehotspot vanaf het gangpad; de tekst volgt hoofdstuk VI en versterkt de aanwijzing voor een beproefde walvisvaarder.
- [x] Hotspotbereik, loopbaarheid, optioneel karakter van de clue, scènevalidatie en adventure-flowregressie getest.
- [x] Devil-Dam en Tit-bit als aparte transparante scheepsassets in de havencompositie gezet; geometry-first bounds staan in `assets/nantucket-harbor.json`, en de bestaande kadebollard is vóór de eerste boot gehouden.
- [x] Beeldvergelijking bevestigt dat de actieve havenachtergrond alleen binnen het 260×87-pixel scheepsgebied veranderde; walkability, collision, occlusion, hotspots en route bleven gelijk.
- [x] Beide verkeerde scheepskeuzes, de juiste Pequod-route en het bereik van de optionele kapelclue hebben regressiechecks.
- [x] Nieuwe collision-aware grid-reachabilitytest: met de runtime-helpers wordt in alle tien scènes vanaf Ishmaels spawn elke spawn collision-vrij en elk interactieobject bereikbaar én selecteerbaar gecontroleerd.
- [x] De regressietest doorloopt nu ook de volledige herbergprogressie: straat → Peter → Queequeg → ontbijt → regenstraat → kapel → packet-overtocht → Nantucket → Pequod, en bewaakt expliciet dat geen scène naar de eerste-ochtend-draft linkt.
- [x] Twee route-tussenscènes toegevoegd: New Bedford-straat naar de Chapel en de packet-overtocht naar Nantucket; beide overgangen hebben eigen spawn/uitgang, pre-art geometrie en bereikbaarheidstest.

## Nog zelfstandig uit te voeren

1. **Browser-speeltest uitvoeren.** De afbeelding is 1365×768 en asset-/geometrietests slagen, maar daadwerkelijke pointer-/toets-interactie in de browser is nog niet bevestigd. De live preview draait op poort 4173; volledige runtime-QA blijft open.

## Niet zelfstandig wijzigen zonder expliciet akkoord

- De eerste-ochtend-scène koppelen aan het aankomstdek.
- Nieuwe inventory-/logboek-systemen, alternatieve eindes of extra verhaalvertakkingen toevoegen.
- Committen of pushen.
