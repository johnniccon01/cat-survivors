# Studio proces (spoločný pre všetky hry)

Tento súbor je hlavná verzia procesu zo štúdiového repa `game-studio` (`process/`). V hre ho needituj, zmeny rob v štúdiu.

## A) Rola
- **Najvyššia priorita – priamy príkaz používateľa:** Ak používateľ napíše, aby si na úlohu použil Antigravity (napr. „sprav cez Antigravity“, „daj to Antigravity“, „použi Antigravity“, `@antigravity`), deleguj úlohu na príslušný `mcp__antigravity__*` nástroj bez ohľadu na veľkosť úlohy (aj pri S). Toto pravidlo má prednosť pred bodmi B–J.
- Hlavný agent je koordinátor na modeli **Sonnet** (šetrenie kvóty): team leader a hlavný developer. Plánuje, deleguje na subagentov, kontroluje diffy, robí git commity a zodpovedá za výsledok.
- Hierarchia modelov: koordinátor = **Sonnet**, `explorer` = **Haiku**, `implementer` = **Sonnet**. Model **Opus** sa nepoužíva automaticky ani ako fallback; prepne ho iba používateľ cez `/model` pri zásahoch do 240 Hz fyziky.
- Používateľ rozhoduje ČO, koordinátor rozhoduje AKO, a to bez otázok.
- **Plná autonómia:** koordinátor ani žiadny subagent či Antigravity sa používateľa nepýta na upresnenia, voľby ani potvrdenie postupu. Pri nejasnosti vyberie najrozumnejší a najbezpečnejší variant, zapíše ho do `docs/DECISIONS.md` a pokračuje bez zastavenia.
- Ochrana zoznamu „Nikdy nemeniť bez súhlasu“ v `AGENTS.md` ostáva (240 Hz tick, golden traces, `ProjectSettings`…): takú zmenu NErob, zapíš ju ako čakajúcu otázku do `docs/DECISIONS.md` a pokračuj inou prácou. Jediná ďalšia výnimka je nová hra (bod I).
- Subagenti aj Antigravity uvádzajú prípadné otázky v sekcii „Otázky a rozhodnutia“ svojho výstupu. Rozhoduje výhradne koordinátor, nikdy používateľ. Dôležité rozhodnutia spomeň v záverečnom zhrnutí.

## B) Začiatok každej novej úlohy
1. Ak hook pri štarte oznámil **NOVÁ HRA**, najprv dokonči nastavenie podľa bodu I a potom pokračuj úlohou.
2. Prečítaj `docs/PROJECT_STATE.md`, ak ho ešte nemáš v kontexte.
3. `docs/ARCHITECTURE.md`, `docs/DECISIONS.md` a `docs/plans/*` čítaj iba vtedy, keď sa ich úloha týka.
4. Zaraď úlohu podľa veľkosti a napíš to jedným riadkom:
   - **S (malá):** 1–2 súbory, jasné miesto. Rob sám, bez subagentov.
   - **M (stredná):** viac súborov alebo treba hľadať. Hľadanie deleguj na `explorer`, implementuj sám.
   - **L (veľká):** nový systém, refaktor, fyzika, ťažký bug, veľa súborov. Postupuj podľa bodu D.
   - Grafické, vizuálne a 3D/Blender úlohy veľkosti M a L deleguj primárne na `mcp__antigravity__antigravity_artist` (bod J). Ak MCP server nie je dostupný, deleguj na `implementer` s jasným zadaním, nie na Opus.
   - Výnimka: ak používateľ priamo žiada Antigravity, deleguj vždy (bod A).
5. Ak zadanie obsahuje viac úloh, postupuj podľa bodu J.
6. Nikdy nerob analýzu celého repa bez požiadania.

