# Praktische lessen uit de Moby-Dick-gamebouw

Deze lijst vat de herbruikbare werkwijzen samen die in de huidige scene-, route-, whaleboat-, art-, preview- en handoffwerkzaamheden het meeste tijd en onzekerheid bespaarden. Het is projectgeheugen in een bestand, geen permanente training of garantie dat een volgende AI het zonder dit document weet.

## De kortste versie: wat bouwde het makkelijkst?

1. **Beperk eerst de taak.** Leg vast wat wel en niet verandert, welke bestanden leidend zijn, waar de uitkomst komt en hoe we weten dat hij klaar is.
2. **Leg de meettool uit én meet vóór art.** Noem in de prompt waar de tool in de repo staat, wat hij doet, hoe je hem veilig start en wat de uitvoer betekent; leg daarna camera, canvas, coördinaten, ankers en stations vast. Behandel onzekere waarden expliciet als aannames.
3. **Scheid verantwoordelijkheden.** Zichtbare contour, collision, interactie, occlusie, diepte en gameplay zijn verschillende contracten. Houd ze in aparte data/laagjes.
4. **Werk incrementeel en toon een preview vroeg.** Maak een kleine, statische of geïsoleerde proef vóór je een groot systeem integreert.
5. **Maak elke beslissing overdraagbaar.** Zet vaste keuzes, herkomst, bestandslocaties, scope en teststatus in de repo; vertrouw niet op chatgeheugen.
6. **Test de juiste laag.** Unit-/smoketest bewijst codecontracten; HTTP-check bewijst dat een server bestanden serveert; geen van beide bewijst dat een mens de browser/game visueel heeft goedgekeurd.

---

## 1. Scope en prompts: het meeste gemak begint vóór het typen

### Wat effectief bleek

Een prompt werkte het best als een uitvoerbare mini-specificatie, met duidelijke onderdelen:

- **Doel en rol:** wat moet de agent precies opleveren?
- **Bronnen met autoriteit:** welke scène-JSON, bestaande art, prompt of goedgekeurde overlay is leidend?
- **Vaste randvoorwaarden:** canvas, camera, stijl, identiteit, route, stations en onveranderlijke systemen.
- **Aannames en uitsluitingen:** wat mag niet worden verzonnen of gewijzigd?
- **Deliverables:** exacte paden en bestandsnamen, inclusief manifest/QA wanneer relevant.
- **Toolinstructie:** waar de meet-/layouttool staat, hoe die werkt, welke opdracht/GUI je gebruikt, welke inputs en outputs verwacht worden, of er wordt geschreven, hoe je eerst een dry-run/preview doet en welke beperkingen gelden.
- **Acceptatie:** concrete meetpunten, tests, HTTP-paden of visuele review.
- **Stopcondities:** wat moet eerst worden opgehelderd en wanneer moet de agent stoppen?

Een korte, harde scope is nuttiger dan een lange algemene wens. Bijvoorbeeld: “Maak alleen een geïsoleerde art-preview in `previews/`; gebruik de vastgelegde canvas en bestaande kandidaat; wijzig geen gameplay, collision, route, canon of runtime; meld aannames; voer de gerichte test uit.”

### Promptregels die fouten voorkwamen

- Noem bronbeelden **per rol**: compositie, stijl, identiteit of maatbron. Eén afbeelding mag niet onbedoeld tegelijk stijl- én geometrieautoriteit worden.
- Formuleer positieve én negatieve eisen. Bijvoorbeeld “één menselijke roeier” plus “geen extra crew, zombie, collage, spritesheet of ingebakken oar”.
- Geef exacte outputpaden en behoud versies. “Sla op als v02; overschrijf v01 niet” voorkomt stil verlies van reviewhistorie.
- Leg bij meetwerk altijd de tool uit in de prompt: **repo-pad**, doel, inputs, output, commando om te starten, werkdirectory, veilige preview/`--dry-run`, of de tool bestanden wijzigt en bekende beperkingen. Neem niet aan dat een volgende AI de tool al kent of op dezelfde plek heeft geïnstalleerd.
- Geef niet alleen een pad maar ook een bruikbaar voorbeeld. In deze repo is de CLI `tools/scene_layout.py` (start vanuit de repo-root met `python3 tools/scene_layout.py ...`); de visuele editor staat op `tools/scene-layout-editor.html`. Laat eerst `list`/`inspect`/`validate` of `--dry-run` zien en leg uit hoe je de preview controleert voordat je een schrijvende opdracht uitvoert.
- Vraag niet om “pixel perfect” zonder raster, coördinatencontract en manier om pixels te controleren.
- Geef bij elk onbekend punt aan: **MEASURED**, **DERIVED** of **ASSUMED**. Een prompt mag een aanname niet veranderen in een feit.
- Beschrijf wat een test níét bewijst. Headless groen is geen visuele goedkeuring.
- Voeg een stopregel toe: bij ontbrekende camera, maatbron, goedkeuring of onduidelijke scope eerst documenteren en vragen; niet gokken of nog een artbatch genereren.

