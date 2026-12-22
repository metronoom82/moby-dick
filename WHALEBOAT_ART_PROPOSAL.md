# Sloepjacht — historisch art-setvoorstel

> **Scope superseded by the latest user decision:** build the game as real-time 2D in the established SVGA-style art direction. Do not create 3D production art or take the 3D mesh/material proposal below as the current target. The old 3D preview/material bundle is retained as a technical history only; gameplay and routes are not changed by this art-direction correction. Follow `ART_PREPRODUCTION_SKILL.md` and the 2D pixel-space layout contract before new art.

**Historical status:** the older proposal recorded a 3D direction and prior style approval. Its technical suggestions are no longer authoritative for the current art target.

## 1. Richting in één zin

Een **handgeschilderde, getextureerde 3D-jacht** vanuit de stuurmanspositie: historisch maritiem en literair, met ruwe hout-, touw- en watermaterialen, leesbare silhouetten en sobere animatie. De close-sheet bepaalt de beeldverhoudingen; de Godot-camera en 3D-depth bepalen de uiteindelijke compositie. Geen primitieve grayboxlook, arcade-esthetiek, glossy moderne effecten, HUD of ondertiteling tijdens de jacht.

Dit sluit aan op `GAME_BIBLE.md` (gedempte leisteenblauwe/blauwgroene, bruine en grijze tonen; zichtbare maar beheerste pixelstructuur; geen kinderlijk/neon/arcadebeeld) en de vastgelegde 3D-camera. De 2D-schildersstijl wordt vertaald naar geschilderde materialen op leesbare, niet-primitieve 3D-vormen; geen plat 2D-achtergrondschilderij achter de interactieve jacht.

## 2. Wat het beeld moet dragen

- **Camera:** achterin bij de stuurman, ooghoogte circa 1,4 m boven de doften, horizontale FOV 95°, yaw ±75°, pitch ±30°. Geen auto-follow, headbob of fisheye.
- **Compositie:** de bootranden en doften kaderen de onderkant/zijkanten; het wateroppervlak en de horizon blijven leesbaar; walvis en spuit liggen in het zichtbare voorveld. De gekozen close-compositie is de referentie; wide blijft bewaard maar wordt niet tegelijk als tweede jachtart uitgewerkt.
- **Geen UI tijdens actie:** calls en risico’s communiceren met wereldbeeld, pose, beweging, lijnvorm en water. Geen crosshair, meter, callouttekst of ondertiteling.
- **Scope:** de jacht start na de canonieke eerste walvissighting op het dek. De masttopwacht en `pequod-first-morning` blijven ongekoppeld. Geen nieuwe verhaalbeat, bemanningsidentiteit, walvisverwerkingsfase of spelmechaniek toevoegen.

## 3. Complete voorgestelde asset-inventaris