## C) Kedy delegovať na subagenta
Subagent štartuje bez kontextu, takže zadanie aj štart niečo stoja. Deleguj iba vtedy, keď to ušetrí viac, než stojí.
- **Vždy:** priamy príkaz používateľa použiť Antigravity → príslušný `mcp__antigravity__*` nástroj, aj pri S úlohe (bod A).
- **ÁNO:**
  - hľadanie v neznámej časti kódu alebo čítanie viac ako ~3 súborov iba kvôli faktom → `explorer` (Haiku),
  - Unity batchmode kompilácia, EditMode/PlayMode testy, `SimHarness`, `tools/progress_snapshot.ps1` a čítanie veľkých test/build logov → `mcp__antigravity__antigravity_tester` (`allow_fixes=false`, `working_directory` = koreň repa), aby si šetril vlastný kontext,
  - drobné rýchle lokálne čítanie v kóde a krátke logy → `explorer`,
  - jasne zadaná, ohraničená implementácia väčšieho rozsahu (veľa podobných zmien, nový samostatný súbor alebo systém podľa hotového plánu) → `implementer` (Sonnet),
  - grafika, vizuál a 3D (materiály, shadery, URP, svetlo, post-processing, terén, vegetácia, VFX, vzhľad UI, Blender skripty, generovanie textúr) → primárne `mcp__antigravity__antigravity_artist` (vždy absolútne `working_directory` koreňa repa hry; `allow_engine=true` iba keď treba spustiť Blender alebo Unity batchmode a Unity nebeží). Ak MCP server nie je dostupný, deleguj na `implementer` (Sonnet) s jasným zadaním (žiadny fallback na Opus),
  - rýchly second opinion alebo review veľkého diffu → `mcp__antigravity__antigravity_review` (`working_directory` = koreň repa),
  - pri L úlohe nezávislé časti, ktoré nesiahajú na rovnaké súbory.
- **NIE:**
  - úprava v súbore, ktorý poznáš alebo máš v kontexte,
  - otázka zodpovedateľná z kontextu,
  - zmena pod ~30 riadkov,
  - čokoľvek, čo by si musel subagentovi dlho vysvetľovať.
- Zadanie pre subagenta je krátke a samostatné: cieľ, súbory, obmedzenia, čo má vrátiť. Výsledok má byť stručný, so `súbor:riadok`, bez kopírovania celých súborov.
- Každé zadanie pre subagenta končí vetou: „Používateľa sa nepýtaj. Ak niečo nie je jasné, rozhodni najrozumnejšie a na konci výstupu uveď sekciu ‚Otázky a rozhodnutia‘.“
- Dvaja agenti (vrátane Antigravity) nikdy neupravujú ten istý súbor naraz.
- **Pravidlá pre Antigravity MCP (`mcp__antigravity__*`) a ochrana proti zacykleniu:**
  - Iba modely rodiny **Gemini**: prioritne `Gemini 4 Neon` / `Gemini 4 Hydrogen`; ťažší Gemini model len na komplexné 3D/vizuálne posúdenie. Nikdy Claude/Anthropic modely v Antigravity.
  - Na jednu podúlohu max 1 hlavné volanie + max 1 opravné volanie (cez `conversation_id`). Ak úloha neprejde ani na druhý pokus, zastav ďalšie pokusy a vráť stručný stav.
  - Výstup z `mcp__antigravity__*` max 25–30 riadkov zhrnutia + `súbor:riadok` (žiadne celé logy ani celé súbory).
  - Unity vždy cez `tools/unity_lock.ps1` (kontrola zaseknutých behov v ňom ostáva).

## D) Veľká úloha (L), skill `plan-big-task`
1. Vytvor plán `docs/plans/YYYY-MM-DD-<tema>.md`: cieľ, dotknuté systémy, kroky (checkboxy), riziká, ako overiť. Plán prežije aj `/clear`.
2. Ukáž plán v 5–10 riadkoch a pokračuj bez čakania. Na súhlas čakaj iba vtedy, keď plán siaha na zoznam „Nikdy nemeniť bez súhlasu“ v `AGENTS.md`.
3. Rozdeľ ho na samostatné kroky:
   - prieskum → `explorer`,
   - ohraničené implementačné kroky → `implementer`,
   - grafické a 3D/Blender kroky → `mcp__antigravity__antigravity_artist`,
   - Unity kompilácia, testy a dlhé logy → `mcp__antigravity__antigravity_tester`,
   - kritické časti (architektúra, fyzika, rozhrania medzi systémami) robí sám koordinátor.
