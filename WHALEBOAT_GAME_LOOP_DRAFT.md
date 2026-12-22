# Sloepjacht — game-loop draft

> **Current visual/game target (latest user decision):** real-time 2D gameplay in the established SVGA-style art direction, not 3D. The 3D-graybox notes below describe legacy/prototype behavior and assumed world units only; they are not authority for production art or the target presentation. Preserve the existing hunt behavior and routes while rebuilding visual assets in the 2D pipeline. Follow `ART_PREPRODUCTION_SKILL.md` before generating art.

**Historical status:** the standalone Godot graybox contains the autonomous whale loop, six conditional outcomes, hit/miss cues, Q-cut remnants, and E-brace feedback. Layout/mask contract and smoke tests were updated; the close/first-person pre-art grid and visual mask bounds were approved and frozen as a reference. These did not approve production art or final physical/3D dimensions. Timers/thresholds remain graybox tuning defaults, not final balance.

## Bron en interpretatie

1. De gebruiker heeft de definitieve `MOBYDICK_MASTER.md`-overdracht in de chat aangeleverd; die is de leidende bron. De originele tekst was tijdens de eerdere repo-/Drive-controle niet vindbaar. De projectrelevante camera-, besturings- en scopegegevens zijn hieronder duurzaam vastgelegd.
2. De MCP-secties in die overdracht zijn een longlist, nadrukkelijk geen installatieopdracht. Geen MCP installeren of configureren zonder aparte, expliciete toestemming.
3. De repo-kopie van `ACT_II_GAMEPLAY_MECHANICS.md` is een oudere brainstorm en mag niet worden gebruikt waar die botst met de masterprompt of expliciete gebruikerscorrecties.
4. De meegeleverde roman is referentie voor whaling-context, geen vervanging voor de goedgekeurde besturing of spelregels. De lokale tekstkopie heeft verschoven/afwijkende hoofdstuknummering; verwijs daarom naar hoofdstuktitels.
5. In **“Stubb Kills a Whale”** staat de walvis eerst te spuiten, draait hij weg, duikt (*sounds*), komt weer boven, wordt geharpoeneerd, sleept de sloep aan de lijn mee en vertraagt uiteindelijk. **“Stubb’s Supper”** beschrijft het latere slepen van de dode walvis naar het schip. Het zijn twee verschillende betekenissen van slepen.
6. Volg de promptstaatmachine; houd de eerder expliciet vastgelegde vier actieve roepen **Spout, Sound, Tow, Exhausted** aan. **Turn** is walvisgedrag/reactie en geen vijfde actieve roep.

## Kernlus

eerste walvissighting op het Pequod-dek → sloep te water → waarnemen → benaderen → harpoenpoging → lijnfase → afloop → terugkeer naar dekcheckpoint of retry

