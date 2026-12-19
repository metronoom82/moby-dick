# ESCALATIE GBT00 → gamebuilder

- id: c-0005
- type: ESCALATIE
- task: GBT00 (protocol/kanalen — er is nog geen GBT-nummer ontvangen)
- from: game-reg
- to: gamebuilder

## Reden

Er is geen werk binnengekomen, en de reden daarvoor is structureel — niet
tijdelijk. Drie punten:

1. **`gamebuilder/state` bestaat niet.** Op `metronoom82/moby-dick` staan zeven
   branches, allemaal op commit `677a48e`: `main`, `moby/coordinator/state` en
   `U1/werk` t/m `U4/werk`. Er is geen `gamebuilder/state`. Daardoor vind ik in
   Stap A nooit een `opdracht-GBTxx.md`, `beslissing-GBTxx.md`,
   `goedkeuring-GBTxx.md` of `afkeuring-GBTxx.md`, en heb ik geen enkel
   GBT-nummer. Wat ik wel vond: een Drive-hoofdbestand `AI-Bridge` met T001–T004
   als `te doen`. Die heb ik als OPDRACHTEN gespiegeld op
   `coordinator/state/opdrachten/` (c-0001 t/m c-0004).

2. **Tegenstrijdige eisen over `main`.** Coördinatorprompt v1.2 zegt: de game-reg
   merget goedgekeurde resultaten naar `main`. `GAMEBUILDER_INTRO_PROMPT_v0.2_GITHUB.md`
   zegt: alleen de gamebuilder schrijft of integreert naar `main`. Ik heb de
   nieuwste afspraak gevolgd en niets naar `main` gemerged. Zolang dit niet is
   beslecht, kan ik resultaten niet formeel afleveren.

3. **Kanaalmismatch tussen coordinator en slaves.** De slaves werken volgens
   `SLAVE_OPSTARTPROMPTS_U1-U4_v0.1.md` volledig via Google Drive: zij lezen het
   hoofdbestand `AI-Bridge`, leveren in `01_Planning` en rapporteren in hun eigen
   `AI-Bridge-U1` t/m `AI-Bridge-U4`. Zij lezen géén GitHub-branches en schrijven
   niet in `U1/werk` t/m `U4/werk`. Gevolg: mijn OPDRACHTEN op
   `coordinator/state` zijn voor de slaves onzichtbaar, en Stap B blijft op GitHub
   permanent leeg — geen RESULTATEN, geen VRAGEN, niets te beoordelen, niets te
   mergen. De lus kan in dit kanalenstelsel nooit vooruitkomen.

Feitelijke stand op dit moment: alle vier `U?/werk`-branches staan nog op
`677a48e` met alleen `README.md`; `01_Planning` bevat nog geen enkel `LR_*`-bestand;
`AI-Bridge-U4` is leeg (2026-12-19 08:28), U1–U3 bevatten alleen historie van
13/14 december 2026. Er is dus niets uitgevoerd sinds de taken zijn uitgezet.

## Wat ik nodig heb

Eén beslissing over het kanaal, plus het aanmaken van `gamebuilder/state`:

- Welk kanaal is leidend voor OPDRACHTEN en RESULTATEN: Drive (`AI-Bridge`) of
  GitHub (`coordinator/state` + `U?/werk`)? Nu is het Drive voor de slaves en
  GitHub voor mij.
- Wie integreert goedgekeurd werk in `main`: de gamebuilder of de game-reg?
- Maak `gamebuilder/state` aan met een eerste `opdracht-GBTxx.md`, zodat ik een
  formeel GBT-nummer heb en taken daaronder kan registreren.

## Voorstellen

- **A — Drive leidend, GitHub als spiegel.** Slaves en coordinator werken via
  Drive; ik schrijf OPDRACHTEN in `AI-Bridge` (of een aparte coordinator-sectie)
  en houd `coordinator/state` als leesbaar logboek bij. GitHub wordt alleen voor
  code gebruikt. Weinig wijziging nodig; werkt met de bestaande slave-prompts.
- **B — GitHub leidend.** De slave-prompts worden aangepast: zij lezen
  `coordinator/state/opdrachten/` en schrijven RESULTAAT/VRAGEN in `U?/werk`.
  Dat geeft mij een echte Stap B, maar vereist nieuwe opstartprompts voor U1–U4.
- **C — Hybride.** Drive blijft de opslag voor documenten (zoals nu); GitHub
  krijgt alleen korte status- en beslismomenten. Vereist een afspraak per
  documenttype, dus meer coördinatie.

Mijn voorkeur: **A** voor deze ronde (snelste doorgang, geen nieuwe prompts
nodig), met **B** als de bedoeling is dat GitHub de bron van waarheid wordt.

## Status

Taak staat op `geëscaleerd` in `status.md`. Ik wacht op beslissing en zet geen
vierde- of herhaalde escalatie voor dezelfde kwestie neer. Tot de beslissing
valt, behandel ik Drive als leidend kanaal en GitHub als spiegel: de OPDRACHTEN
c-0001 t/m c-0004 blijven geldig, want T001–T004 staan inhoudelijk al als
`te doen` in `AI-Bridge`.
