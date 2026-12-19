# OPDRACHT T004 → U4

- id: c-0004
- type: OPDRACHT
- task: T004
- to: U4
- size: middelgroot
- priority: normaal
- depends_on: []
- voor_gbt: n.v.t. — Drive-opdracht T004 uit AI-Bridge (2026-12-19); geen GBT-nummer ontvangen op gamebuilder/state

## Doel

Ontwerp de technische architectuur op hoog niveau en een QA-testplan voor Cloud Courier.

## Context

Cloud Courier is een nieuwe, schone start: kleine single-player 2D top-down
arcadegame voor desktop. Godot 4.x is een voorlopige engine-aanname. Deze ronde
is alleen planning; er is nog geen toestemming voor implementatie. De volledige
opdracht staat in Drive AI-Bridge (`1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`,
OPDRACHTEN-sectie, 2026-12-19). Lees ook PROJECTBRIEF_v0.1
(`1e9xFdMEup1U5j5Cr5blrKqnyR1L1iN-x6QUqP3NeFnk`).

## Bronnen

- AI-Bridge (hoofdbestand): `1AdZq6pCnDHeKDvTsJMENahyutWj24Du5p3sZ4P6oZFQ`
- PROJECTBRIEF_v0.1: `1e9xFdMEup1U5j5Cr5blrKqnyR1L1iN-x6QUqP3NeFnk`
- Planningmap `01_Planning`: `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`
- Eigen berichtenbestand AI-Bridge-U4: `1vyd9wCvKP47-VyS5is9OkHhkp5KBjGyrjKFlsek9HHo`

## Grenzen

Geen code, installatie, downloads, prototype, assets, renders of wijzigingen aan
andere projecten. Houd het op ontwerpniveau; geen uitvoerbare code en geen
pseudo-code die als implementatie geldt. Geen oude projectbestanden gebruiken.
Schrijf alleen in je eigen berichtenbestand AI-Bridge-U4; wijzig het hoofdbestand
en bestanden van andere uitvoerders niet.

## Levering

- Eén document `LR_TECH_QA_v0.1.md` in `01_Planning`
  (map-ID `1vdqroaI7UBGzIWRSY_89x18vUWB7LKvo`).
- Werk uit: voorgestelde scene-/node-structuur, dataformat voor levels,
  spelerbeweging/momentum, windzones, pakketstatus, afleverpunt, herstart en
  levelovergang. Voeg een testmatrix toe voor besturing, wind, pickups,
  botsingen, herstart en aflevering. Beschrijf risico's en open technische vragen.
- Schrijf daarna RESULTAAT T004 onderaan in AI-Bridge-U4 met Drive-ID, grootte,
  versie, status en map. Controleer bestandsgrootte en link.

## Acceptatiecriteria

- Architectuur blijft op ontwerpniveau; geen uitvoerbare code geleverd.
- Testmatrix dekt de kernloop (sturen, afremmen, wind, pickups, botsing/herstart,
  afleveren, levelovergang).
- Aannames en risico's zijn expliciet.