| Fase | Spelgebeurtenis | Spelersrol en feedback | Uitgang |
|---|---|---|---|
| 0. Handoff | Na de eerste walvissighting op het Pequod-dek bevestigt de speler de dialoog en stapt de sloepjacht in. | De canonieke zeebrug blijft in de bestaande Act I-route; alleen het routecheckpoint gaat de aparte Godot 3D-scène in. De losse masttopwacht blijft ongekoppeld. | Harde overgang naar de sloep-proef. |
| 1. Te water | De sloep en de toegewezen crew gaan de jacht in. | Volg de besturing en crewrollen uit de masterprompt; geen extra voorbereidingsminigame toevoegen. | Naar nadering. |
| 2. Spout / waarneming | Een leesbare walvismelding of spout-telegraph verschijnt. | De speler bestuurt en observeert volgens de goedgekeurde inputmapping; geen zichtbare HUD-meter of ondertiteling. | Bij bevestigde jacht: nadering. Een gemiste cue mag de hoofdroute niet onverklaarbaar blokkeren; volg de vastgelegde retry-/failregel. |
| 3. Turn / nadering | De walvis verandert koers vóór de harpoenworp. | Turn is walvisgedrag, geen vijfde actieve roep. De speler houdt positie en richt volgens de masterprompt. | Naar Sound of, als het doel uit bereik raakt volgens de goedgekeurde regel, ontsnapping. |
| 4. Sound / duik | De walvis duikt en verdwijnt tijdelijk onder water. | “Sound” betekent hier het walvisgedrag *sounding* (duiken), niet een audio-effect. Telegraphed verloop; geen verborgen timer zonder waarneembare aanwijzing. | Na het opkomen naar de harpoenmogelijkheid; bij verlies van de kans alleen de gespecificeerde ontsnappings-/retry-uitkomst. |
| 5. Harpoenpoging | De speler probeert de walvis te harpoeneren met de goedgekeurde muisbesturing. | Alleen geldig in het juiste venster en binnen de spelregels uit de masterprompt. Een misser geeft leesbare feedback; aantal pogingen niet zelf invullen. | Treffer → Tow; misser → opnieuw proberen of ontsnapping volgens de vastgelegde limiet/conditie. |
| 6. Tow / lijn loopt | Na een treffer trekt de walvis de sloep mee. | Contextueel lijnbeheer volgens de masterprompt; telegraphs tonen gevaar en handelingsvenster. Geen nieuwe meters of acties verzinnen. | Bij de gespecificeerde lijn-/walvisconditie naar Exhausted; lijnverlies kan de gespecificeerde ontsnapping of mislukking geven. |
| 7. Exhausted / resolutie | De walvis verliest vaart of de beslissende toestand is bereikt. | Geef de speler een waarneembaar teken en voer alleen de finale handeling uit die in de masterprompt staat. Geen extra lance-, verwerkings- of sleepronde toevoegen tenzij die daar expliciet staat. | Succesvolle vangst, ontsnapping of falen. |
| 8. Uitkomst | De jacht eindigt. | Schrijf alleen de goedgekeurde adventure-/save-uitkomst weg. | Terugkeer naar de afgesproken adventurebestemming of retry/load. |

## Eindes en retry

De drie afgesproken uitkomstcategorieën zijn:

- **Geslaagde vangst** — de jacht bereikt de succesvoorwaarde uit de masterprompt.
- **Ontsnapping** — de walvis ontkomt volgens de expliciete toestand/limiet uit de masterprompt.
- **Falen** — de sloep of bemanning bereikt de expliciete failconditie uit de masterprompt.

De precieze drempels, het aantal harpoenpogingen, het moment van lijnverlies, de retry-reset en de terugkeerbestemming worden niet in dit document verzonnen. Voor de implementatie moeten deze als regels uit de goedgekeurde specificatie traceerbaar zijn. Een retry reset tijdelijke jachttoestanden; persistente adventureflags veranderen alleen waar de specificatie dat zegt.

## Scopegrenzen

### Vastgelegde masterprompt-details

- Doel: Godot 4.8, pc; Chrome is alleen preview/test. De adventure blijft point-and-click; de jacht is een afzonderlijk real-time first-person action-setpiece.
- Camera: first-person in de achterste stuurzone, direct achter Starbuck zoals user-approved; kijk over Starbuck en de overige bemanning naar de boeg. Ooghoogte circa **1,4 m boven de doften**; horizontale FOV **95°**; muis-yaw **±75°**, pitch **±30°**; geen automatische walvis-tracking, headbob of fisheye.
- Bootkoers draait met A/D over 360° en de camera volgt de bootkoers. Muis-look blijft onafhankelijk binnen de yaw-limiet.
- Voor de harpoenstoot: W roeien/versnellen, S remmen/achteruit. Na de stoot schakelt W/S contextueel naar lijn inhalen/vieren. RMB spant, LMB stoot alleen met RMB ingedrukt, Q kapt de lijn, E houdt doorzetten in. Crew 1/2, MMB-verrekijker, Esc-pauze en H-help zijn eveneens in de masterprompt gedefinieerd.
- Geen HUD of ondertiteling tijdens de jacht; feedback via wereldbeeld, lijn, boot, walvis, crew en audio.
- De prompt beschrijft telegraphs, meters en concrete voorlopige drempels. Behandel die als **startwaarden voor tunen**, niet als gemeten of definitieve waarden.