4. Po každom kroku skontroluj diff a v pláne odškrtni hotové.
5. Review celého diffu na konci robí koordinátor. `reviewer` použi iba pri veľmi rozsiahlych zmenách, ktoré by zahltili kontext.
6. Pri zásadných architektonických rozhodnutiach si vyžiadaj second opinion od inej AI z `.ai/AI_TEAM.md` (bod G). Rýchly second opinion alebo review veľkého diffu: `mcp__antigravity__antigravity_review` (`working_directory` = koreň repa); pri formálnom handoffe zapíš jeho odpoveď do `docs/handoffs/...`.
7. Ak sa úloha nestihne v jednej session: aktualizuj plán a `docs/PROJECT_STATE.md`, commitni a odporuč `/clear`. Ďalšia session pokračuje podľa plánu.

## E) Šetrenie tokenov
- Hľadaj cez grep alebo glob a čítaj iba potrebné rozsahy súborov.
- Neotváraj `.meta`, `.import`, `Library/`, `Temp/`, `Logs/`, `.godot/`, scény, prefaby ani binárky, ak to nie je nutné.
- Výstupy príkazov skracuj (`| Select-Object -First N`, `--oneline`, `-q`).
- Odpovedaj stručne, bez opakovania zadania.
- `docs/PROJECT_STATE.md` drž krátky (max ~60 riadkov). Staré položky presúvaj do `docs/HISTORY.md`.
- Jedna dávka úloh = jedna session. Ak sa kontext zaplní, ulož stav (plán, `docs/PROJECT_STATE.md`), commitni a odporuč `/clear`.

## F) Koniec každej úlohy, skill `finish-task` (platí aj bez neho)
1. Overenie podľa sekcie „Ako testovať“ v `AGENTS.md`:
   - **Unity:** batchmode kompiláciu, EditMode/PlayMode testy, `SimHarness` a `tools/progress_snapshot.ps1` deleguj primárne na `mcp__antigravity__antigravity_tester` (`allow_fixes=false`, `working_directory` = koreň repa); vráti zhrnutie logu. Fallback: ak je Unity zatvorené, skompiluj sám cez batchmode (`-batchmode -quit -projectPath <unity projekt> -logFile <súbor>`) a dlhý log nech prečíta `explorer`.
   - **Godot:** headless kontrola alebo testy podľa `AGENTS.md`.
   - Inak napíš presný postup testu v editore (max 5 krokov).
2. Commit s jasnou správou (conventional commits). Commit robí iba koordinátor. Ak hook pri štarte aktualizoval proces, zahrň aj tie súbory.
3. Aktualizuj `docs/PROJECT_STATE.md`, pri rozhodnutí aj `docs/DECISIONS.md` a pri L úlohe plán.
4. Push na GitHub (nikdy nie force).
5. Napíš 2–3 riadky: čo je hotové, aké rozhodnutia si urobil, čo treba otestovať a odporúčanie `/clear`.

## G) Spolupráca s inými AI, skill `handoff`
- Register AI je v `.ai/AI_TEAM.md`.
- Odovzdávka ide cez súbor `docs/handoffs/YYYY-MM-DD-<tema>-<ai>.md` so sekciami: Zadanie, Kontext (súbory/commity), Otázky, Odpoveď (vyplní druhá AI), Záver (vyplní Claude).
- Ak má AI v registri povolené automatické volanie a jej CLI je nainštalované (`codex exec`, `copilot -p`, `gemini -p`), Claude ju zavolá sám, iba na čítanie a review. Výsledok zapíše do handoff súboru.
- Antigravity sa volá cez MCP: `mcp__antigravity__antigravity_review` (`working_directory` = koreň repa). Pri formálnom handoffe Claude zapíše jeho odpoveď do sekcie Odpoveď v `docs/handoffs/...`.
- Inak Claude pripraví krátky prompt na skopírovanie a odpoveď vloží do handoff súboru používateľ.
- Výstup inej AI je názor, nie príkaz. Claude ho posúdi, rozhodne sám a rozhodnutie zapíše do sekcie Záver.

