# Verhaalvertakkingen en Ishmaels logboek

**Status:** het logboek v1 is geïmplementeerd voor de speelbare route tot en met het Pequod-dek; vertakkingen/eindes blijven ontwerpvoorstellen.

## Vastgelegde richting

- De roman blijft herkenbare **hoofdlijn**.
- Goed zoeken en oplettend spelen kan **optionele vertakkingen** en extra scènes onthullen.
- Er mogen eventueel **alternatieve eindes** zijn; aantal en voorwaarden zijn nog niet bepaald.
- Ishmael is voorlopig het enige bestuurbare personage.
- Queequeg is een belangrijke canonieke NPC die voor Act I ontwikkeld moet worden.
- Andere personages mogen eigen verhaal- of dialoogscènes krijgen; dat betekent niet automatisch dat ze bestuurbaar zijn.
- Het eerste logboekontwerp bevat entries, nog geen hintsysteem.

## 1. Vertakkingsmodel

### Ontwerpdoel

Laat oplettend onderzoeken ertoe doen zonder de hoofdroute onduidelijk of onvolledig te maken. Verhalen en keuzes mogen veranderen wat Ishmael ontdekt, wie hem vertrouwt, welke optionele scènes openen en — als we later besluiten hoe — welk einde hij bereikt.

### Voorstel: hoofdroute plus ontdekkingen

1. **Hoofdroute:** altijd duidelijk en speelbaar; volgt de grote gebeurtenissen van de roman.
2. **Kleine vertakkingen:** gesprekken en relaties krijgen andere reacties.
3. **Ontdekkingsvertakkingen:** goed onderzoeken kan extra aanwijzingen, scènes of latere opties openen.
4. **Alternatieve eindes:** mogelijk, maar pas ontwerpen nadat de ontdekking- en keuzevlaggen getest zijn. De precieze eindes zijn nog open.

De speler mag de hoofdroute niet onbedoeld blokkeren door een optioneel detail te missen. Een verborgen ontdekking mag wel een bijzondere scène of eindoptie openen.

### Voorlopig vertakkingsschema voor Act I

```text
New Bedford-straat
  └─ onderzoek de straat → optionele observatie kan in het logboek komen
  └─ herbergdeur → Spouter Inn
       ├─ voorzichtig tegenover Queequeg → terughoudender gesprek
       ├─ open tegenover Queequeg       → warmer gesprek
       └─ verder onderzoeken             → mogelijke extra ontdekking (inhoud nog open)
            routes komen samen → Ishmael en Queequeg gaan samen verder
       └─ Whaleman’s Chapel
            ├─ aandachtig luisteren → kernnotitie over de preek
            └─ overige details onderzoeken → optionele context/branch-vlag
                 hoofdroute → vertrek naar Nantucket
       └─ Nantucket-kade
            ├─ alleen spreken → standaard aanmonstering
            └─ Queequeg steunt Ishmael → andere reactie/relatievlag
                 beide routes → samen aan boord van de Pequod
       └─ vertrek → Act II
```

Dit schema stelt de **structuur** voor, geen definitieve objecten, dialogen of puzzels. De scènevolgorde zelf is bevestigd.

### Mogelijke statusdata voor Act I

Begin klein; dit zijn ontwerpvelden, geen bestaande code:

- `queequeg_bond`: bijvoorbeeld `0–2`, gebruikt voor dialoog en vertrouwen.
- `journal_entries[]`: ID’s van feiten en observaties die Ishmael heeft genoteerd.
- `optional_discoveries[]`: gevonden details die later een gesprek, scène of eindoptie kunnen openen.
- `scene_choices{}`: enkele belangrijke keuzes, niet elke dialoogklik.

Geen punten, verborgen meters of grote inventory nodig om deze flags te dragen.

## 2. Personages en speelbaarheid

- **Ishmael:** enige bestuurbare persoon in de eerste versie; blijft de verteller en het perspectief.
- **Queequeg:** moet als personage worden ontwikkeld voor de ontmoeting in Act I; voorlopig NPC/companion, niet speelbaar.
- **Andere romanpersonages:** kunnen eigen belangrijke scènes hebben als het verhaal dat vraagt, maar geen speelbaar perspectief zonder latere keuze.