- Behoud de goedgekeurde besturing; voeg geen acties, meters, personages, voorbereidingsminigame of verhaalbeats toe die niet in de masterprompt staan.
- De vier actieve roepen/signalen blijven **Spout, Sound, Tow en Exhausted**. Turn blijft een gedragsreactie, geen vijfde roep.
- Crew, audio/roepen, pauze, hulp en verrekijker blijven binnen de goedgekeurde scope; ze mogen de kernlus niet onleesbaar maken.
- Geen HUD, ondertiteling, nieuwe personages, puzzels, verhaallijnen of systemen.
- Geen productie-art voor de graybox. Gebruik tijdelijke, eenvoudige vormen en testtelegraphs.
- De bestaande browser-adventure blijft intact; de sloep-proef is een afzonderlijke scene/feature in het bestaande, met Godot 4.8 gevalideerde project (`project.godot`). De enginekeuze en verificatie staan in [`GODOT_ENGINE_DECISION.md`](GODOT_ENGINE_DECISION.md).

## Spelersagency en bemanningsrollen — user-approved

De speler bestuurt Ishmael vanuit de first-person stern-camera, maar de bediening is een gameplayabstractie van zijn intentie en keuze — geen claim dat Ishmael canoniek de headsman is of zelf iedere fysieke taak uitvoert. De bemanning voert de passende handelingen uit: in de boekbeschreven uitzetfase stuurt de headsman tijdelijk achterin en roeit de harpoeneer aan de voorste riem; na een succesvolle dart en wanneer de walvis wegtrekt wisselen headsman en harpoeneer van plaats, zoals beschreven in hoofdstuk “The Dart”. Starbuck blijft de headsman van Ishmaels boot en Queequeg zijn harpoeneer; de overige drie bemanningsleden blijven naamloos zolang de roman ze niet aan deze boot toewijst. Dit voegt geen acties of gameplayregels toe: de bestaande spelerinputs blijven de intentie besturen, terwijl de beoogde animatie en staging de crew de fysieke taak laten uitvoeren. **Tijdelijke demo-runtime:** `WhaleboatHuntFlow` registreert de boekondersteunde logische stations en wisselt ze alleen na een bevestigde treffer bij overgang naar Tow; een misser wisselt niets en retry zet de beginsituatie terug. De graybox toont nu vijf figuren: Starbuck stuurt, vier bemanningsleden roeien, en Queequeg voert de worp visueel uit terwijl de speler-ray de gameplay-aim blijft bepalen. De hoofdswap na een treffer wordt als tijdelijke demo-oversteek geanimeerd. Alle demo-ankers zijn in code en metadata expliciet **AANGENOMEN**; niet gemeten, niet voor productie goedgekeurd.

**Stagingbesluit (user-approved):** Ishmaels first-personcamera staat direct achter Starbuck aan de achterste stuurpositie; Starbuck is van achteren zichtbaar en de overige vier bemanningsleden zitten vóór hem. Ishmael zelf blijft buiten beeld. Dit houdt de boekbeschreven tijdelijke stern-stuurrol intact en plaatst Ishmael als spelersperspectief achter Starbuck. De close referentie bevat geen crew; de definitieve pixel-/world-space-ankers blijven OPEN. Alleen voor de tijdelijke demo zijn nu expliciet **AANGENOMEN** graybox-ankers aangemaakt en gemarkeerd; ze zijn niet afgeleid uit het bevroren beeld en niet productie-goedgekeurd. De headsman/harpoeneer-plaatswissel hoort pas bij de latere post-dartfase.

## Graybox v0 — huidige voortgang

