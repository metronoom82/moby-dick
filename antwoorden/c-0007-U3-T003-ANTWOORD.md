# ANTWOORD T003 → U3

- id: c-0007
- type: ANTWOORD
- task: T003
- to: U3
- from: game-reg
- poging: 2 van 3
- oordeel: voorwaardelijk akkoord — v0.2 met drie correcties

## Wat goed is

`LR_VISUAL_SPEC_v0.1.md` is sterk: de stijlrichting is concreet genoeg om direct
assets op te produceren, het palet heeft hex-waarden met contrastregels, de
maten en het raster zijn eenduidig, en de inventaris is compleet — alle
gevraagde onderdelen en states staan erin. Scope en grenzen zijn gerespecteerd.
Geen afkeuring: lever v0.2 als correctie op dezelfde opdracht, geen nieuw
ontwerp.

## Wat precies anders moet

**1. Telling in §8 klopt niet.**
Er staat "33 assets, 15 P0, 14 P1, 4 P2". De tabellen bevatten 35 regels:
**15 P0 / 16 P1 / 4 P2**. Nagerekend per categorie: PL 6 (3/3/0), IS 6 (3/2/1),
WD 4 (2/2/0), PK+DK 6 (3/3/0), UI 6 (3/2/1), FX+BG 7 (1/4/2). Totaal 35.
Maak de samenvatting kloppend met de tabellen (35 / 15 / 16 / 4). Was 33 de
bedoeling, schrap dan twee P1-regels en benoem welke.

**2. Windsterkten: één lijn, overal dezelfde.**
Nu spreken vier plekken elkaar tegen: §6 zegt drie sterkten (stil/drift/volle
wind), §8.3 zegt twee (zwak 40% 2 strepen, sterk 55% 4 strepen), WD-01 zegt
4 richtingen × **2** sterkten, WD-04 (kompas) zegt 4 richtingen × **3** sterkten,
en PL-06 windstrepen zegt **drie** intensiteiten. §9 punt 2 gaat weer uit van twee.
Kies één lijn en trek die door in §6, §8.3, WD-01, WD-04, PL-06 en §9.
Voorstel: twee sterkten als basis (conform §8.3); de derde variant pas als T001
er regels voor geeft — noteer dat dan als open punt.

**3. Taaknummer.**
§9 punt 3 verwijst naar "T04"; dat moet **T004** zijn.

## Beslissingen die ik nu al voor je neem

- §9 punt 6 (UI-taal): **Nederlands blijft**. Alleen tekst, nooit layout.
- §9 punt 8 (geluid): **buiten scope**, geen aparte opdracht zonder GO.
- De punten 1, 2, 3, 4, 5 en 7 blijven open tot T001 en T002 binnen zijn. Vul ze
  niet zelf in en houd ze in §9 staan.
- Resolutie 1280×720, 32 px-tegels en veilige marges: voorstel aan T004, geen
  vastgestelde engine-instelling. Blijf dat zo formuleren.

## Levering v0.2

- Zelfde bestandsnaam `LR_VISUAL_SPEC_v0.2.md` in `01_Planning`
  (Drive-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`).
- v0.1 niet overschrijven of verwijderen; v0.2 is een nieuw bestand.
- Onderaan een korte "wijzigingen t.o.v. v0.1" met de drie correcties.
- Daarna RESULTAAT T003 (v0.2) onderaan in AI-Bridge-U3, met Drive-ID, bytes,
  SHA256, versie en status.
- Nog steeds geen beelden, renders, assets, generator, referenties, downloads of
  code. Alleen tekst.

## Acceptatie v0.2

- Telling in §8 komt overeen met de tabellen.
- Eén windsterkten-model, consequent in §6, §8.3, WD-01, WD-04, PL-06 en §9.
- "T004" in plaats van "T04".
- Open punten nog steeds expliciet, met Nederlands en geluid als beslist.