### Herbruikbaar promptskelet

```text
DOEL:
[één concrete uitkomst]

LEIDENDE BRONNEN:
[bestanden en wat ieder bestand bewijst]

VASTE RANDVOORWAARDEN:
[canvas/camera/coördinaten/stijl/identiteit/route/locked stations]

WEL / NIET WIJZIGEN:
[scope en non-goals]

DELIVERABLES:
[exacte paden, versies, manifest, QA]

MEET-/LAYOUTTOOL:
[repo-pad; doel; hoe te starten; werkdirectory; input/output; dry-run/preview; schrijft de tool iets; bekende beperkingen]

AANNAMES EN ONZEKERHEDEN:
[label measured / derived / assumed; stop waar bewijs ontbreekt]

ACCEPTATIE:
[maatchecks, tests, HTTP checks, handmatige review indien nodig]

EINDRAPPORT:
[wat veranderde, welke tests echt draaiden, wat niet is gecontroleerd]
```

---

## 2. Meetbare geometrie vóór art

### Prompt moet ook uitleggen hoe de meettool werkt en waar die staat

Een meetinstructie is pas bruikbaar voor een volgende AI als die niet alleen zegt “meet dit”, maar ook de bestaande tool uitlegt. Vermeld:

- **Pad in de repository:** bijvoorbeeld `tools/scene_layout.py` (CLI) en `tools/scene-layout-editor.html` (visuele editor). Zeg vanuit welke directory je de opdracht uitvoert: hier is dat de repository-root.
- **Doel en grenzen:** welke scène/asset de tool inspecteert of wijzigt; welke data hij wel/niet aanpast; geen collision-, art- of routewijziging impliceren als de taak alleen meten is.
- **Gebruik:** een concrete veilige startvolgorde, zoals `python3 tools/scene_layout.py list`, daarna `inspect <scene-id>` en `validate`; voor edits eerst een `--dry-run`.
- **Input en output:** scene-id/object-id/coordinaatbestanden die nodig zijn, wat de preview/diff toont, waar output wordt opgeslagen en welke velden veranderd kunnen worden.
- **Veiligheid en beperkingen:** waarschuw of de opdracht schrijft, hoe je terugdraait/controleert, welke dependencies vereist zijn en dat een overlay of berekende waarde geen fysieke meting of visuele goedkeuring is.

Voorbeeldprompt: “De scene-layouttool staat in `tools/scene_layout.py`; voer alles uit vanaf de repo-root met Python 3. Gebruik eerst `list`, `inspect <scene-id>` en `validate` om de huidige JSON en coördinaten te lezen. Gebruik bij een voorgestelde wijziging eerst `--dry-run` en toon de diff/overlay; schrijf pas na scopecontrole. De visuele editor staat op `tools/scene-layout-editor.html`. De tool werkt in canvaspixels, niet in wereldmeters; collision, interactie en occlusie blijven aparte velden. Rapporteer exact welke waarden gemeten, afgeleid of aangenomen zijn.”

### Wat werkte

- Eerst de bestaande scène, afbeelding en data inspecteren; niet op basis van alleen proza een positie raden.
- Canvas en conventie expliciet maken: bijvoorbeeld 1365×768 voor adventure-scenes of 1376×768 voor whaleboat/SVGA-platen, oorsprong linksboven, X naar rechts en Y naar beneden.
- Posities in native pixels vastleggen en waar mogelijk een overlay maken. Gebruik foot/bottom-center anchors voor actors; sprite-celrand is niet automatisch een grondanker.
- Pixelmetingen gescheiden houden van wereldmaten. Een 260 px sprite betekent niet “260 cm” en levert geen fysieke collisionmaat op.
- De vaste scène-indeling, stations en meetbasis vóór art locken. Bij art-overlap eerst de art corrigeren, niet stilzwijgend een vergrendeld station verplaatsen.
- Onzekerheid als band/range of expliciete schatting opschrijven, vooral bij perspectief, baked/antialiased pixels, occlusie en hand-pivots.