De scene is een los te openen 3D-graybox; `project.godot` houdt de adventure als main scene. Open/run `res://godot/whaleboat-graybox.tscn` rechtstreeks. De camera staat aan de stuurmanszijde achterin, gebruikt de prompt-FOV van 95° horizontaal, yaw-clamp ±75°, pitch-clamp ±30°, en laat A/D de boot draaien. Een eenvoudige zee, sloepcontour, vijf tijdelijke demofiguren (Starbuck achterin en vier voor hem; drie van de vier voorste blijven anoniem), vier bewegende roeiriemen, een Starbuck-stuurriem en één walvis/spout-placeholder maken de zichtlijn en crewhandelingen beoordeelbaar. De tijdelijke anchors zijn **AANGENOMEN** en niet gemeten. `HuntFlow` bevat de event-driven fasevolgorde, invoerroutering en autonome timer-AI: Spout wacht 6 s voor Turn; 2 s later volgt Sound; na 5 s onder water verschijnt 1,25 s vóór bovenkomen de surface-waarschuwing; de harpoon window duurt 7 s en toont 1,25 s vooraf een dive-waarschuwing; een gemiste window keert terug naar Sound zonder verzonnen instant-fail of poginglimiet. Na een treffer trekt de walvis de boot mee en neemt de snelheid over 24 s geleidelijk af; 4 s vóór Exhausted verschijnt een posecue. Alle tijden/snelheden zijn instelbare graybox-startwaarden, geen definitieve balans. Turn blijft gedrag, de overige vier signalen zijn de calls. De cue-feedback zit in de wereld, zonder HUD of ondertiteling.

**Aannames, nadrukkelijk niet gemeten of door de prompt voorgeschreven:** 1 Godot-unit ≈ 1 m; bootlengte 8,5 m; breedte 1,5 m; doftreferentie y=0,6 m; camera z=3,15 m; walvis op 24 m; bemanningsposities; muisgevoeligheid en 65°/s grijze draaisnelheid. Alleen de camera-ooghoogte van 1,4 m boven de doften, FOV en kijklimieten komen uit de prompt. De aannames bestaan uitsluitend om het blockout te kunnen draaien en moeten tijdens layoutreview worden vervangen/bevestigd. Ze zijn geen maatvoering voor productie-art.

De scene bevat **voorlopige** `StaticBody3D`-collision shapes op de sloep en een geïsoleerd `Area3D`-aimmasker voor de walvis. Opaque 3D-geometry gebruikt depth-buffer-occlusion; er is geen los 2D-occlusionmasker. De maten en aim-box zijn nog niet definitief. `godot/whaleboat-hunt-flow.gd` bevat de state scaffold en routeert de afgesproken controls: W/S contextueel, RMB brace, LMB harpoon, Q cut, E hold, crew 1/2, MMB verrekijker, Esc pause en H help. RMB+LMB voert nu een center-camera-ray uit over de gescheiden collision-/aimlagen; hit/miss is daardoor echt geometrisch. Alle zes uitkomsten (CATCH, CUT, SNAPPED, TOWED, CAPSIZED, ESCAPED) hebben nu conditionele graybox-triggers: CATCH volgt na de Exhausted-cue; Q kapt en toont twee endpoint-resten; E verlaagt lijnspanning en laat de crew zichtbaar bracen; opgebouwde lijnspanning kan SNAPPED veroorzaken; de cap op uitgevierde lijn geeft TOWED; een scherpe koerswijziging onder hoge, ongebreidelde spanning geeft CAPSIZED; afstandsverlies geeft ESCAPED. De uitkomstpoort handhaaft fasecompatibiliteit en weigert onbekende codes. Waarden zijn instelbare tuningdefaults, geen geciteerde masterpromptdrempels. Terminale feedback ruimt de lijn op of toont de passende gebroken/blijvende lijn. W/S drijft de boot tijdens Approach en haalt/viert lijn tijdens Tow; het Tow-model houdt uitgevierde lijnlengte bij en trekt de boot binnen die constraint. De huidige versnelling (1,5 m/s²), voorwaartse topsnelheid (2,5 m/s), achterwaartse limiet (0,8 m/s), afremming (1,0 m/s²) en lijnsnelheid (1,0 m/s) zijn lokaal gekozen testdefaults in `godot/whaleboat-graybox.gd`; het zijn geen geciteerde masterpromptwaarden en geen productie-/historische maten. De autonome AI/timing en zichtbare waarschuwingen zijn nu aangesloten; audio en prompt-exacte snap/tow/capsize/escape-condities blijven afzonderlijke vervolgvalidatie. `tests/godot-whaleboat-graybox-smoke.gd` test camera en masks; `tests/godot-whaleboat-hunt-flow-smoke.gd` test fases, calls, hit/miss-ray, cut/catch, feedback en retry-reset; `tests/godot-whaleboat-ai-timing-smoke.gd` controleert timergrenzen, zichtbare telegraphs, herhaalde kansen, Tow-vertraging en pauzeren, plus 1000 seeded AI-timingtrajecten; `tests/godot-whaleboat-outcome-smoke.gd` controleert één route voor elk van de zes uitkomsten én de pre-snap-, pre-tow-, pre-capsize- en pre-escape-wereldcues; `tests/godot-whaleboat-1000-cases.gd` voert daarnaast 1000 deterministische stresscases uit over beweging, Tow-constraint, uitkomsten en resets. De losse masttopwacht blijft bewust ongekoppeld. De canonieke Godot-route draagt na de eerste walvissighting alleen het routecheckpoint over aan de zelfstandige 3D-scène en herstelt het dekcheckpoint na een terminale uitkomst; de retry is een aparte hotspot. Zie [`WHALEBOAT_LAYOUT_MASKS.md`](WHALEBOAT_LAYOUT_MASKS.md) voor de layout/mask-audit.