| Pakket | Productie-assets | Hoeveelheid / varianten | Gebruik en grenzen |
|---|---|---:|---|
| **A. Zee en lucht** | Horizon/hemelomgeving; geschilderd watermateriaal; subtiele golfnormaal/roughness; near-boat golfband; beperkte foam/spray sprites of particle textures | 1 omgeving, 1 herhaalbaar watermateriaal, 2–3 kleine VFX-textures | Rustige, koele basis; geen skyline, eiland of extra schip tenzij de goedgekeurde compositie dat vraagt. De Pequod uit de sheet blijft een klein, niet-interactief achtergrondlandmark. Geen water-animatie die harpoenray of doelwit onleesbaar maakt. |
| **B. Sloep — spelerkader** | Eén getaperde, dubbel-eindige whaleboat-mesh met binnenvloer, boeg/steven, gunwales, vier doften en zichtbare houtlagen; losse oars; harpoenstand/uitrustingsbevestiging | 1 bootasset, 1 oar-paar, 1 harpoenmodel; materiaalvarianten voor nat/donker hout | De zichtbare binnenkant is prioriteit; buitenromp alleen zover die vanuit de camera zichtbaar wordt. Slijtage, naden, houtnerf en natte rand met geschilderde details. Geen decor dat aim-ray, crew-occlusie of looplijn onbedoeld verandert. De huidige graybox-afmetingen blijven aannames tot afzonderlijke maatgoedkeuring. |
| **C. Vijf zichtbare bemanningsleden** | Vijf afzonderlijke crewmodellen: Starbuck, Queequeg en drie naamloze roeiers. Ishmael blijft de onzichtbare first-person speler/camera. Eenvoudige, leesbare kleding-/silhouetvariatie; handen/armen en roeiriemen waar zichtbaar. | 5 figuren met realtime rig/animatie; posefamilies: rust, roeien, Starbuck stuurt, Queequeg werpt, brace/lijnhandeling en de voorwaardelijke headsman/harpooneer-plaatswissel na een geslaagde dart en wanneer de walvis wegtrekt. | Camera ziet vooral rug/profiel en gebaren: leesbare grote vormen, weinig gezichtdetail. Drie bemanningsleden blijven naamloos; geen canonieke identiteit of extra NPC toevoegen. Ishmael wordt niet als extra avatar getekend. |
| **D. Walvis** | Eén anatomisch samenhangend walvismodel met huidmateriaal, litteken-/kleurdetail alleen indien prompt/beeldreferentie dit bevestigt; spoutmesh/kaart los van de body | 1 model, gedeelde rig/animatie; 7 gameplaybewegingen: aanwezig/spout, turn, duik (*sound*), opkomen, harpoen-hit-reactie, tow, exhausted/ontsnappen | Silhouet moet ook op afstand en bij gedeeltelijke occlusie leesbaar blijven. Niet automatisch een witte Moby Dick maken: de route zegt hier “walvis”; een aparte witte variant pas als de canonieke identiteit is bevestigd. Geen bloedige/grafische verwonding. |
| **E. Harpoen en sleeplijn** | Harpoenmesh; eenvoudige zichtbare worp/line-start cue; dynamische rope-mesh met textuur/ruwheid; losse breukstukken | 1 harpoen; 1 lijnsysteem; 3 duidelijk verschillende lijnpresentaties | Harpoen blijft een bestaande actie, geen inventarisitem. De lijn loopt van bootanker naar walvisanker. **CUT:** korte resten aan beide ankers. **SNAPPED:** zichtbare middenbreuk. **TOWED:** de lijn blijft aangesloten en leesbaar. Andere toestanden volgen de bestaande resolver; art bepaalt geen nieuwe collision of hitbox. |
| **F. Walvis-/bootwaterreacties** | Spoutpluim; opkomst-/duikgolf; misser-splash op ray/water-snijpunt; hit-impactflits en beperkte waterspray; bootwake en lijnwatercontact | 1 herbruikbare set, getimed in de bestaande states | World-space, kort en sober; hit en miss verschillen in vorm/plaatsing, niet uitsluitend kleur. Geen grote schermvullende splash en geen effect dat camera/target afdekt. |
| **G. Leesbare telegraphs en toestandposes** | Whale-heading/turn-pose; voorafgaande waterverstoring voor surface/dive; lijnspanning via curve/doorhang/trilling; exhaustion-lean; escape-richting; crew brace/haul | 6 gedeelde cuefamilies, gekoppeld aan bestaande signals/states | **Spout, Sound, Tow, Exhausted** blijven de vier actieve calls. **Turn** wordt alleen als whale-beweging getoond, nooit als vijfde call. Strain-, line-limit-, capsize- en escape-waarschuwingen krijgen wereldbeeld/posefeedback, geen iconen of tekst. Vorm + timing dragen de cue; kleur is ondersteunend. |
| **H. Zes uitkomstbeelden** | Bestaande assets krijgen een eindpose/variant; geen zes nieuwe sets | 6 korte eindtoestanden | **Catch:** rustige exhausted-pose, zonder verwerking/deck-sleepanimatie. **Cut:** twee eindstukken. **Snapped:** middenbreuk. **Towed:** verbonden lijn blijft staan. **Capsized:** de bestaande boot-/camera-tilt met beperkte waterslag. **Escaped:** whale verdwijnt onder/achter water. Geen extra scène of verhaalbestemming per uitkomst verzinnen. |
| **I. Overgang na de jacht** | Alleen een eenvoudige wereldruimte-prompt voor terugkeer na een terminale uitkomst | 1 post-hunt prompt | Dit verschijnt pas ná de jacht, zoals nu in de integratie. Geen permanente HUD of ondertiteling tijdens actieve gameplay. Adventure-objective/routefeedback blijft buiten de jacht-scène. |

### Niet opnemen in deze art-set

- Masttopwacht- of eerste-ochtend-art, nieuwe dekachtergrond, title screen, cinematic launch/landing, extra schepen/eilanden, extra crew/NPC’s, whale-processing art, HUD/crosshair/meters, captions/subtitles of nieuwe interactables.
- Geen nieuwe call voor Turn; geen art die een onbekende promptdrempel of outcome-bestemming suggereert.
- Geen definitieve collision-/occlusionwijzigingen om een later model passend te maken. Bestaande gameplaygeometrie blijft gescheiden van de visuele modellen.