### Contracts gescheiden houden

Een getekende vorm is niet automatisch zijn collisionvorm. Houd waar nodig apart:

1. zichtbaar artwork/alpha;
2. collision footprint (alleen als gameplay dit nodig heeft);
3. interactie-/hotspotvorm en veilige benadering;
4. foreground occlusion mask en layer order;
5. depth sorting;
6. animatie-/sweep-envelop (oar, hand, deur);
7. spawn, exit en route.

Dit maakte het makkelijker om een art-overlay te wijzigen zonder per ongeluk routes, collisions of input te veranderen. Gebruik `SCENE_LAYOUT_AGENT_PROMPT.md`, `ART_PREPRODUCTION_SKILL.md` en `tools/scene_layout.py` als bestaande projectbronnen.

### Specifiek voor crew/roeien

- Leg per actor vaste zichtbare hoogte, station en bottom-center anchor vast.
- Houd crew en oar als afzonderlijke assets; anders kunnen hand-/oarregistratie en hergebruik niet onafhankelijk worden aangepast.
- Side assignment, handcenters, pivots en sweeps zijn visuele/planningsschattingen tenzij expliciet gemeten.
- Leg fasebestanden en hashes in een manifest vast. Een catch-alias voor recovery is prima als dat de bewuste loopreturn is; label het dan zodat niemand een unieke recovery-tekening veronderstelt.

---

## 3. Artproductie en review: kandidaten zijn geen productie-assets

### Pipeline die review vereenvoudigde

1. Eerst source-art en geometry plan inspecteren.
2. Goedkeuring en status per element bepalen: referentie, gekozen basis, kandidaat, review-only of productie.
3. Kandidaat naar `previews/` schrijven, versie bewaren, bron/verwijzing/hash in manifest noteren.
4. Op native resolutie/1:1 vergelijken met landmarks en overlay; resized compositie is alleen presentatie.
5. Test technische integriteit (bestand bestaat, formaat, alpha, pixels, paden, hashes).
6. Laat gebruiker de relevante preview beoordelen.
7. Alleen bij aparte expliciete goedkeuring promoveren of integreren.

Deze scheiding voorkwam dat “ziet er goed uit” per ongeluk werd gelezen als finale productie-art of toestemming voor runtime.

### Stijl- en identiteitsregels

- Stijl wordt gestuurd door recente, expliciet geselecteerde designs, niet door willekeurige voorbeelden of een mix van generatorstijlen.
- Bij deze game: één consistente gedempte maritieme SVGA-/pixel-painted taal en **geen zombies**.
- Bewaar karakteridentiteit, kostuum, vergrendelde hoogte en station; maak geen extra NPC’s of canonieke kenmerken zonder toestemming.
- Selectie tussen generatoropties is geen productiegoedkeuring.
- Behoud originele bestanden; maak nieuwe versies. Verwijder alleen echte duplicaat-scratchbestanden wanneer dat is gecontroleerd.

### Wat minder goed werkte / te vermijden

- Direct grote artgeneratie starten zonder goedgekeurde layout: outputs verschoven landmarks en leverden meer reviewcorrecties op.
- Een bakplaat of afbeelding als pixel-exacte maskergeometrie behandelen: v02-maskerranden zijn schattingen, geen gemeten fysieke grens.
- Tussenstappen overslaan en kandidaatart meteen in runtime stoppen.
- Herhaaldelijk schalen/trimmen zonder vaste canvas- en alpha-contracten; het maakt hoogte, anchor en hash onduidelijk.
- In de manifesttekst “recovery” laten klinken als unieke art als het feitelijk een catch-kopie is.

---

## 4. Game- en runtimebouw: kleine contracten, data naast code

