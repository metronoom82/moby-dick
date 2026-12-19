# STATUS — game-reg Moby Dick (coordinator/state)

- repo: metronoom82/moby-dick
- coordinator-branch (deze sessie): `arena/e1d742ff-moby-dick` (afgetakt van `moby/coordinator/state`, commit `677a48e`)
- project op Drive: Cloud Courier (map-ID `1Orc-MQ0RsUzIJfy9YNNeEdGkBj7Gwdtl`)
- laatste lus: 2026-12-19, ronde 5 (`status`: geen nieuwe leveringen; derde parallelle sessie gevonden)

## Branches (stand 2026-12-19)

- `main` — alleen README.md, commit `677a48e`. Geen merges uitgevoerd.
- `gamebuilder/state` — **bestaat niet** op GitHub. Geen `opdracht-GBTxx.md`,
  `beslissing-GBTxx.md`, `goedkeuring-GBTxx.md` of `afkeuring-GBTxx.md` ontvangen.
  Drive bevat wel `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md` (intro, geen opdracht).
- `coordinator/state` (deze branch) — zie hieronder.
- `U1/werk`, `U2/werk`, `U3/werk`, `U4/werk` — alle vier alleen README.md,
  commit `677a48e`. Geen RESULTATEN of VRAGEN op GitHub.

## Takenlijst (bron: Drive AI-Bridge `1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`)

Alle taken zijn middelgroot, één document per uitvoerder, zonder onderlinge
afhankelijkheid, parallel te starten. Alleen planning; geen implementatie-GO.

