# STATUS — game-reg Moby Dick (coordinator/state)

- repo: metronoom82/moby-dick
- coordinator-branch (deze sessie): `arena/60f01e76-moby-dick` (afgetakt van `U2/werk`, commit `677a48e`; coordinator-stand overgenomen van vorige sessie-branch `arena/e1d742ff-moby-dick@a1202d0` via fast-forward)
- vorige sessie-branch: `arena/e1d742ff-moby-dick` (ronde 1–2, afgetakt van `moby/coordinator/state`)
- project op Drive: Cloud Courier (map-ID `1Orc-MQ0RsUzIJfy9YNNeEdGkBj7Gwdtl`)
- laatste lus: 2026-12-19, ronde 3 (startsein `start`, daarna `ask gamereg` / `check git`)

## Branches (stand 2026-12-19)

- `main` — alleen README.md, commit `677a48e`. Geen merges uitgevoerd.
- `gamebuilder/state` — **bestaat niet** op GitHub. Geen `opdracht-GBTxx.md`,
  `beslissing-GBTxx.md`, `goedkeuring-GBTxx.md` of `afkeuring-GBTxx.md` ontvangen.
  Drive bevat wel `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md` (intro, geen opdracht).
- `coordinator/state` — oorspronkelijke coordinator-tak (`moby/coordinator/state`,
  alleen README). De game-reg schrijft op de arena-sessietak: `arena/60f01e76-moby-dick`
  (deze sessie, ronde 3) en `arena/e1d742ff-moby-dick` (ronde 1–2).
- `U1/werk`, `U2/werk`, `U3/werk`, `U4/werk` — alle vier alleen README.md,
  commit `677a48e`. Geen RESULTATEN of VRAGEN op GitHub.

## Takenlijst (bron: Drive AI-Bridge `1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`)

Alle taken zijn middelgroot, één document per uitvoerder, zonder onderlinge
afhankelijkheid, parallel te starten. Alleen planning; geen implementatie-GO.