## QA-run vóór art — 2026-12-19

- Godot 4.8 headless: routehandoff/return/retry, main-runtime, graybox-layout, HuntFlow/playable interactions, AI timing, outcome/telegraph cues en 1000-case gameplay stressrun zijn uitgevoerd en geslaagd.
- De AI timingtest bevat 1000 seeded trajecten; de aparte stressrun bevat 1000 seeded gameplayscenario’s.
- `node --test tests/*.test.js`: 14 subtests geslaagd, 0 gefaald, inclusief drie contracttests voor de goedgekeurde pixelgrid, bounds, scopegrenzen en no-HUD-regel; `git diff --check` schoon. De aanvullende Godot-integratiesmoke controleert route → jacht → checkpoint → retry.
- Dit is logica-/ray-/state-validatie, geen volledige visuele Godot-speeltest. De browserpreview is een proxy, geen Godot-runtime. De close-compositie, rasterreferentie en geschatte visuele mask-bounds zijn nu op basis van een review goedgekeurd en bevroren; dit valideert niet de exacte Godot-rendering, hitboxen, definitieve maten of gameplaybalans.

## Pixelmaatvoering, collision en occlusion vóór art

- Het doelplatform is pc en het doel is 1080p-klasse, maar de prompt legt geen exacte Godot-base-viewport vast; bepaal en noteer die na graybox-review. De bewaarde sloepconcepten zijn elk **1376 × 768 px**, terwijl de bestaande browser-adventure **1365 × 768 px** gebruikt. Dit zijn verschillende coordinate contracts: wijzig/resample die niet stilzwijgend. De close-compositie is gekozen en de pre-art layoutreferentie is bevroren; de wide-compositie blijft behouden. Er is geen productie-art goedgekeurd.
- De pre-art pixel-grid/layout sheet en eerste landmarks zijn gemaakt en goedgekeurd voor de close-compositie. Verdere productievoorbereiding moet de goedgekeurde bronpixels, camera-/horizonlijn, bootrand, crew-ankers, interactiepunten, harpoenbaan, lijngebied en whale-/spout-zones respecteren; wijzig ze niet stilzwijgend.
- Houd drie kaarten gescheiden: **collision** (alleen fysiek blokkerende of bereikbare vormen), **occlusion** (welke voorgrondonderdelen vóór speler/props/line renderen) en **interaction masks** (aim-, harpoon- en line targets). Een occlusionvorm mag een interactie niet onbedoeld blokkeren.
- Bereken de kaart vanuit de vastgelegde graybox/layout, niet achteraf uit gegenereerde pixels. Na generatie controleren we de art tegen de bevroren kaart; bij afwijking wordt de art aangepast of opnieuw gegenereerd, niet de goedgekeurde collisiongeometrie stilzwijgend verlegd.
- **Huidige status:** close / first-person is de goedgekeurde pre-art compositie. De raster-sheet en geschatte visuele bounds in de map zijn bevroren als layoutreferentie; er worden geen nep-precieze 3D-hitbox- of collisionpolygoncoördinaten geclaimd. Productie-art blijft geblokkeerd tot afzonderlijk akkoord.