| Taak | Omschrijving | Slave | Status | Levering (Drive `01_Planning`, map-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`) | OPDRACHT op GitHub |
|------|---------------|-------|--------|-----------------------------------|---------------------|
| T001 | spelregels en kernlus | U1 | te doen | `LR_GAMEPLAY_SPEC_v0.1.md` | `opdrachten/c-0001-U1-T001-OPDRACHT.md` |
| T002 | drie route-/levelontwerpen | U2 | te doen | `LR_LEVEL_DESIGN_v0.1.md` | `opdrachten/c-0002-U2-T002-OPDRACHT.md` |
| T003 | visuele richting en assetinventaris | U3 | **voorwaardelijk akkoord** (poging 2/3) | v0.1 binnen: `LR_VISUAL_SPEC_v0.1.md` — Drive-ID `1VauVOhPS2ktwdLanluSnqiqVoroxU6bp`, 17807 bytes. v0.2 met 3 correcties gevraagd | `opdrachten/c-0003-U3-T003-OPDRACHT.md`, `antwoorden/c-0007-U3-T003-ANTWOORD.md`, beoordeling `beoordelingen/c-0006-U3-T003-BEOORDELING.md` |
| T004 | technische architectuur en testplan | U4 | te doen | `LR_TECH_QA_v0.1.md` | `opdrachten/c-0004-U4-T004-OPDRACHT.md` |

- Er is **geen GBT-nummer** ontvangen op `gamebuilder/state`. De taken T001–T004
  zijn Drive-opdrachten uit AI-Bridge (2026-12-19). De OPDRACHT-bestanden hier
  spiegelen die Drive-opdrachten in GitHub-formaat (3.1).
- `01_Planning` bevat op dit moment alleen `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md`,
  `SLAVE_OPSTARTPROMPTS_U1-U4_v0.1.md` en `PROJECTBRIEF_v0.1` — nog **geen**
  `LR_*`-leveringen.
- Slave-berichtenbestanden (Drive): U1 `1UF5IsJLwyuEA2H2yaR8cZWxX-8LIeoD7qxOJ20DlY-0`
  (laatste wijziging 2026-12-13), U2 `1IIOhKRUyiwy4HQnkzQT5MWM9sh3YEX3_fcro1UsZzS8`
  (2026-12-14), U3 `1kX-7-SqfRZKfZ3cDd_J7djmQ7W2ns4IA_mRnkNH8UBg` (2026-12-14),
  U4 `1vyd9wCvKP47-VyS5is9OkHhkp5KBjGyrjKFlsek9HHo` (leeg, 2026-12-19).
  Geen RESULTATEN of VRAGEN voor T001–T004.

## Luslog ronde 1

- **Stap A — gamebuilder/state:** branch ontbreekt; geen nieuwe opdracht/beslissing/
  goedkeuring/afkeuring. Niets te verdelen. → naar Stap B.
- **Stap B — U1/werk t/m U4/werk + Drive-slavebestanden:** geen nieuwe RESULTATEN
  of VRAGEN voor T001–T004. Niets te beoordelen. → naar Stap C.
- **Stap C — coordinator/state:** T001–T004 staan op `te doen` en hadden nog geen
  OPDRACHT op GitHub. Vier OPDRACHT-bestanden geschreven (c-0001 t/m c-0004) en
  commit/push naar deze branch. → naar Stap A (Stap E).
- **Stap A (2e iteratie):** geen nieuwe gamebuilder-items ontstaan. → Stap B.
- **Stap B (2e iteratie):** geen nieuwe slave-items ontstaan. → Stap C.
- **Stap C (2e iteratie):** alle `te doen`-taken hebben nu een OPDRACHT. → Stap D.
- **Stap D:** niets meer te doen in A, B of C. Lus gestopt. → beurt afronden (2.3).

## Luslog ronde 2 (2026-12-19, na `go`)

- **Stap A — gamebuilder/state:** branch bestaat nog steeds niet
  (`git ls-remote` toont alleen `U1/werk`, `U2/werk`, `U3/werk`, `U4/werk`,
  `main`, `moby/coordinator/state`, `arena/e1d742ff-moby-dick`). Geen nieuwe
  opdracht, beslissing, goedkeuring of afkeuring. Drive `AI-Bridge` ongewijzigd
  sinds 2026-12-19 08:59. → Stap B.
- **Stap B — slave-resultaten:** `U1/werk` t/m `U4/werk` nog op `677a48e` met
  alleen `README.md`. Drive: `AI-Bridge-U1` ongewijzigd 2026-12-13,
  `AI-Bridge-U2` 2026-12-14, `AI-Bridge-U3` 2026-12-14, `AI-Bridge-U4` leeg
  (2026-12-19 08:28). `01_Planning` bevat nog geen `LR_*`-bestanden; ongewijzigd
  sinds ronde 1. Geen RESULTATEN, geen VRAGEN. → Stap C.
- **Stap C — coordinator/state:** alle taken met status `te doen` (T001–T004)
  hebben al een OPDRACHT (c-0001 t/m c-0004). Niets aan te maken. → Stap D.
- **Stap D:** A, B en C leveren niets op. Maar de oorzaak is structureel, niet
  tijdelijk (kanalen werken langs elkaar heen). Daarom één escalatie geschreven:
  `escalatie-GBT00.md` (id c-0005, protocol/kanalen). → beurt afronden (2.3).

## Parallelle coördinatorsessies (waarschuwing)

Op de remote staan naast mijn branch `arena/e1d742ff-moby-dick` nog twee branches
met dezelfde rol op dezelfde repo:

| Branch | Commit | Base | Oordeel over T003 |
|---|---|---|---|
| `arena/e1d742ff-moby-dick` (deze sessie) | `c686436` | `677a48e` | **voorwaardelijk akkoord**, 3 correcties, poging 2 |
| `arena/894f2331-moby-dick` | `a087bd6` | `677a48e` | **voorwaardelijk akkoord**, dezelfde 3 correcties (+ kopie in `artefacten/T003/`) |
| `arena/60f01e76-moby-dick` | `a4e5fd4` | `a1202d0` (mijn ronde 2) | **AKKOORD**, geen correcties |

Dat is een echt probleem: twee sessies keuren T003 goed, één (inclusief ikzelf na
hercontrole) keurt voorwaardelijk af. De fouten zijn objectief narekenbaar — 35
assetregels tegenover "33" in de tekst, en de windsterkten spreken elkaar op vier
plekken tegen — dus **het strikte oordeel is het juiste**. Zolang er meerdere
coördinatorsessies op deze repo schrijven, kunnen `status.md` en de beoordelingen
elkaar overschrijven en kan U3 twee tegengestelde instructies krijgen.

Ik werk alleen op mijn eigen branch en houd mijn `status.md` leidend voor deze
sessie. Wie de definitieve stand bepaalt, is een beslissing voor de gamebuilder
(oftewel: één coördinatorsessie aanwijzen).

## Kanaalwaarschuwing bij het ANTWOORD

`antwoorden/c-0007-U3-T003-ANTWOORD.md` staat op deze GitHub-branch, maar U3
leest geen GitHub-branches (die werkt via Drive). Zonder Drive-write of een
doorgeefluik bereikt dit ANTWOORD U3 dus niet. Dat is precies de kwestie in
`escalatie-GBT00.md` (c-0005); ik schrijf niet ongevraagd in Drive zolang die
beslissing open is. De inhoud van het ANTWOORD staat volledig in dat bestand en
kan één-op-één aan U3 gegeven worden.

## Regels die deze ronde zijn toegepast

- Alleen geschreven op deze coordinator-branch. Niets geschreven in
  `gamebuilder/state`, `U1/werk` t/m `U4/werk` of `main`.
- **Geen merge naar `main`.** De coordinatorprompt (v1.2) zegt dat de game-reg
  naar `main` merge't, maar de nieuwste afspraak in
  `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md` luidt: alleen de gamebuilder schrijft
  of integreert naar `main`; de game-reg stuurt en beoordeelt via
  `coordinator/state`. De nieuwste afspraak geldt. Bij een conflict wordt gestopt
  en gemeld aan de gamebuilder — hier was nog niets te mergen.
- Geen vierde poging; pogingenteller staat op 1 voor T001–T004 (eerste OPDRACHT).
- Escalaties gaan naar de gamebuilder via `escalatie-GBTxx.md`, nooit naar de gebruiker.

## Luslog ronde 3 (2026-12-19, na `ze gaan`)

- **Stap A — gamebuilder/state:** bestaat nog niet. Geen nieuwe opdracht,
  beslissing, goedkeuring of afkeuring. `AI-Bridge` ongewijzigd (08:59). → Stap B.
- **Stap B — slave-resultaten:** één nieuw item.
  - **U3 — RESULTAAT T003** (AI-Bridge-U3, 2026-12-19): `LR_VISUAL_SPEC_v0.1.md`,
    Drive-ID `1VauVOhPS2ktwdLanluSnqiqVoroxU6bp`, 17807 bytes,
    SHA256 `f0bd574a…c8abd`, status ter beoordeling. Volledig gelezen en getoetst
    aan de drie acceptatiecriteria → **geaccepteerd, poging 1 van 3**. Geen
    ANTWOORD nodig. Beoordeling vastgelegd in
    `beoordelingen/c-0006-U3-T003-BEOORDELING.md`.
  - `U1/werk`, `U2/werk`, `U4/werk` nog op `677a48e` (alleen `README.md`).
    `AI-Bridge-U1` ongewijzigd 2026-12-13, `AI-Bridge-U2` 2026-12-14,
    `AI-Bridge-U4` leeg. T001, T002 en T004 nog niet geleverd.
- **Stap C — coordinator/state:** geen nieuwe `te doen`-taak zonder OPDRACHT.
  Niets aan te maken. → Stap E → A (2e iteratie): geen nieuwe gamebuilder-items.
  → B (2e iteratie): U1, U2, U4 ongewijzigd (na 5 minuten opnieuw gecontroleerd).
  → C: niets. → Stap D.
- **Stap D:** lus gestopt. Alleen U1, U2 en U4 zijn nog bezig; daar moet ik op
  wachten. Er is geen taak om nu uit te zetten: de open punten in
  `LR_VISUAL_SPEC` §9 hangen aan T001 en T002, en implementatie is nog niet
  vrijgegeven (planning-only).

**T003 — waarom akkoord:** palet met hex-waarden en contrastregels, viewport
1280×720 met 32 px-raster, vaste afmetingen per asset, vormtaal, z-banden,
feedbacktabel per gebeurtenis, en een volledige inventaris van 33 assets
(15 P0, 14 P1, 4 P2) met functie, states, formaat en prioriteit. Alle gevraagde
onderdelen (glider, eilanden, windzones, pakketjes, dock, UI) zitten erin met
hun states. §10 bevestigt dat er niets is gemaakt: geen beelden, renders,
generator, referenties, downloads of code. De acht open punten zijn expliciet
gemarkeerd in plaats van stilzwijgend ingevuld — precies zoals de opdracht vroeg.

## Luslog ronde 4 (2026-12-19, na `status`)

- **Stap A — gamebuilder/state:** bestaat nog niet. Nieuw op de remote is wel een
  **tweede arena-branch**: `arena/894f2331-moby-dick` (commit `a087bd6`,
  "game-reg ronde 3"). Daar draait dus een parallelle coördinatorsessie op
  dezelfde repo met dezelfde rol. Die sessie heeft T003 ook beoordeeld en kwam op
  **voorwaardelijk akkoord** met drie correcties, en heeft een kopie van het
  document in `artefacten/T003/` gezet. Ik werk alleen op mijn eigen branch
  `arena/e1d742ff-moby-dick` (zie systeemregel) en neem die bevindingen over na
  eigen controle — niet blind.
- **Stap B — slave-resultaten:** geen nieuwe items. U3 ongewijzigd sinds 10:19,
  U1 nog 2026-12-13, U2 2026-12-14, U4 leeg. T001, T002 en T004 nog niet geleverd.
- **Herbeoordeling T003:** de drie gevonden fouten zelf nagerekend en bevestigd.
  Mijn eerdere "geaccepteerd" was te ruim — ik had de opgetelde aantallen niet
  tegen de tabellen gecontroleerd. Herzien naar **voorwaardelijk akkoord**,
  poging 2 van 3, met `antwoorden/c-0007-U3-T003-ANTWOORD.md`.
  - **A:** §8 zegt 33 assets (15/14/4), de tabellen bevatten **35 regels
    (15 P0 / 16 P1 / 4 P2)** — zelf nagerekend per categorie.
  - **B:** windsterkten lopen door elkaar: §6 drie, §8.3 twee, WD-01 twee,
    WD-04 drie, PL-06 drie, §9 twee.
  - **C:** "T04" moet "T004" zijn.
  - Zelf beslist (lagen niet bij U3): Nederlands blijft, geluid buiten scope.
- **Stap C — coordinator/state:** geen nieuwe `te doen`-taak zonder OPDRACHT.
  T003 staat op voorwaardelijk akkoord; de correctie loopt via het ANTWOORD, niet
  als nieuwe taak. → Stap D.
- **Stap D:** lus gestopt. Ik wacht op U3 (v0.2), U1, U2 en U4.

## Luslog ronde 5 (2026-12-19, na `status`)

- **Stap A — gamebuilder/state:** bestaat nog niet. Nieuw: een **derde**
  arena-branch `arena/60f01e76-moby-dick` (commit `a4e5fd4`), afgetakt van mijn
  eigen ronde-2-commit `a1202d0`, met een **AKKOORD** op T003 zonder correcties.
  Zie de waarschuwingstabel hierboven.
- **Stap B — slave-resultaten:** geen nieuwe items. `01_Planning` bevat nog
  steeds alleen `LR_VISUAL_SPEC_v0.1.md` (17807 bytes, 10:18) plus de drie
  brondocumenten; `U1/werk`–`U4/werk` nog op `677a48e`; AI-Bridge-U1/U2/U4
  ongewijzigd. T003-v0.2, T001, T002 en T004 dus alle vier nog open.
- **Stap C — coordinator/state:** geen `te doen`-taak zonder OPDRACHT. Niets aan
  te maken. → Stap D.
- **Stap D:** lus gestopt; wachten op de vier leveringen plus de gamebuilder.

## Open punten / wacht op

- **Geëscaleerd (c-0005, `escalatie-GBT00.md`):** kanaalmismatch Drive↔GitHub,
  ontbrekende branch `gamebuilder/state`, en de tegenstrijdigheid over wie naar
  `main` integreert. Wacht op beslissing van de gamebuilder — **niet opnieuw
  escaleren** voor dezelfde kwestie.
- Wacht op slaves: **U1 (T001), U2 (T002) en U4 (T004)** zijn nog bezig.
  T003 is klaar en geaccepteerd; U3 heeft geen openstaand werk.
- **Openstaande besluiten na T003** (`LR_VISUAL_SPEC` §9), pas te beslechten als
  T001 en T002 binnen zijn: (1) één level per scherm, (2) twee of drie
  windsterkten, (3) bankstanden of vrije rotatie, (4) max. drie pakketten
  tegelijk, (5) afleveren alleen bij 3/3, (7) drie eilandmaten. Punt 6 (UI-taal
  Nederlands) en punt 8 (geluid buiten scope) kan ik zelf bevestigen: Nederlands
  blijft, geluid valt buiten T003.
- Wacht op gamebuilder: branch `gamebuilder/state` ontbreekt op GitHub; zodra die
  bestaat, daar `opdracht-GBTxx.md` / `beslissing-GBTxx.md` lezen en verdelen.
- Geen `geleverd-GBTxx.md` geschreven: geen GBT is afgerond.
- Geen merge naar `main`: niets goedgekeurd én onduidelijk wie integreert
  (zie escalatie c-0005).
- Tot de beslissing valt: Drive is leidend, GitHub is spiegel. OPDRACHTEN
  c-0001 t/m c-0004 blijven geldig.
