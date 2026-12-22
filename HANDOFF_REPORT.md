# Moby-Dick — overdrachtsrapport

**Versie:** overdracht van de huidige workspace naar de volgende sessie
**Branch:** `arena/3f7cce9c-moby-dick` (actief; blijf op deze branch)
**Base:** `677a48ece0980e8645d9ab8d36be663d8146a03b` (`main`)
**HEAD vóór de overdrachtscommit:** `604e9967602671a3dbd024de455e6db66ef4f552`
**Overdrachtscommit (reeds gepusht):** `a7e31e92fa4c02bf97542e23bc10c78dac84f8a2`
**Repository:** `metronoom82/moby-dick`
**Pushstatus:** de volledige snapshot en deze overdrachtsbestanden zijn gepusht naar `origin/arena/3f7cce9c-moby-dick`; remote en lokale HEAD kwamen direct na de push overeen. De werkboom was schoon na de commit.

**Google Drive-overdracht:** [Map](https://drive.google.com/drive/folders/1cGukWp6vPGnwfg2Z5qjun-oWmo3oztUO) · [Rapport](https://docs.google.com/document/d/1tVqF50yS_AlJBn3LPSmaRgL-Jre_zKmRF_q-di73Drc/edit?usp=drivesdk) · [Prompt](https://docs.google.com/document/d/1xzIzPSFEMLQsy9JgfL4R2T_WYtneLNagzMrN-wkPUJ8/edit?usp=drivesdk) · [Praktische lessen](https://docs.google.com/document/d/1NdcfJoz1D65G46zTDtDCM9strLa-iqqD8ioE-7AUWqY/edit?usp=drivesdk)

## 1. Samenvatting

De huidige werkboom is een brede, samengestelde ontwikkelstatus voor de Moby-Dick-game: scene-art en preproductieplannen, scene-/routewijzigingen, een whaleboat-hunt graybox en flow, Godot- en web-artviewers, test- en QA-hulpmiddelen en een art-only crew/oar/masker-reviewbatch. Dit is nadrukkelijk méér dan alleen de recent beoordeelde reviewbatch v02.

Vóór het toevoegen van deze twee overdrachtsdocumenten rapporteerde `git status` 273 gewijzigde/staged/untracked paden. De niet-getrackte bestanden samen waren circa 429 MB; de grootste afzonderlijke niet-getrackte bestanden waren circa 7,6 MB. De omvang bestaat grotendeels uit beeld-/artkandidaten, previews, bronbestanden en scene-art. De gebruiker vroeg expliciet om alles wat nu aanwezig is te pushen. Er is geen poging gedaan om de werkboom terug te brengen tot alleen whaleboatbestanden.

De volledige whaleboat-QA-wrapper is uitgevoerd: alle negen Godot-headless checks, JavaScript syntaxcontroles, alle 21 Node-tests en `git diff --check` slaagden. Dat is geautomatiseerde QA; het is geen vervanging voor handmatige browser-/gameplaycontrole. De statische reviewpagina werd eerder op poort 8080 geserveerd en de assets kregen HTTP 200; er is geen volledige geautomatiseerde browser-render/test uitgevoerd.

## 2. Overdrachtsstatus en Git

- Werk alleen op branch `arena/3f7cce9c-moby-dick`; maak of checkout geen andere branch en hernoem deze niet.
- De gebruikerstoezegging om alles te pushen is uitgevoerd voor de bestaande werkboom plus deze overdrachtsbestanden; commit `a7e31e92fa4c02bf97542e23bc10c78dac84f8a2` staat op de genoemde branch.
- Push is niet hetzelfde als PR-merge. Er is geen PR-merge of release aangevraagd.
- De werkboom bevat al bestaande gameplay-, scene-route-, collision-/graybox- en runtimegerelateerde wijzigingen. Ze worden in deze overdracht als bestaande branchinhoud gerapporteerd, niet als nieuwe toestemming om die systemen verder te wijzigen.
- Verifieer bij overname dat lokale HEAD en remote op de genoemde commit staan. Meld bij latere authenticatiefouten dat de GitHub-verbinding in Arena opnieuw gekoppeld moet worden; vraag nooit om credentials in chat.

## 3. Inhoudelijke werkgebieden

### 3.1 Boekwereld, scenes en art-preproductie

- Uitgebreide scene-art, kandidaten, bron-/normalisatiebestanden, grids en layout-overlays onder `previews/art-redesign/`.
- Herzieningen en aanvullende scènes/kandidaten voor onder meer Nantucket, New Bedford, de Chapel, Spouter Inn, de Pequod en masthead watch; scèneverzameling in `scenes.html` en `scene-gallery.css` bijgewerkt.
- Werknotities en overdrachtsdocumentatie, waaronder `ART_PREPRODUCTION_SKILL.md`, `GAME_BUILD_LEARNINGS.md` (praktische prompt-, geometrie-, MCP-/tool-, preview-, test- en handofflessen), `WHALEBOAT_REALTIME_ASSET_BRIEF.md`, `SCENE_LAYOUT_AGENT_PROMPT.md`, `WHALEBOAT_ART_PROPOSAL.md`, `WHALEBOAT_LAYOUT_MASKS.md` en `GAME_REG_HANDOFF.md`.
- Boekbronbestanden `herman-melville-moby-dick.pdf` en `.txt` zijn aanwezig als referentiemateriaal.
- Bestaande scene-route-aanpassingen en de bijbehorende regressie-/reachabilitytests zijn onderdeel van de brede werkboom; zie §4 voor de actuele testresultaten en §5 voor browsercontrole die nog handmatig kan zijn.

### 3.2 Whaleboat graybox, hunt-flow en route

- `godot/whaleboat-graybox.gd` is substantieel gewijzigd; hunt-flow en route-bridge bevatten eveneens aanpassingen.
- De branch bevat graybox/game-loop-, hunt-, AI/timing-, outcome-/telegraph-, route-integratie- en retrygerelateerde code plus de bijbehorende Godot-smoketests.
- Er zijn 2D-SVGA-prototype- en staging-redesign-scenes/scripts, onder andere `godot/whaleboat-svga-2d-prototype.*` en `godot/whaleboat-staging-redesign-preview.*`.
- `tools/whaleboat-art-viewer/` bevat onder meer een web-playtest, SVGA 2D-preview, staging-/geometry-plan-previews, GLB en materiaaltextures.
- Deze omvatten werk aan runtime/gameplay en collision contracts dat al in de werkboom staat. De recente art-only goedkeuring van de reviewbatch v02 mag niet worden gelezen als extra toestemming voor nieuwe gameplay-, collision-, route-, canon-, boot-art-, aim-bound- of runtimewijzigingen.

### 3.3 Geaccepteerde whaleboat art-only reviewbatch v02

Locatie: `previews/whaleboat-svga-rebuild/review-batch-v02/`.

- Vier actorfolders (`queequeg`, `unnamed-01`, `unnamed-02`, `unnamed-03`) met catch/drive/finish/recovery-PNG’s; vaste zichtbare hoogtes zijn respectievelijk 90, 127, 184 en 260 px. Recovery is een exacte catch-loopalias, geen aparte unieke tekening.
- `manifest.json` registreert paden, hashes, vaste hoogtes/ankers, stations, oar-side staging, maskerreferenties en scope. Side assignments blijven Queequeg stuurboord, unnamed 01 bakboord, unnamed 02 stuurboord, unnamed 03 bakboord.
- Oar-art blijft los van crew-sprites. Handcenters, pivots en sweeps zijn voorlopige visuele/planningsschattingen.
- `review/` bevat pose-, oar/hand- en maskerpreview-/composites. De losse v02 maskers zijn gunwale-, bow-stem- en thwart-kandidaten; zij zijn gebaseerd op baked RGB en screen-space envelope-polygonen. Hun grenzen zijn schattingen, geen pixel-exacte fysieke metingen of collisiondata.
- `index.html` is een statische reviewpagina met crewfasekeuze, oar/hand-fasevergelijking en maskerlagen. Het is geen runtimecontroller.
- De gebruiker heeft de pagina bekeken en gezegd dat hij er goed uitziet. Dat wordt uitsluitend vastgelegd als acceptatie van deze set als **art-only reviewbasis**. Geen finale productie-artgoedkeuring of runtime-/gameplay-/collisionautorisatie.
- De huidige stijlguard blijft gelden: volg de laatste 30 door de gebruiker geselecteerde designs, geen stijlmix, geen zombies. Verander geen vergrendelde identiteit, kostuums, stations, actorhoogtes of geometrie op basis van art-overlap.
- Gerelateerde documentatie: `previews/whaleboat-svga-rebuild/candidates/PLAN-v01.md`, `QA-v15.md`, `assets/whaleboat/ART_CANDIDATES.md` en `previews/whaleboat-svga-rebuild-layer-contract-v01.json`.

### 3.4 Overige whaleboat/artkandidaten

- `previews/whaleboat-realtime-art/`, `previews/whaleboat-staging-redesign/`, `previews/whaleboat-svga-boat-cycle/` en `previews/whaleboat-svga-rebuild/` bevatten artstudies, geometrie-/stagingreferenties, 2D/SVGA-kandidaten en reviewboards.
- `assets/whaleboat/` bevat crew, textures en kandidaatbeelden. Kandidaten en texture-bakes moeten niet automatisch als productie-assets worden behandeld.
- De animation-test-/state-art in `previews/whaleboat-svga-animation-test.html` en `previews/whaleboat-svga-states/` is aanwezig; zie bijbehorende viewer-/scene-integratie voor gebruik.

## 4. QA die daadwerkelijk is uitgevoerd

Uitgevoerd commando: `tools/run-whaleboat-qa.sh` — exitcode 0.

- 9 Godot 4.8 headless checks geslaagd: AI/timing, graybox, hunt-flow, art-preview, outcome/telegraph, route-integratie, SVGA 2D-prototype, staging-redesign en 1000-case stress.
- De AI-/timingtest rapporteerde 1000 seeded timing-trajecten; de afzonderlijke stresscheck rapporteerde 1000 cases.
- JavaScript syntaxchecks geslaagd voor playtest, SVGA-preview, stagingpreview en geometry-plan-preview scripts/config.
- `node --test tests/*.test.js`: 21/21 tests geslaagd; onder andere adventure flow, scene reachability, scene gallery, water animation, browser controls contract, 2D proportions, whaleboat route bridge en reviewbatch.
- `git diff --check` geslaagd tijdens de wrapperrun.
- De reviewbatch heeft daarnaast gerichte tests die alpha, vaste canvas-/actorhoogtes, hashes, recovery-aliases, manifestreferenties, maskerbestanden en scopeguard valideren.
- De statische reviewserver is eerder gestart op TCP-poort 8080. Een HTTP smoke-check kreeg 200 voor index/manifest, representatieve art en alle 16 crewfasebestanden.

**Niet geclaimd:** volledige browserautomatisering, volledige handmatige in-game QA of productiegoedkeuring van kandidaat-art. De browser-/gameplaychecks in bestaande overdrachtsnotities kunnen nog openstaan; zie `GAME_REG_HANDOFF.md` en de afzonderlijke projectdocumentatie. Testgroen bewijst alleen de geautomatiseerde assertions die werkelijk zijn uitgevoerd.

## 5. Scope, vaste grenzen en resterende risico’s

1. Houd art consistent met de recent geselecteerde stijl. Geen zombies; geen ultra-realistische stijlmix.
2. Behandel side assignments, pivots, sweeps en plaatsing als visuele/planningsschattingen, niet als fysiek gemeten/gameplay-/collisiondata.
3. Geen verplaatsing van vergrendelde stations op basis van visuele overlap.
4. Een geaccepteerde studie of art-only basis is niet hetzelfde als finale productie-artgoedkeuring.
5. Zonder afzonderlijke, expliciete toestemming geen nieuwe wijzigingen aan gameplay, collision, route, canon, boot-art, foreground mask, aim bounds of runtime; geen kandidaatart in runtime integreren.
6. Oars blijven gescheiden van character sprites; crew-identiteit/kostuum/hoogte/station en vergrendelde geometrie blijven behouden.
7. Voor de route-/scene-subsystemen volgt handmatige browser-/gameplaycontrole nog uit de relevante overdrachtsnotities; geen browseruitvoering claimen op basis van headless tests.
8. De werkboom bevat veel grote gegenereerde artbestanden. Ze zijn meegenomen op uitdrukkelijk verzoek om alles te pushen; vermijd extra duplicaten of scratchbestanden en controleer dat toekomstige gegenereerde bestanden echt nodig zijn voor de repository.

## 6. Aanbevolen vervolgstappen voor de volgende sessie

1. Verifieer dat lokale HEAD en `origin/arena/3f7cce9c-moby-dick` nog overeenkomen met `a7e31e92fa4c02bf97542e23bc10c78dac84f8a2`.
2. Open `GAME_REG_HANDOFF.md`, `README.md`, `WHALEBOAT_GAME_LOOP_DRAFT.md` en relevante QA-bestanden om per subsystem de resterende handmatige controle vast te stellen.
3. Voer alleen de expliciet benodigde browser-/gameplayvalidatie uit; documenteer de omgeving, exacte route, input en resultaat. Geen interactie claimen zonder die daadwerkelijk te doen.
4. Houd de whaleboat art-only batch als geaccepteerde reviewbasis, niet als productiegoedkeuring. Vraag eerst om afzonderlijke toestemming alvorens de genoemde beschermde systemen te wijzigen of kandidaten te integreren.
5. Werk alleen verder op de huidige branch. Geen PR-merge/release tenzij daar expliciet om wordt gevraagd.