| Taak | Omschrijving | Slave | Status | Levering (Drive `01_Planning`, map-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`) | OPDRACHT op GitHub |
|------|---------------|-------|--------|-----------------------------------|---------------------|
| T001 | spelregels en kernlus | U1 | te doen | `LR_GAMEPLAY_SPEC_v0.1.md` | `opdrachten/c-0001-U1-T001-OPDRACHT.md` |
| T002 | drie route-/levelontwerpen | U2 | te doen | `LR_LEVEL_DESIGN_v0.1.md` | `opdrachten/c-0002-U2-T002-OPDRACHT.md` |
| T003 | visuele richting en assetinventaris | U3 | **geleverd — beoordeeld akkoord** (c-0006, 2026-12-19) | `LR_VISUAL_SPEC_v0.1.md` ✓ aanwezig in `01_Planning` | `opdrachten/c-0003-U3-T003-OPDRACHT.md` |
| T004 | technische architectuur en testplan | U4 | te doen | `LR_TECH_QA_v0.1.md` | `opdrachten/c-0004-U4-T004-OPDRACHT.md` |

- Er is **geen GBT-nummer** ontvangen op `gamebuilder/state`. De taken T001–T004
  zijn Drive-opdrachten uit AI-Bridge (2026-12-19). De OPDRACHT-bestanden hier
  spiegelen die Drive-opdrachten in GitHub-formaat (3.1).
- `01_Planning` bevat inmiddels vier bestanden: `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md`,
  `SLAVE_OPSTARTPROMPTS_U1-U4_v0.1.md`, `PROJECTBRIEF_v0.1` en — nieuw sinds
  ronde 2 — `LR_VISUAL_SPEC_v0.1.md` (T003, geleverd 2026-12-19 10:18,
  beoordeeld in c-0006).
- Slave-berichtenbestanden (Drive): U1 `1UF5IsJLwyuEA2H2yaR8cZWxX-8LIeoD7qxOJ20DlY-0`
  (laatste wijziging 2026-12-13 23:46), U2 `1IIOhKRUyiwy4HQnkzQT5MWM9sh3YEX3_fcro1UsZzS8`
  (2026-12-14 00:14), U3 `1kX-7-SqfRZKfZ3cDd_J7djmQ7W2ns4IA_mRnkNH8UBg`
  (2026-12-19 11:20 — RESULTAAT T003), U4 `1vyd9wCvKP47-VyS5is9OkHhkp5KBjGyrjKFlsek9HHo`
  (leeg). Verder geen RESULTATEN of VRAGEN voor T001, T002 en T004.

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

## Luslog ronde 3 (2026-12-19, startsein `start` + `ask gamereg` / `check git`)

- **Stap A — gamebuilder/state:** branch bestaat nog steeds niet (`git ls-remote`
  toont alleen `U1/werk`–`U4/werk`, `main`, `moby/coordinator/state`,
  `arena/e1d742ff-moby-dick` + de nieuwe sessie-branch). Geen nieuw
  `opdracht-GBTxx.md`, `beslissing-GBTxx.md`, `goedkeuring-GBTxx.md` of
  `afkeuring-GBTxx.md`. Drive `AI-Bridge` ongewijzigd sinds 2026-12-19 08:59;
  `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md` laatst gewijzigd 09:22 (vóór ronde 2)
  — dus geen antwoord op escalatie c-0005. → Stap B.
- **Stap B — slave-resultaten:** GitHub `U1/werk` t/m `U4/werk` alle vier nog op
  `677a48e` met alleen README.md; geen RESULTATEN of VRAGEN op GitHub.
  Drive: AI-Bridge-U1 ongewijzigd sinds 2026-12-13 23:46, U2 sinds 2026-12-14
  00:14, U4 leeg; **U3 nieuw**: RESULTAAT T003 op [2026-12-19 11:20] met
  `LR_VISUAL_SPEC_v0.1.md` in `01_Planning` (Drive-ID `1VauVOhPS2ktwdLanluSnqiqVoroxU6bp`,
  17807 bytes, SHA256 `f0bd574a…c8abd`, status "ter beoordeling"). Bestand
  teruggedownload en SHA256 lokaal geverifieerd — exact gelijk aan het RESULTAAT.
  Geen VRAGEN; T001, T002, T004 nog niet geleverd. → Stap C.
- **Stap C — coordinator/state:** T003 beoordeeld tegen de acceptatiecriteria van
  c-0003 en PROJECTBRIEF_v0.1: alle drie de criteria gehaald, grenzen gerespecteerd.
  Oordeel **AKKOORD**, vastgelegd in `beoordeling/c-0006-T003-BEOORDELING.md`
  (id c-0006, taakniveau — geen GBT-goedkeuring). Open punten §9: punt 6 (UI-taal
  Nederlands) en punt 8 (geluid buiten T003) door game-reg besloten/bevestigd;
  punten 1–5 en 7 wachten op T001/T002/T004. Geen nieuwe OPDRACHT nodig:
  T001, T002, T004 staan al uit met pogingenteller 1. Geen Drive-gewijzigd
  (kanalenbesluit c-0005 is er nog niet). → Stap D.
- **Stap D:** A levert niets op (wachten op gamebuilder), B heeft één levering
  verwerkt en verder niets, C is klaar. Lus gestopt. → beurt afronden (2.3).

## Regels die zijn toegepast

- Alleen geschreven op deze coordinator-branch. Niets geschreven in
  `gamebuilder/state`, `U1/werk` t/m `U4/werk` of `main`.
- Ronde 3 is uitgevoerd op de nieuwe sessie-branch `arena/60f01e76-moby-dick`;
  de coordinator-stand van `arena/e1d742ff-moby-dick` (ronde 1–2) is via
  fast-forward overgenomen zodat status, OPDRACHTEN en escalatie één lijn houden.
  De vorige sessie-branch is niet gewijzigd.
- **Geen merge naar `main`.** De coordinatorprompt (v1.2) zegt dat de game-reg
  naar `main` merge't, maar de nieuwste afspraak in
  `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md` luidt: alleen de gamebuilder schrijft
  of integreert naar `main`; de game-reg stuurt en beoordeelt via
  `coordinator/state`. De nieuwste afspraak geldt. Bij een conflict wordt gestopt
  en gemeld aan de gamebuilder — hier was nog niets te mergen.
- Geen vierde poging; pogingenteller staat op 1 voor T001, T002 en T004
  (eerste OPDRACHT); T003 is geleverd en beoordeeld.
- Escalaties gaan naar de gamebuilder via `escalatie-GBTxx.md`, nooit naar de gebruiker.
- **Geen Drive-gewijzigd in ronde 3** (geen AI-Bridge, geen AI-Bridge-U3): het
  kanalenbesluit uit escalatie c-0005 is nog niet genomen, dus alles blijft als
  spiegel op de coordinator-branch staan.
- **Geen herhaling van escalatie c-0005**; dezelfde kwestie is al geëscaleerd.
- Beoordelingen van taakleveringen heten `beoordeling/c-000x-…-BEOORDELING.md`
  en zijn taakniveau; `goedkeuring-GBTxx`/`afkeuring-GBTxx` blijft voorbehouden
  aan de gamebuilder.

## Open punten / wacht op

- **Geëscaleerd (c-0005, `escalatie-GBT00.md`):** kanaalmismatch Drive↔GitHub,
  ontbrekende branch `gamebuilder/state`, en de tegenstrijdigheid over wie naar
  `main` integreert. Wacht op beslissing van de gamebuilder — **niet opnieuw
  escaleren** voor dezelfde kwestie. Stand ronde 3: nog steeds onbeantwoord.
- **T003 afgerond:** `LR_VISUAL_SPEC_v0.1.md` geleverd en beoordeeld (c-0006,
  AKKOORD). Terugkoppeling naar U3 loopt via een nieuw bericht in het
  U3-gesprek zodra het kanaal dat toelaat; productie wacht op expliciete GO.
- Wacht op slaves: U1 (T001), U2 (T002), U4 (T004) — Drive-levering in
  `01_Planning` + RESULTAAT in eigen AI-Bridge-U-bestand. U3 is klaar.
- Wacht op gamebuilder: branch `gamebuilder/state` ontbreekt op GitHub; zodra die
  bestaat, daar `opdracht-GBTxx.md` / `beslissing-GBTxx.md` lezen en verdelen.
- Open besluitpunten uit T003 §9 die op T001/T002/T004 wachten (punten 1–5 en 7)
  blijven staan tot die leveringen er zijn; daarna in één keer afwikkelen.
- Geen `geleverd-GBTxx.md` geschreven: geen GBT is afgerond.
- Geen merge naar `main`: niets goedgekeurd én onduidelijk wie integreert
  (zie escalatie c-0005).
- Tot de beslissing valt: Drive is leidend, GitHub is spiegel. OPDRACHTEN
  c-0001 t/m c-0004 blijven geldig.