## 4. Visuele taal en technische levering

### Kleur/licht

- Basis: gedempt leisteenblauw, blauwgroen, zeegroen, houtbruin, verweerd grijs en gebroken ivoor.
- Warm amber uitsluitend als spaarzaam verhaalaccent; geen neon, hard wit emissive of gepolijst metaal.
- Overcast/maritiem licht met genoeg value-separatie tussen whale, water, line en boat. Uitkomsten en risico’s mogen niet alleen op kleurcode vertrouwen.

### Vorm/detail

- Grote, herkenbare vormen eerst; detail pas binnen het zichtveld en op gameplayrelevante randen.
- Geschilderde albedo met zichtbare maar gecontroleerde pixel/brushstructuur; matte roughness; normals alleen waar ze de houten naden, touw of water echt helpen lezen.
- Crew heeft gevarieerde silhouetten maar geen ongevraagde canonieke identiteit. Whale blijft niet-grafisch en historisch overtuigend.

### Bestandsvormen (voorstel)

- Modellen en rigs: `.blend` als bewerkbare bron, `.glb` als Godot 4.8-runtime-export.
- Textures: lossless `.png`; materials/scenes als Godot `.tres`/`.tscn`. Bronbestanden blijven naast runtime-export beschikbaar.
- Mapvoorstel: `assets/whaleboat/` met `environment/`, `boat/`, `crew/`, `whale/`, `props/`, `vfx/` en `materials/`.
- Eerste texture budgets zijn alleen startwaarden voor look-dev, geen freeze: bootatlas 512², crew atlas 256×512, whale 512×256, kleine cue-textures 128–256². Na Godot-rendercheck verhogen/verlagen op basis van schermdekking en leesbaarheid.
- Geen verandering aan projectviewport, 95°-FOV-camera of bestaande route-/gameplaycontracten zonder expliciete review.

### Huidige productievoortgang

- 1024×1024 albedo-bronnen: water, verweerd eikenhout, henneptouw, generieke walvishuid, woljas en nu ook smeedijzer voor de harpoenkop. Gepaletteerde, nearest-filter 256×256 runtimeversies staan onder `assets/whaleboat/textures/runtime/`; de transparante spout-sprite is 360×640.
- In de aparte look-devscene is de sloep nu voorzien van doorlopende low-poly huidpanelen met eikenhouttexture; de bestaande vloer/doften/rails en alle gameplay-collision blijven behouden. De standaard graybox gebruikt de oorspronkelijke blockout-zijpanelen.
- De actuele staging heeft vijf zichtbare figuren: Starbuck, Queequeg en drie naamloze roeiers; Ishmael blijft de camera. De aparte art-look-devscene bouwt nu vijf tijdelijke `Skeleton3D`-rigs met bot-bevestigde meshsegmenten; W/S animeert roeiers en de worpcue animeert Queequegs arm. Dit zijn rig-blockouts, geen afgewerkte of skin-weighted productiemodellen. Vier roeispanen volgen de bestaande roei-input. De scène bevat ook het bestaande gestouwde harpoenprop, de visuele worp die de gameplay-aim-ray niet vervangt, en wake-strips die op de bestaande sloepsnelheid reageren.
- De spermwhale-lookdevvorm kreeg zichtbare pectoral fins, tail-flukes en kleine ogen. Die fins/flukes bewegen subtiel; de AI/outcome-logica en hitbox zijn niet aangepast. De Spout- en bestaande watertelegraphs tonen een alpha-billboard, pulserende water-ring en lichte drift; de impact-splash gebruikt in look-dev een ringvormige torus plus bestaande spraydeeltjes. De rope-lookdev gebruikt ronde cilindermeshes voor tow/cut/snap-lijnpresentaties.
- De art-preview blijft apart van de route. `tests/godot-whaleboat-art-preview-smoke.gd` controleert vijf tijdelijke Skeleton3D-crew rigs, W/S-botanimatie, Queequegs worparm, roeispanen/harpoen, VFX-visibility/reset en art-only meshkeuzes; graybox/gameplay/route/outcome/stress-smokes bevestigen dat collision en gameplaycontracten behouden blijven.
- Omdat deze sandbox geen displayserver heeft, exporteert `tools/export-whaleboat-art-preview.gd` de echte Godot-meshes/materialen naar een GLB en toont `tools/whaleboat-art-viewer/` die interactief met browser-WebGL. De user hoeft Godot hiervoor niet lokaal te installeren. De viewer vervangt geen Godot-render: zij gebruikt andere belichting/cameracode en eenvoudige browseranimaties.
- **Nog open vóór we dit volledige productie-art kunnen noemen:** visuele beoordeling van de browserpreview en uiteindelijk de echte Godot-camera/renderpipeline, toetsing van de close-layout en crew-occlusie in de 95°-camera, uitwerken van herbruikbare Blender/GLB-bronmodellen en rigged posecycli, plus iteratieve vorm-/textuurpolish na visuele feedback. De huidige scène is een veel vollediger runtime-lookdevpakket, maar nog geen definitief art-approval.