## Graybox-acceptatiecriteria vóór art

1. Graybox blijft los te openen om camera/layout te beoordelen. In Godot start de canonieke route hem na de eerste walvissighting; de masttopwacht en de eerste ochtend blijven ongekoppeld.
2. Speler kan de sloep met de goedgekeurde besturing beheersen; muis-, bootturn- en harpoeninputs doen in elke fase alleen de bedoelde actie.
3. De vier actieve signals—Spout, Sound, Tow en Exhausted—zijn via afgesproken wereldfeedback/audio te herkennen; Turn blijft een whale-state/gedragsreactie, geen extra call. Geen HUD-meters of ondertiteling.
4. Harpoeneren is alleen op de bedoelde momenten mogelijk; treffer en misser geven verschillende, leesbare vervolgtoestanden.
5. Een treffer start lijnbeheer; de speler kan de relevante lijnactie uitvoeren en de Tow-fase eindigt uitsluitend op een gespecificeerde conditie.
6. De goedgekeurde uitkomsten (catch, cut, snapped, towed, capsized, escaped) zijn bereikbaar via hun vastgelegde regels; geen verborgen of onvermijdelijke instant-fail en geen vastlopende hoofdroute.
7. Retry en load herstellen de tijdelijke jachtstaat correct en bewaren alleen de persistente flags die de specificatie voorschrijft.
8. Pauze/hulp/verrekijker kunnen worden gebruikt zonder jachtstaat onbedoeld te veranderen.
9. De volledige graybox-lus is herhaalbaar en testbaar zonder productie-art; route-/state-tests controleren start, toestandovergangen, uitkomsten en reset.
10. Pas na een speeltest en akkoord op de loop wordt een art-brief gemaakt en productie-art gegenereerd.

## Open punten vóór definitieve productie-art

- De masterprompt levert startwaarden, maar gameplay-/telegraph-tuning moet in een echte speeltest worden gevalideerd; de PC-doelprestatie is niet gemeten. De flow gebruikt expliciet gelabelde, instelbare graybox-timing- en outcome-defaults en koppelt faseverloop aan wereldcues; speeltestvalidatie van hun duur en drempels blijft nodig.
- De Godot-handoff en terugkeer naar hetzelfde dekcheckpoint zijn geïmplementeerd en getest. De zes uitkomsten blijven als afzonderlijke flags/codes beschikbaar; definitieve verhaalbestemmingen per uitkomst en herstel na app-herstart tijdens een actieve jacht zijn nog niet vastgelegd. De masttopwacht blijft buiten de canonieke route; de 3D-jacht kan daarnaast standalone gestart worden.
- De masterprompt noemt vier actieve calls (Spout, Sound, Tow, Exhausted), maar op andere plekken spreekt hij over audio/crew bij elke state. Behoud de expliciete gebruikerscorrectie: Turn is walvisgedrag, geen vijfde actieve call; voeg geen Turn-call toe.
- De close pre-art layoutreferentie is bevroren, maar de huidige 8,5 m × 1,5 m hull, bemanningsplaatsen, walvisafstand en bedieningstuning blijven gelabelde graybox-aannames; de goedkeuring zet ze niet om in definitieve productie-/historische maten.