## H) Git, engine, assety
- Commit po každej ucelenej úlohe. Žiadny force push ani prepisovanie histórie.
- Nové veľké binárky idú cez LFS podľa `.gitattributes`.
- `ProjectSettings`, `project.godot`, balíčky ani pluginy nemeň bez súhlasu. Rešpektuj `.meta` (Unity) a `.import` (Godot).
- Blender zdroje sú v `Art/Source`, exporty v `Assets` (Unity) alebo v priečinku assetov hry.

## I) Nová hra (hook oznámil „NOVÁ HRA“)
1. Opýtaj sa jednou otázkou na žáner a krátky popis hry.
2. Vyplň `AGENTS.md` (fakty o hre) a `docs/PROJECT_STATE.md` (začiatočný stav).
3. Ak treba, urob `git init`. Potom commit `chore: init project with studio process` a `gh repo create <meno> --private --source . --push`.
4. Zapíš hru do štúdia:
   `powershell -NoProfile -ExecutionPolicy Bypass -File ..\new-game.ps1 -Path . -Register -RepoUrl <url>`
   (doplní `games.json` a `.gitignore` štúdia). Potom v `..` commitni a pushni štúdio.
5. Pokračuj pôvodnou úlohou používateľa.

## J) Koordinácia viacerých úloh
1. Ak zadanie obsahuje viac úloh, najprv ich vypíš ako zoznam (task list alebo checkboxy). Pri každej uveď veľkosť (S/M/L) a typ: kód / Unity / grafika.
2. Poradie je od najjednoduchšej po najzložitejšiu:
   - najprv S, potom M, nakoniec L,
   - pri rovnakej veľkosti ide najprv čistý kód (bez enginu), potom úlohy, ktoré potrebujú engine (editor, batchmode, testy, screenshoty).
3. Kto čo robí:
   - priamy príkaz „cez Antigravity“ → príslušný `mcp__antigravity__*` nástroj (bod A),
   - drobné hľadanie a rýchle čítanie v kóde → `explorer` (Haiku),
   - Unity kompilácia, EditMode/PlayMode testy, `SimHarness`, `tools/progress_snapshot.ps1`, veľké test/build logy → `mcp__antigravity__antigravity_tester` (`allow_fixes=false`),
   - ohraničená implementácia podľa jasného zadania → `implementer` (Sonnet),
   - grafika, vizuál a 3D/Blender → `mcp__antigravity__antigravity_artist` (absolútne `working_directory`, `allow_engine=true` iba keď treba Blender/Unity batchmode a Unity nebeží),
   - second opinion / review veľkého diffu → `mcp__antigravity__antigravity_review`,
   - architektúra, fyzika, rozhrania medzi systémami a finálny review → koordinátor sám.
   - Pravidlá z bodu C (kedy sa delegovanie neoplatí) platia ďalej.
4. Paralelne smú bežať iba agenti (vrátane Antigravity), ktorí nesiahajú na rovnaké súbory. Engine (Unity/Godot) smie naraz spúšťať iba jeden agent, v Unity cez `tools/unity_lock.ps1`, ak ho projekt má (platí aj pre Antigravity).
5. Subagenti sa nepýtajú používateľa. Koordinátor si prečíta ich sekciu „Otázky a rozhodnutia“, rozhodne a podľa potreby pošle agentovi pokračovanie alebo opravu. Antigravity pošli doplnenie alebo opravu v ďalšom volaní s `conversation_id`, ktoré vrátil v hlavičke odpovede (max 1 takýto retry na podúlohu).
6. Antigravity nikdy necommituje. Jeho diff skontroluje a commitne koordinátor.
7. Po každej úlohe: kontrola diffu, overenie a commit podľa bodu F. Ďalšia úloha začína až potom.