## 5. Productievolgorde en reviewpoorten

1. **Look-dev (één kleine reviewbatch):** materiaaltests voor water, verweerd sloophout, rope en whale-huid; plus één crew-silhouet en één whale-silhouet in de huidige camera. Dit valideert stijl/schaal voordat de volledige set wordt gemaakt.
2. **Boot + omgeving:** vervang grayboxmaterialen/model één categorie tegelijk; controleer close-compositie, horizon, depth-buffer en bestaande collision/interaction tests.
3. **Crew + oars + harpoen/line:** voeg posevarianten toe; controleer selectie, brace, harpoon-hit/miss en occlusie zonder nieuwe spelregels.
4. **Whale + water/VFX:** implementeer states één voor één op de bestaande AI-events; controleer alle vier calls en telegraphs, inclusief de herhaalde harpoon windows.
5. **Outcome pass:** maak zes terminale eindbeelden op de bestaande resolver; verifieer dat CUT en SNAPPED visueel niet te verwarren zijn en TOWED de lijn behoudt.
6. **Godot-integratie-QA:** echte Godot 4.8 sceneweergave, verschillende aspect-/kijkhoeken binnen de bestaande camera-clamps, frame- en occlusiecontrole, plus herhaling van route-, gameplay-, outcome- en stress-tests. Headless tests alleen zijn geen art- of visuele goedkeuring.
7. **Eindgoedkeuring:** gebruiker bekijkt de art in de Godot-preview. Pas na akkoord wordt de productie-art als gekozen set beschouwd; wijzigingen aan art mogen niet stilzwijgend layout/masks of gameplayregels verschuiven.

## 6. Coördinaten en open beslispunten vóór productie

- De gekozen close-sheet is **1376×768** met 16 px minor / 64 px major grid; het bestaande Godot-projectvenster is **1365×768**. Behoud bronbeeld en goedgekeurde map ongewijzigd. Vóór model-/camera-landmarks definitief worden, leg expliciet de projectie/mapping tussen deze twee breedtes vast; niet stilzwijgend resamplen of de Godot-viewport aanpassen.
- De horizon op circa y=295 ±4 px is gerasterd; whale-/spout-/boot-/harpoon-/tow-bounds zijn visuele schattingen. Ze zijn goedgekeurd als layoutreferentie, niet als definitieve 3D-maatvoering, hitbox of pixelpolygon.
- De huidige 1 unit ≈ 1 m, hull-maat, crew-posities en whale-afstand blijven graybox-aannames. De art moet ze eerst zichtbaar toetsen; een maatwijziging vraagt aparte review omdat ze camera, collision en raytest kan beïnvloeden.
- Nog te bevestigen via bron/masterprompt vóór character/whale-detail: of de eerste whale een generieke sperm whale of expliciet Moby Dick is; welke crew-identiteiten/uitrusting canoniek zijn; of de line/harpoon zichtbaar aan het dier blijft bij elke outcome. Bij gebrek aan bronbevestiging wordt de art neutraal en niet-identificerend gehouden.
- Audio/calls vallen buiten visuele art-productie en blijven een apart werkpakket; voeg geen call-tekst of subtitle toe.

## Besluit gevraagd voor de volgende stap

**Look-devbatch 1-preview:** `previews/whaleboat-lookdev-batch-1.png` toont de voorgestelde close-samenstelling met water, sloophout, touw, een neutrale donkere walvis en één naamloos crew-silhouet. Dit is een AI-conceptillustratie, geen Godot-camera-render. De eerste textures zijn nu runtime-assets en worden alleen in `godot/whaleboat-art-preview.tscn` toegepast; de gewone graybox en route blijven onaangeraakt. De preview en textures bevriezen geen layout, maatvoering of modeldetails.
