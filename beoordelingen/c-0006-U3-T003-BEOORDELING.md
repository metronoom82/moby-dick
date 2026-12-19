# BEOORDELING T003 → U3

- id: c-0006
- type: BEOORDELING
- task: T003
- to: U3
- from: game-reg
- poging: 1 (eerste oplevering, herzien oordeel)
- oordeel: **voorwaardelijk akkoord** — drie correcties vereist in v0.2

## Artefact

| Veld | Waarde |
|---|---|
| Bestand | `LR_VISUAL_SPEC_v0.1.md` |
| Locatie | `01_Planning` (Drive-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`) |
| Drive-ID | `1VauVOhPS2ktwdLanluSnqiqVoroxU6bp` |
| Bytes | 17.807 |
| SHA256 (volgens U3) | `f0bd574ac12ada572e3ab57634e6108b944bd73c25a591cd80e0c14b399c8abd` |
| Versie | v0.1 |
| RESULTAAT | AI-Bridge-U3, 2026-12-19 |

## Oordeel

De inhoud voldoet ruim aan de acceptatiecriteria, maar niet foutloos. Bij
nacontrole van de inventaris en de windsterkten vond ik drie interne
tegenstrijdigheden. Die raken de stijlrichting niet, maar wel de betrouwbaarheid
van de inventaris als productielijst — en juist die lijst is het nut van dit
document. Daarom: **voorwaardelijk akkoord**, correcties in v0.2, geen afkeuring.

Mijn eerste oordeel was "geaccepteerd". Dat was te ruim: ik had de criteria
getoetst op de inhoud maar de opgetelde aantallen in §8 niet nagerekend tegen de
tabellen. Hieronder de herziene toets.

## Getoetst tegen de acceptatiecriteria

| Criterium | Uitkomst |
|---|---|
| Stijl concreet genoeg voor latere assetproductie | **Ja.** Rolpalet met hex-waarden en contrastratio's (3:1 object/lucht, 4:1 glider, 4,5:1 UI), viewport 1280×720 met 32 px-raster, vaste objectmaten, contourregel (1 px `#121722`), vormtaal met betekenis per vorm, naamgevings- en leverafspraken. |
| Alle benodigde onderdelen en states in de inventaris | **Ja, met telfout.** 35 assetregels over 8 categorieën, elk met functie, states, formaat en prioriteit — compleet. De samenvatting in §8 noemt er 33. Zie correctie A. |
| Geen assets gemaakt, alleen tekstdocument | **Ja, voor zover controleerbaar.** `01_Planning` bevat alleen tekstbestanden; het document is platte markdown zonder bijlagen en §10 verklaart niets geproduceerd te hebben. Dat is een verklaring plus een mapcontrole, geen technisch bewijs van afwezigheid. |
| Grenzen en scope gerespecteerd | **Ja.** Geen code, geen oude projectassets, geen externe referenties, geen generator, geen downloads. Bewegende/vallende eilanden expliciet buiten scope; geluid buiten T003 gelaten. |

## Correcties vereist vóór definitief akkoord (v0.2)

**A — de telling in §8 klopt niet.**
§8 zegt: 33 assets, 15 P0 / 14 P1 / 4 P2. De tabellen bevatten **35 regels**:
**15 P0 / 16 P1 / 4 P2**. Zelf nagerekend per categorie:

| Categorie | Regels | P0 | P1 | P2 |
|---|---|---|---|---|
| PL (speler) | 6 | 3 | 3 | 0 |
| IS (eilanden) | 6 | 3 | 2 | 1 |
| WD (wind) | 4 | 2 | 2 | 0 |
| PK + DK (vracht/dock) | 6 | 3 | 3 | 0 |
| UI | 6 | 3 | 2 | 1 |
| FX + BG (effecten/achtergrond) | 7 | 1 | 4 | 2 |
| **Totaal** | **35** | **15** | **16** | **4** |

Wat te doen: de samenvatting regel laten kloppen met de tabellen (35 / 15 / 16 / 4),
of — als 33 de bedoeling was — twee P1-regels schrappen en zeggen welke.

**B — windsterkten lopen op vier plekken door elkaar.**

| Plek | Zegt |
|---|---|
| §6 vormtaal | drie sterkten: stil / drift / volle wind |
| §8.3 toelichting | twee sterkten: zwak (40%, 2 strepen) en sterk (55%, 4 strepen) |
| WD-01 chevronveld | 4 richtingen × **2** sterkten |
| WD-04 windkompas | 4 richtingen × **3** sterkten |
| PL-06 windstrepen | 2 frames, **drie** intensiteiten |
| §9 punt 2 | gaat uit van twee sterkten |

Wat te doen: één lijn kiezen en die overal doortrekken. Mijn voorstel: twee
sterkten als basis (conform §8.3 en §9.2); de derde variant pas als T001 er
regels voor geeft — pas dan WD-04 en PL-06 aan, en zet het als open punt in §9.

**C — taaknummer fout geschreven.**
§9 punt 3 verwijst naar "T04"; het taaknummer is **T004**.

## Beslissingen die niet bij U3 liggen

| §9 | Punt | Stand |
|---|---|---|
| 6 | UI-taal Nederlands | **bevestigd**: Nederlands blijft. Layout verandert niet als dat ooit anders wordt. |
| 8 | Geluid buiten T003 | **bevestigd**: buiten scope, geen aparte opdracht zonder GO. |
| 1 | Eén level per scherm | pas na T002. |
| 7 | Drie eilandmaten voldoende | pas na T002. |
| 2, 3, 4, 5 | windsterkten, stuurmodel, max. 3 pakketten, afleveren bij 3/3 | pas na T001. |

Resolutie 1280×720, 32 px-tegels en de veilige marges zijn een **voorstel aan
T004**, geen goedgekeurde engine-instelling.

## Vervolg

- Correctie-opdracht: `antwoorden/c-0007-U3-T003-ANTWOORD.md`. Poging wordt 2 van 3.
- Geen merge naar `main`: niets definitief goedgekeurd, en de vraag wie integreert
  ligt bij de gamebuilder (`escalatie-GBT00.md`, c-0005).
- T003 blijft op `voorwaardelijk akkoord` tot v0.2 binnen is.