- Houd gameplay als expliciete toestandsmachine/flow en laat presentatie daarop reageren. Een artknop mag niet doen alsof een echte gameplaygebeurtenis heeft plaatsgevonden.
- Scheid input, route, state transitions, visual state, collision en artpreview. Zo blijft een look-dev-scène geïsoleerd.
- Gebruik scene-/assetdata als bron van waarheid waar passend, niet meerdere handmatig gedupliceerde coördinaten in Godot, HTML en tests.
- Als Godot en browser dezelfde staging tonen, deel of valideer vaste ankers/metingen tussen beide, zodat één plek niet stil afwijkt.
- Kleine headless-smokes zijn snel voor invarianten; stressruns testen bredere toestandscombinaties.
- De preview is geen Godot-runtime. Documenteer wanneer iets alleen een browserproxy of SVG/HTML-compositie is.
- Voor adventure-scènes zijn bereikbaarheid, spawns, collision, interacties en routes afzonderlijk te valideren; valideer ook dat ongewenste scènes niet aan de route zijn gekoppeld.

---

## 5. Tools en MCP/connectorlessen

### Lokale ontwikkeltools die direct nuttig bleken

- **Arena `bash`:** inventaris, `git status/diff`, tests, `curl`, procesinspectie en kleine scripts. Gebruik het voor eenmalige opdrachten; niet om een devserver in de achtergrond te laten hangen.
- **Arena `read_file`, `write_file`, `edit_file`:** veilig bestanden inspecteren en gerichte document-/codepatches doen. `edit_file` is handig voor unieke tekstvervanging; lees eerst de context.
- **Arena process tools (`start_process`, `get_process_output`, `stop_process`):** voor echte langlopende Vite/static servers. Start alleen als poort/setup gecontroleerd is; noteer naam, poort en app-route.
- **Node:** `node --test tests/*.test.js`, `node --check <file>`.
- **Godot 4.8:** headless scripts voor scene-/state-/runtimecontracten; uitvoerbaar met `tools/run-whaleboat-qa.sh`.
- **Python:** `tools/scene_layout.py` voor deterministische scene-lay-out edits en validatie; standaardlib-scripts voor manifest/JSON/hashes.
- **ImageMagick (`identify`):** native pixelafmetingen en kanaalinfo checken. Dit bewijst geen stijl- of visuele goedkeuring.
- **Vite:** browserpreview voor werkende UI en assets; config moet `host: 0.0.0.0` hebben, previewhost toelaten en bij voorkeur `strictPort: true`.
- **`python3 -m http.server`:** handig voor statische bestanden/reviewpagina’s; zet juiste directory als document root en bind `0.0.0.0`.
- **Git:** branch-/diff-/commit-/pushwaarheid. Controleer branch voor elke write/commit/push.

### Model Context Protocol / connected apps

- Verbonden apps verschijnen alleen als connector wanneer ze in Arena zijn ingeschakeld. Vraag eerst de connector-tools op; gebruik geen verzonnen IDs of tools.
- Google Drive was bruikbaar voor een gedeelde handoff-map, Google Docs en teruglezen. Belangrijke les: een succesbericht bij het schrijven van een Drive-doc garandeert niet dat de inhoud leesbaar is. **Lees het document na upload/update terug** en controleer dat de kerntekst echt aanwezig is.
- In dit project meldde `update_file` een succesvolle Drive-docupdate, maar een daaropvolgende `read_file_text` vond het promptdocument leeg. De inhoud is daarna succesvol hersteld met `update_file_content` en teruggelezen. Bij een vergelijkbaar geval: niet aannemen; opnieuw lezen en zo nodig de bestaande inhoud inline herstellen.
- MCP/connectorwrites kunnen andere apps beïnvloeden. Maak geen openbaar-share-permission aan en verstuur geen e-mails tenzij expliciet gevraagd.

### Previewport- en procesbeheer

1. Voor je een server start, bekijk `ps`, `ss -ltnp` of gebruik de relevante process-tool.
2. Is de bedoelde server al actief en gezond? Hergebruik/verifieer hem; start geen tweede server die dezelfde poort claimt.
3. Controleer welke config/proces werkelijk aan de poort hangt en waar `/` naartoe redirect.
4. Test root, appdocument, JS, JSON en representatieve afbeeldingen met HTTP 200; een 302 kan intentioneel zijn als die op een juiste app entry wijst.
5. In browsercode nooit `localhost`/`127.0.0.1` aanroepen; gebruik relatieve paden en server-side routes. De gebruiker/browser is niet de sandbox.
6. HTTP 200 bewijst alleen dat een resource geserveerd wordt. Het bewijst niet dat de volledige UI visueel goed rendert of controls werken.

---

## 6. QA: testbewijs helder afbakenen

De herhaalbare whaleboat-suite is:

```sh
tools/run-whaleboat-qa.sh
```

