# OPDRACHT T001 → U1

- id: c-0001
- type: OPDRACHT
- task: T001
- to: U1
- size: middelgroot
- priority: normaal
- depends_on: []
- voor_gbt: n.v.t. — Drive-opdracht T001 uit AI-Bridge (2026-12-19); geen GBT-nummer ontvangen op gamebuilder/state

## Doel

Ontwerp de kernregels en spelerslus voor Cloud Courier.

## Context

Cloud Courier is een nieuwe, schone start: kleine single-player 2D top-down
arcadegame voor desktop. De speler bestuurt een lichte postglider tussen
zwevende eilandjes, verzamelt drie pakketjes en landt op het afleverdok.
Richtingszones met wind duwen de glider; de speler moet koers en snelheid
beheersen. Godot 4.x is een voorlopige engine-aanname. Deze ronde is alleen
planning; er is nog geen toestemming voor implementatie. De volledige opdracht
staat in Drive AI-Bridge (`1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`,
OPDRACHTEN-sectie, 2026-12-19). Lees ook PROJECTBRIEF_v0.1
(`1e9xFdMEup1U5j5Cr5blrKqnyR1L1iN-x6QUqP3NeFnk`).

## Bronnen

- AI-Bridge (hoofdbestand): `1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`
- PROJECTBRIEF_v0.1: `1e9xFdMEup1U5j5Cr5blrKqnyR1L1iN-x6QUqP3NeFnk`
- Planningmap `01_Planning`: `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`
- Eigen berichtenbestand AI-Bridge-U1: `1UF5IsJLwyuEA2H2yaR8cZWxX-8LIeoD7qxOJ20DlY-0`

## Grenzen

Alleen ontwerptekst. Geen code, art, modellen, textures, renders, downloads,
installatie of gebruik van oude projectassets (geen BEACON9, Sentient Wallpaper,
Lantern Relay of andere oude projecten). Geen extra spelmodus of scope toevoegen.
Ontwerp geen levels; dat is T002. Schrijf alleen in je eigen berichtenbestand
AI-Bridge-U1; wijzig het hoofdbestand en bestanden van andere uitvoerders niet.

## Levering

- Eén document `LR_GAMEPLAY_SPEC_v0.1.md` in `01_Planning`
  (map-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`).
- Werk uit: besturing, koers/momentum, afremmen, windzones, pakketten,
  afleverpunt, botsing/herstart, levelstatus, win/verlies en randgevallen.
  Maak een korte kernlus en markeer open keuzes.
- Schrijf daarna RESULTAAT T001 onderaan in AI-Bridge-U1 met Drive-ID, grootte,
  versie, status en map. Controleer bestandsgrootte en link.

## Acceptatiecriteria

- Regels zijn consistent met de projectbrief.
- Controls, hoofdloop, edge-cases en open punten zijn duidelijk.
- Geen code, art of assets geleverd; alleen het planningdocument.
