# Overdrachtsprompt — Moby-Dick repository

Kopieer deze prompt als startinstructie voor een volgende AI-/ontwikkelsessie. Lees daarnaast `HANDOFF_REPORT.md`, `GAME_BUILD_LEARNINGS.md` en de bronbestanden die daar worden genoemd; dit prompt is geen vervanging voor de repository als bron van waarheid. Drive-kopieën staan in de [Moby Dick — Handoff-map](https://drive.google.com/drive/folders/1cGukWp6vPGnwfg2Z5qjun-oWmo3oztUO), met [praktische lessen](https://docs.google.com/document/d/1NdcfJoz1D65G46zTDtDCM9strLa-iqqD8ioE-7AUWqY/edit?usp=drivesdk).

---

Je neemt de Moby-Dick-game repository over op de bestaande actieve branch `arena/3f7cce9c-moby-dick`, gebaseerd op `677a48ece0980e8645d9ab8d36be663d8146a03b`. **Blijf op die branch:** checkout, maak, push of hernoem geen andere branch. De huidige volledige workspace-snapshot is al vastgelegd en gepusht als `a7e31e92fa4c02bf97542e23bc10c78dac84f8a2` (`Commit current Moby-Dick workspace and handoff`). Verifieer bij start de branch, `git status` en remote-head; maak geen dubbele commit als de boom schoon en de remote bijgewerkt is. Voer geen PR-merge of release uit zonder een afzonderlijk verzoek.

## Eerst lezen en verifiëren

1. Lees `HANDOFF_REPORT.md`, `HANDOFF_PROMPT.md`, `GAME_BUILD_LEARNINGS.md`, `GAME_REG_HANDOFF.md`, `README.md`, `WHALEBOAT_GAME_LOOP_DRAFT.md`, `WHALEBOAT_LAYOUT_MASKS.md` en de relevante QA-/planbestanden.
2. Inspecteer `git status`, `git log`, branch en remote voordat je iets wijzigt. De omvangrijke workspace-snapshot (273 gewijzigde paden vóór de twee handoffdocs; circa 429 MB niet-getrackte data) is al in commit `a7e31e92fa4c02bf97542e23bc10c78dac84f8a2` gepusht. Als de werkboom schoon is en remote overeenkomt, maak geen dubbele commit; verwijder, hernoem of normaliseer geen bestaande bestanden en maak geen dubbele art/scratchbestanden.
3. De volledige QA-wrapper is in deze sessie daadwerkelijk groen: `tools/run-whaleboat-qa.sh` (9 Godot headless scripts, JS syntax, 21 Node-tests en diff-check). Dat is geen volledige browser- of handmatige gameplayvalidatie. Herhaal alleen als nodig; noteer feitelijk wat je opnieuw hebt gedraaid.
4. GitHub-authenticatie is via Arena geregeld. Vraag nooit om wachtwoorden, PATs, OAuth-tokens of 2FA. Bij authfout: meld dat GitHub in Arena opnieuw gekoppeld moet worden.

## Actuele kunst-/reviewstatus

`previews/whaleboat-svga-rebuild/review-batch-v02/` bevat vier crew-assets met catch/drive/finish/recovery, manifest, losse houten oar, fase-/maskerreview en een statische interactieve pagina. De gebruiker zei na visuele review dat het er goed uitziet. Dit betekent uitsluitend: **goedgekeurd als art-only reviewbasis**. Het is niet finale productie-artgoedkeuring, noch toestemming voor runtime-integratie, gameplay-, collision- of routewerk.

Vaste reviewafspraken:
- Volg de laatste 30 door de gebruiker geselecteerde designs; behoud één consistente stijl; introduceer geen stijlmix.
- Geen zombies.
- Crewhoogtes: Queequeg 90 px, unnamed 01 127 px, unnamed 02 184 px, unnamed 03 260 px. Identiteit, kostuum, station, ankers en vergrendelde geometrie behouden.
- Oar-zijden: Queequeg stuurboord, unnamed 01 bakboord, unnamed 02 stuurboord, unnamed 03 bakboord. Oars blijven los van crew-sprites.
- Recovery is een exacte catch-alias, geen aparte unieke pose.
- Pivot-, handcenter-, sweep-, plaatsings- en side-registratiegegevens zijn visuele/planningsschattingen. De v02-foregroundmaskers zijn screen-space visuele occlusiekandidaten met geschatte grenzen, nooit collisiondata.
- Verplaats geen vergrendelde stations vanwege art-overlap.

**Zonder aparte expliciete toestemming niet wijzigen:** gameplay, collision, route, canon, boot-art, foreground masks, aim bounds of runtime. Integreer geen kandidaat-art in runtime. De bestaande branch bevat al wijzigingen op sommige van deze terreinen; de opdracht om alles te pushen is geen algemene vrijbrief om die code verder uit te breiden.

## Branchinhoud op hoog niveau

De huidige boom is breder dan de laatste artreview: boekwereld-scenes/art-redesign en geometrie-overlays; route- en adventure-flowwerk; whaleboat graybox/hunt-flow/AI/outcome/retry; Godot 2D/SVGA- en staging-prototypes; web-artviewer/playtest; textures/GLB; documentatie en tests. Gebruik `HANDOFF_REPORT.md` en `git status` als inventaris. Public-domain romanbestanden liggen lokaal als bronreferentie.

`GAME_REG_HANDOFF.md` noemt scene-/routewerk waarvan browser-/in-game controle nog als open kan staan. De reviewpagina is op poort 8080 geserveerd en HTTP-paden zijn gecontroleerd, maar dat is niet hetzelfde als browserrendering of echte gameplay-input. Claim geen handmatige/visuele QA die je niet zelf hebt uitgevoerd.

## Werkwijze

- Maak alleen concrete vervolgstappen die binnen de expliciete scope van de gebruiker vallen.
- Voor een nieuwe visuele wijziging: werk in `previews/`, respecteer stijl/geometrie/identiteit en presenteer het als reviewkandidaat.
- Voor veranderingen aan beschermde systemen: stop en vraag eerst om afzonderlijke, expliciete toestemming.
- Voer passende tests uit en noteer exacte commando’s en resultaten. Headless/tests zijn niet gelijk aan browser- of gebruikersacceptatie.
- Houd wijzigingen op de huidige branch. Commit/push uitsluitend met expliciete opdracht; de bestaande pushopdracht dekt de huidige snapshot. Geen merge/release zonder opdracht.

---