De wrapper voert negen Godot 4.8 headless smoke/stressscripts, browser-JS syntaxchecks, alle `tests/*.test.js` en `git diff --check` uit. In de vorige sessie slaagde deze volledige wrapper: 9 Godot-checks en 21/21 Node-tests. Als een volgende omgeving Godot niet heeft of netwerkdownload blokkeert, meld dat als **niet opnieuw uitgevoerd**; kopieer niet zomaar de vorige sessie-uitkomst als een actuele test.

Handige goedkope aanvullende checks:

- `python3 tools/scene_layout.py validate` voor scènecoördinaten/polygonen;
- `python3 -m json.tool <manifest>` voor JSON-validiteit;
- `identify` voor canvasformaat/kanaal;
- hashvergelijking voor bestandsintegriteit;
- HTTP smoke voor serverroute/assets;
- visuele inspectie op native resolutie;
- echte browser-/in-game test met bedieningsstappen en concrete observatie.

Rapporteer elk afzonderlijk. “Tests groen” mag niet betekenen “browser bekeken”, “gameplay handmatig getest” of “art goedgekeurd” als dat niet gebeurde.

---

## 7. Git, sessiecontinuïteit en overdracht

- Arena-sessies zijn aan één branch gebonden. In dit project was `arena/3f7cce9c-moby-dick` de bedoelde actieve branch; een nieuwe AI op `arena/a0f2bbcf-moby-dick` kon niet zomaar veilig in die sessie van branch wisselen.
- Een prompt die zegt “werk op branch X” verplaatst de sessie niet naar X. Open/koppel de nieuwe sessie expliciet aan de juiste branch; duw geen andere branch als workaround en fast-forward hem niet zonder expliciete opdracht.
- Voor overdracht: noem branch, volledige commit-SHA, pushed/clean status en bronpaden. Zet de prompt en rapport in Git én (indien gewenst) Drive.
- Na connectorupload inhoud teruglezen; na commit remote SHA vergelijken; beide controles sluiten verschillende gaten.
- Een nieuwe AI weet geen niet-opgeslagen chatgeschiedenis. Duurzame instructies horen in `AGENTS.md`, `HANDOFF_REPORT.md`, `HANDOFF_PROMPT.md`, plan/manifest- en QA-bestanden.
- Commit en push alleen naar de vast ingestelde huidige branch wanneer daarvoor toestemming bestaat. Geen PR merge/release zonder afzonderlijke vraag.

---

## 8. Aanbevolen preflight-checklist voor volgende build

- [ ] Huidige branch, remote, werkboom en actieve processen eerst inspecteren.
- [ ] Lees `AGENTS.md`, deze leerpunten, taakprompt en leidende scène-/gameplaybronnen.
- [ ] Schrijf doel, scope, non-goals, bronrollen en acceptatie in een paar bullets.
- [ ] Label alle waarden measured/derived/assumed; verifieer canvassen en ankers.
- [ ] Maak geen wijzigingen aan beschermde gameplay-/collision-/route-/canon-/boot-/mask-/aim-/runtimegebieden zonder aparte toestemming.
- [ ] Test de juiste laag en vermeld expliciet wat níét getest is.
- [ ] Gebruik preview op vaste poort na procesinspectie; verifieer URLs/assets en open app-entry.
- [ ] Presenteer reviewkandidaten, wacht op gebruiker, registreer alleen de precieze goedkeuringsscope.
- [ ] Werk manifest/docs/hashes bij bij kandidaatversies; houd oars los en recovery-alias correct gelabeld.
- [ ] Voor Drive: schrijf → lees terug; voor Git: commit op juiste branch → push → vergelijk lokale en remote SHA.

## 9. Prioriteitsvolgorde die herwerk verminderde

1. **Beslissing/bron eerst** — voorkwam dat een model compositie of canon verzon.
2. **Geometrie-contract** — voorkwam downstream verschuivingen en collision/art-verwarring.
3. **Kleine geïsoleerde preview** — maakte feedback goedkoper dan integratie.
4. **Manifest en expliciete status** — maakte assets, recovery alias, maat en provenance traceerbaar.
5. **Gerichte tests en volledig QA-script** — ving regressies op voordat review plaatsvond.
6. **Read-back en handoff** — voorkwam lege Drive-docs en branchmismatch tussen AI-sessies.

De beste versnelling kwam niet van méér generatie of méér code, maar van betere bronkeuze, strakkere scope, herhaalbare metingen en snelle verificatie.