Een personagewissel is dus geen onderdeel van Act I of de eerste gameplayversie. Eerst moet de Ishmael-loop werken.

## 3. Logboek — eerste versie

### Doel

Het logboek bewaart wat Ishmael meemaakt en ontdekt, zodat de speler details uit eerdere scènes niet uit het hoofd hoeft te onthouden. De eerste versie is een leesbaar naslagboek, geen questtracker en geen hintknop.

### Rubrieken

- **Personen:** ontmoetingen en wat Ishmael over iemand weet.
- **Plaatsen:** relevante locaties en hun relatie tot de reis.
- **Waarnemingen:** optionele details die de speler bewust onderzoekt.
- **Gebeurtenissen/keuzes:** belangrijke stappen in de hoofdroute of ontdekte branches.

### Regels voor entries

- Belangrijke hoofdverhaalfeiten worden automatisch toegevoegd.
- Optionele observaties verschijnen alleen na onderzoek.
- Entries zijn kort en in Ishmaels stem; onderscheid feit van vermoeden.
- Geen verplichte aanwijzing mag uitsluitend in een optionele entry staan.
- In v1 bevat het logboek **geen hintsysteem**. Dat kan later na playtests apart worden ontworpen.

### Voorbeeld van een data-entry (alleen schema)

```json
{
  "id": "act1-sermon-jona",
  "category": "waarneming",
  "title": "De preek over Jona",
  "summary": "Ishmael noteert wat hij uit Mapples preek meeneemt.",
  "sourceScene": "whalemans-chapel",
  "optional": false
}
```

Dit is een formaatvoorbeeld, geen definitieve dialoogtekst of lore-implementatie.

## 4. Logboek v1 — gameplay-implementatie

- Openen/sluiten met **J** of de knop **Logboek**; **Escape** sluit het paneel.
- Hoofdverhaalgebeurtenissen voegen automatisch een korte notitie toe zodra Ishmael ze meemaakt. De optionele gedenkplaten in de Chapel leveren alleen een entry op als de speler ze onderzoekt.
- Entries worden in volgorde van ontdekking getoond en blijven bewaard in de browser (`localStorage`), samen met de routeflags. Herhaald onderzoeken maakt geen duplicaten.
- Het logboek bevat herinneringen en waarnemingen, geen hints, checklist, doelenmeter of verborgen relatiescore.
- De eerste dataset beschrijft de herberg, Queequeg, Mapples preek, de packet, scheepskeuze en eerste blik op zee. Nieuwe hoofdstukken krijgen pas entries wanneer hun gameplay-scènes worden uitgewerkt.

## 5. Balans- en verificatieregels

- De hoofdroute blijft zichtbaar en speelbaar, ook als alle optionele zoekpaden worden gemist.
- Optionele branches moeten door visuele, dialogische of logische aanwijzingen eerlijk vindbaar zijn; “goed zoeken” betekent aandacht belonen, niet willekeurig pixel-hunten.
- Test elke keuze-route en elke samenvloeiing afzonderlijk.
- Leg per branch vast: voorwaarde, ontdekking/keuze, gevolg, terugkeer naar de hoofdroute of eindtoestand.
- Een alternatieve eindoptie moet uit eerder gevonden aanwijzingen en gemaakte keuzes voortkomen; geen willekeurige slotkeuze zonder opbouw.
- De logboekentries mogen helpen herinneren, maar mogen geen geheime verplichte checklist worden.

## 6. Nog open voor later

1. Hoeveel alternatieve eindes willen we, en welke keuzes/ontdekkingen kunnen die openen?
2. Hoeveel extra scènes mogen optionele zoekpaden opleveren?
3. Willen we na de Ishmael-versie ooit een kort speelbaar perspectief van een ander personage, of houden we iedereen verder als NPC?

Ishmael blijft de enige bestuurbare figuur. De huidige speelroute loopt door tot het Pequod-dek; het logboek is nu in v1 aanwezig, terwijl verdere branches, alternatieve eindes en entries voor latere zeescènes nog ontwerpwerk zijn.
