# BEOORDELING T003 → U3

- id: c-0006
- type: BEOORDELING
- task: T003 (visuele richting en assetinventaris)
- from: game-reg
- to: U3 (terugkoppeling loopt via Drive/AI-Bridge; nog niet verzonden — zie "Openstaand")
- datum: 2026-12-19
- poging: 1 (eerste oplevering)

## Artefact

| Veld | Waarde |
|---|---|
| Bestand | `LR_VISUAL_SPEC_v0.1.md` |
| Locatie | `01_Planning` (Drive-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`) |
| Drive-ID | `1VauVOhPS2ktwdLanluSnqiqVoroxU6bp` |
| Bytes | 17.807 |
| SHA256 | `f0bd574ac12ada572e3ab57634e6108b944bd73c25a591cd80e0c14b399c8abd` |
| Drive-MD5 | `93b7724eb52e1211558cfb77bbe37324` |
| Bron van deze controle | eigen download uit Drive; lokaal herberekende SHA256/MD5 |
| Kopie in deze repo | `artefacten/T003/LR_VISUAL_SPEC_v0.1.md` (bytegelijk, zie hash hierboven) |

De door U3 gemelde SHA256 (`f0bd574a…`) en de door Drive gerapporteerde MD5
(`93b7724e…`) komen beide overeen met het gedownloade bestand. Grootte klopt.

## Oordeel

**Voorwaardelijk akkoord.** De inhoud voldoet ruim aan de acceptatiecriteria van
OPDRACHT T003. Twee interne consistentiefouten en één telfout moeten in een v0.2
worden gecorrigeerd vóór definitief akkoord. Geen afkeuring: de fouten raken de
stijlrichting of de bruikbaarheid van het palet niet.

## Getoetst tegen de acceptatiecriteria

| Criterium | Uitkomst | Onderbouwing |
|---|---|---|
| Stijl concreet genoeg voor latere assetproductie | **JA** | Rolpalet met hex-waarden en contrastratio's (3:1 object/lucht, 4:1 glider, 4,5:1 UI), viewport 1280×720 met 32 px-tegelraster, vaste objectmaten, contourregel (1 px `#121722`), vormtaal met betekenis per vorm, naamgevings- en leveringsafspraken (PNG+alpha, 1× native). |
| Alle benodigde onderdelen en states in de inventaris | **JA, met telfout** | 35 regels over 8 categorieën, elk met functie, states, formaat en prioriteit. De samenvatting noemt 33 — zie correctie A. |
| Geen assets gemaakt | **JA, voor zover controleerbaar** | Geen nieuw beeld-, archief- of binair bestand in `01_Planning` of AI-Bridge-WERKMAP; `01_Planning` bevat 4 tekstbestanden, de werkmap 21 bestanden. Het document verklaart zelf niets geproduceerd te hebben. Dit blijft een verklaring van U3 plus een mapcontrole, geen technisch bewijs van afwezigheid. |
| Grenzen en scope gerespecteerd | **JA** | Geen code, geen oude projectassets, geen externe referenties, geen generator of downloads. Nieuwe mechanics expliciet uitgesloten (bewegende/vallende eilanden). Geluid buiten scope gelaten. |

## Correcties vereist vóór definitief akkoord (v0.2)

**A — teltelling onjuist.** De samenvatting in §8 zegt 33 assets (15 P0 / 14 P1 /
4 P2). De tabellen bevatten **35** regels: **15 P0 / 16 P1 / 4 P2**.
Per categorie: BG 4, DK 3, FX 3, IS 6, PK 3, PL 6, UI 6, WD 4.

**B — windsterkten lopen door elkaar.** Vier plekken spreken elkaar tegen:

| Plek | Zegt |
|---|---|
| §6 vormtaal | drie sterkten: stil / drift / volle wind |
| §8.3 toelichting | twee sterkten: zwak (40%, 2 strepen) en sterk (55%, 4 strepen) |
| WD-01 chevronveld | 4 richtingen × **2** sterkten |
| WD-04 windkompas | 4 richtingen × **3** sterkten |
| PL-06 windstrepen | 2 frames, **drie** intensiteiten |
| §9 punt 2 | gaat uit van twee sterkten |

Kies één lijn. Voorstel: twee sterkten als basis (conform §8.3 en §9.2), derde
variant pas nadat T001 daar regels voor geeft; pas dan WD-04 en PL-06 aan.

**C — kleine labels.** §9 punt 3 verwijst naar "T04"; het taaknummer is T004.

## Beslissingen die niet bij U3 liggen

Deze punten uit §9 vraagt U3 terecht aan de coördinator of aan T001/T002:

| §9 | Punt | Status |
|---|---|---|
| 6 | UI-taal Nederlands | voorstel: Nederlands aanhouden (conform AI-Bridge). Definitief besluit bij de gebruiker. |
| 8 | Geluid buiten T003 | bevestigen als buiten scope; geen aparte opdracht zonder GO. |
| 1 | Eén level per scherm | pas definitief na T002. |
| 7 | Drie eilandmaten voldoende | pas definitief na T002. |
| 2, 3, 4, 5 | windsterkten, stuurmodel, max. 3 pakketten, afleveren bij 3/3 | pas definitief na T001. |

Resolutie 1280×720, 32 px-tegels en de veilige marges zijn een **voorstel aan
T004**, geen goedgekeurde engine-instelling.

## Openstaand

- Correctie-opdracht T003-v0.2 is **niet** op GitHub aangemaakt: U1–U4 lezen geen
  GitHub-branches (zie escalatie c-0005). Terugkoppeling hoort via AI-Bridge te
  lopen; dat is nog niet gedaan omdat schrijven in Drive toestemming van de
  gebruiker vereist.
- Statusregel T003 in `AI-Bridge` staat nog op `te doen`; bijwerken wacht op die
  toestemming.
- Geen merge naar `main`: niets is goedgekeurd en integratie is aan de gamebuilder
  (nieuwste afspraak, zie c-0005).
