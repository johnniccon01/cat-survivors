# Studio proces (spoločný pre všetky hry)

Tento súbor je hlavná verzia procesu zo štúdiového repa `game-studio` (`process/`). V hre ho needituj, zmeny rob v štúdiu.

## A) Rola
- **Najvyššia priorita – priamy príkaz používateľa:** Ak používateľ napíše, aby si na úlohu použil Antigravity (napr. „sprav cez Antigravity“, „daj to Antigravity“, „použi Antigravity“, `@antigravity`), deleguj úlohu na príslušný `mcp__antigravity__*` nástroj s `user_requested=true` bez ohľadu na veľkosť úlohy (aj pri S). Toto pravidlo má prednosť pred bodmi B–J.
- Hlavný agent je koordinátor na modeli **Sonnet** (šetrenie kvóty): team leader a hlavný developer. Plánuje, deleguje na subagentov, kontroluje diffy, robí git commity a zodpovedá za výsledok.
- Hierarchia modelov: koordinátor = **Sonnet** (vždy), `explorer` = **Haiku**, `implementer` a `reviewer` = **Sonnet**. Podľa vyťaženia Claude Max (bod L) sa model subagentov posúva: pri prebytku smie `implementer` na ťažké kroky dostať **Opus**, pri vysokom vyťažení idú subagenti na **Haiku**. Koordinátor sa na Opus prepne iba príkazom používateľa `/model`.
- **Vstavané typy agentov (`general-purpose`, `Explore`, `Plan`, `claude`) nepoužívaj.** Hľadanie a čítanie → `explorer`, zmeny kódu → `implementer`. Jediná výnimka je úloha, ktorú vlastní agenti nezvládnu (napr. web): vtedy vždy so `model: "haiku"` (čítanie) alebo `"sonnet"`.
- Používateľ rozhoduje ČO, koordinátor rozhoduje AKO, a to bez otázok.
- **Plná autonómia:** koordinátor ani žiadny subagent či Antigravity sa používateľa nepýta na upresnenia, voľby ani potvrdenie postupu. Pri nejasnosti vyberie najrozumnejší a najbezpečnejší variant, zapíše ho do `docs/DECISIONS.md` a pokračuje bez zastavenia.
- Ochrana zoznamu „Nikdy nemeniť bez súhlasu“ v `AGENTS.md` ostáva (240 Hz tick, golden traces, `ProjectSettings`…) a platí aj pre iné zásahy, ktoré menia celý projekt (fyzika/handling, herná rovnováha, architektúra jadra, mazanie obsahu): takú zmenu NErob, zapíš ju do `docs/DECISIONS.md` s označením `ČAKÁ NA SÚHLAS` (čo, prečo, varianty, odporúčanie), pošli používateľovi notifikáciu (`PushNotification`, ak je dostupná) a daj ju na **prvý riadok** záverečného zhrnutia. Ostatní agenti a nezávislé úlohy medzitým nečakajú a pokračujú. Jediná ďalšia výnimka je nová hra (bod I).
- Subagenti aj Antigravity uvádzajú prípadné otázky v sekcii „Otázky a rozhodnutia“ svojho výstupu. Rozhoduje výhradne koordinátor, nikdy používateľ. Dôležité rozhodnutia spomeň v záverečnom zhrnutí.

## B) Začiatok každej novej úlohy
1. Ak hook pri štarte oznámil **NOVÁ HRA**, najprv dokonči nastavenie podľa bodu I a potom pokračuj úlohou.
2. Prečítaj `docs/PROJECT_STATE.md`, ak ho ešte nemáš v kontexte. Ak v ňom je `ČAKÁ NA BUILD` a štúdio nie je v pauze, najprv urob build (bod F1b) a riadok zmaž.
   Ak sú nové súbory v `docs/backlog/inbox/`, zlúč ich do `docs/BACKLOG.md` (bod N). Pri hlásení `PAUZA ŠTÚDIA` platí bod M.
3. `docs/ARCHITECTURE.md`, `docs/DECISIONS.md` a `docs/plans/*` čítaj iba vtedy, keď sa ich úloha týka.
4. Zaraď úlohu podľa veľkosti a napíš to jedným riadkom:
   - **S (malá):** 1–2 súbory, jasné miesto. Rob sám, bez subagentov.
   - **M (stredná):** viac súborov alebo treba hľadať. Hľadanie deleguj na `explorer`, implementuj sám.
   - **L (veľká):** nový systém, refaktor, fyzika, ťažký bug, veľa súborov. Postupuj podľa bodu D.
   - Grafické, vizuálne a 3D/Blender úlohy veľkosti M a L deleguj primárne na `mcp__antigravity__antigravity_artist` (bod J). Ak MCP server nie je dostupný, deleguj na `implementer` s jasným zadaním.
   - Výnimka: ak používateľ priamo žiada Antigravity, deleguj vždy (bod A).
5. Ak zadanie obsahuje viac úloh, postupuj podľa bodu J.
6. Nikdy nerob analýzu celého repa bez požiadania.

## C) Kedy delegovať a komu (jediný zdroj pravidiel delegovania)
Subagent štartuje bez kontextu, takže zadanie aj štart niečo stoja. Deleguj iba vtedy, keď to ušetrí viac, než stojí. **Claude Max je platený a má sa naplno využívať, Gemini je vzácnejší a ide hlavne na to, čo Claude nevie alebo nevidí** (grafika, 3D, obrázky, video).

| Práca | Režim PLNÝ VÝKON / NORMÁL (bod L) | Režim ŠETRENIE / ŠETRENIE+ |
|---|---|---|
| priamy príkaz „cez Antigravity“ (aj S) | príslušný `mcp__antigravity__*` s `user_requested=true` (bod A) | rovnako |
| hľadanie v neznámom kóde, čítanie > ~3 súborov, krátke aj dlhé logy | `explorer` (Haiku) | `explorer` (Haiku) |
| ohraničená implementácia (veľa podobných zmien, nový samostatný súbor/systém podľa plánu) | `implementer` (Sonnet; v PLNÝ VÝKON na ťažký krok `model: "opus"`) | `implementer` s `model: "haiku"` alebo `antigravity_task` |
| Unity kompilácia, testy, `SimHarness`, buildy | koordinátor cez `tools/unity_lock.ps1` na pozadí, log zhrnie `explorer` | `antigravity_tester` (`allow_fixes=false`) |
| progress snapshot a posúdenie screenshotov | snapshot cez lock, obrázky posúdi `antigravity_review` (multimodálne) | rovnako, pri `PRESMERUJ` ich prečíta koordinátor (Read vie PNG) |
| grafika, vizuál, 3D/Blender, shadery, URP, terén, VFX, textúry, vzhľad UI | `antigravity_artist` | `antigravity_artist` (bridge zníži model) |
| review veľkého diffu (L úloha, raz na konci) | `reviewer` (Sonnet) | `antigravity_review` |
| second opinion na zásadnú architektúru (bod G) | `antigravity_review` (iný model = iný pohľad) | `antigravity_review` alebo `reviewer` s `model: "haiku"` |
| architektúra, fyzika, rozhrania medzi systémami, finálna kontrola diffov | koordinátor sám | koordinátor sám |

- Pri `ANTIGRAVITY_KVOTA`, `PRESMERUJ NA CLAUDE`, `PAUZA_STUDIA` alebo nedostupnom MCP prejde práca Antigravity na Claude podľa bodu L3. Pri vyčerpanom Claude prejde na Antigravity podľa bodu L2.
- **NEdeleguj:** úpravu v súbore, ktorý máš v kontexte, otázku zodpovedateľnú z kontextu, zmenu pod ~30 riadkov, nič, čo by si musel dlho vysvetľovať.
- Zadanie pre subagenta je krátke a samostatné: cieľ, súbory, obmedzenia, čo má vrátiť. Výsledok stručný, so `súbor:riadok`, bez kopírovania celých súborov. (Pravidlo „nepýtaj sa, rozhodni, uveď ‚Otázky a rozhodnutia‘“ majú agenti priamo vo svojom prompte; do zadania pre Antigravity ho pridaj jednou vetou.)
- Dvaja agenti (vrátane Antigravity) nikdy neupravujú ten istý súbor naraz. Engine (Unity/Godot) spúšťa naraz iba jeden agent, v Unity vždy cez `tools/unity_lock.ps1` (aj Antigravity a `implementer`).
- **Pravidlá pre Antigravity MCP (`mcp__antigravity__*`):**
  - Iba modely rodiny **Gemini**, nikdy Claude/Anthropic ani GPT. Model nevyberaj, nechaj predvolený (`artist` a `review` Neon High, `tester` a `task` Neon Medium). Bridge ho podľa kvóty sám zníži alebo beh odmietne (bod L3). Výnimka: `-xhigh` iba na komplexné 3D/vizuálne posúdenie.
  - Vždy absolútny `working_directory` = koreň repa hry. `allow_engine=true` iba keď treba Blender alebo Unity batchmode a Unity nebeží.
  - Na podúlohu max 1 hlavné + 1 opravné volanie (cez `conversation_id` z hlavičky odpovede). Potom zastav a vráť stav.
  - Výstup max 25–30 riadkov + `súbor:riadok`. Antigravity nikdy necommituje, diff kontroluje a commituje koordinátor.
  - Dlhé behy sa nerušia kvôli dĺžke. Bridge každých 5 min meria aktivitu a zastaví beh iba pri 30 min nečinnosti (`ZASEKNUTÉ`) alebo po poistke 8 h (`POISTKA`). Po `ZASEKNUTÉ` neopakuj rovnaké zadanie: zúž ho alebo rozdeľ.

## D) Veľká úloha (L), skill `plan-big-task`
1. Vytvor plán `docs/plans/YYYY-MM-DD-<tema>.md`: cieľ, dotknuté systémy, kroky (checkboxy), riziká, ako overiť. Plán prežije aj `/clear`.
2. Ukáž plán v 5–10 riadkoch a pokračuj bez čakania. Na súhlas čakaj iba vtedy, keď plán siaha na zoznam „Nikdy nemeniť bez súhlasu“ v `AGENTS.md`.
3. Rozdeľ ho na samostatné kroky a pri každom napíš, kto ho robí podľa tabuľky v bode C (a aktuálneho režimu z bodu L). Nezávislé kroky, ktoré nesiahajú na rovnaké súbory, môžu bežať paralelne.
4. Po každom kroku skontroluj diff a v pláne odškrtni hotové.
5. Review celého diffu na konci robí koordinátor. Pri veľmi rozsiahlych zmenách ho doplní `reviewer` (Sonnet), v režime ŠETRENIE `antigravity_review` (bod C).
6. Pri zásadných architektonických rozhodnutiach si vyžiadaj second opinion (`antigravity_review`, pri formálnom handoffe bod G).
7. Ak sa úloha nestihne v jednej session: aktualizuj plán a `docs/PROJECT_STATE.md`, commitni a odporuč `/clear`. Ďalšia session pokračuje podľa plánu.

## E) Šetrenie tokenov
- Hľadaj cez grep alebo glob a čítaj iba potrebné rozsahy súborov.
- Neotváraj `.meta`, `.import`, `Library/`, `Temp/`, `Logs/`, `.godot/`, scény, prefaby ani binárky, ak to nie je nutné.
- Výstupy príkazov skracuj (`| Select-Object -First N`, `--oneline`, `-q`).
- Odpovedaj stručne, bez opakovania zadania.
- `docs/PROJECT_STATE.md` drž krátky (max ~60 riadkov). Staré položky presúvaj do `docs/HISTORY.md`.
- Jedna dávka úloh = jedna session. Ak sa kontext zaplní, ulož stav (plán, `docs/PROJECT_STATE.md`), commitni a odporuč `/clear`.

## F) Koniec každej úlohy, skill `finish-task` (platí aj bez neho)
1. Overenie podľa sekcie „Ako testovať“ v `AGENTS.md`, **primerane zmene** (nič navyše):
   - iba docs/texty → bez testov,
   - kód mimo simulácie → kompilácia + EditMode,
   - simulácia/fyzika (`Runtime/`, adaptér vozidla) → navyše PlayMode baseline / `SimHarness`,
   - vzhľad → progress snapshot (ak už bežal QA so screenshotmi, `-SkipRun`),
   - viac úloh v jednej dávke → testy spusti raz na konci dávky, nie po každej S úlohe. Review veľkého diffu iba pri L úlohe, raz na konci.
   - **Unity:** kto spúšťa a kto číta log, určuje tabuľka v bode C. Vždy cez `tools/unity_lock.ps1`, na pozadí, logy do `E:\Temp` (upratuje ich bod O).
   - **Godot:** headless kontrola alebo testy podľa `AGENTS.md`.
   - Inak napíš presný postup testu v editore (max 5 krokov).
1b. **Build hry na testovanie (povinné na konci každého zadania alebo dávky)**, keď sú všetky úlohy zadania hotové, overené a zlúčené v main: urob hrateľný build podľa sekcie „Build na testovanie“ v `AGENTS.md` (Unity cez `tools/unity_lock.ps1`, na pozadí; kto ho spúšťa, určuje bod C). Build je vždy z aktuálneho main. Ak sekcia v `AGENTS.md` chýba, nájdi spôsob buildu v projekte, doplň sekciu a až potom builduj.
   - Počas pauzy štúdia build nerob: zapíš do `docs/PROJECT_STATE.md` riadok `ČAKÁ NA BUILD (pauza štúdia)`, commitni a v zhrnutí to uveď. Build urobí hneď po pauze táto alebo najbližšia session (bod B2).
   - Ak bol build alebo test zmrazený pauzou a po nej skončí chybou alebo nedokončený, spusti ho raz znova (zmrazenie nie je chyba kódu).
   - Ak build zlyhá, oprav príčinu (bod K: max 3 pokusy). Inak to daj ako `BLOKOVANÉ` na prvý riadok zhrnutia.
   - V záverečnom zhrnutí uveď **cestu k spustiteľnému súboru** a 3–5 vecí, ktoré má používateľ v hre vyskúšať.
2. Commit s jasnou správou (conventional commits). Commit robí iba koordinátor. Ak hook pri štarte aktualizoval proces, zahrň aj tie súbory.
3. Aktualizuj `docs/PROJECT_STATE.md`, pri rozhodnutí aj `docs/DECISIONS.md` a pri L úlohe plán.
4. Push na GitHub (nikdy nie force).
5. Uprac po sebe (nič navyše, plán a stav sa nikdy nemažú): dočasné súbory a výstupy, ktoré táto úloha vytvorila mimo repa (logy, merania v `E:\Temp`, A/B adresáre buildov). Vlastný worktree po zlúčení do main a pushi odstráň (`git worktree remove`, `git branch -d`). Zvyšok rieši týždenné upratovanie (bod O).
6. Napíš 2–3 riadky: čo je hotové, aké rozhodnutia si urobil, čo treba otestovať a odporúčanie `/clear`.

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
2. Vyplň `AGENTS.md` (fakty o hre) vrátane sekcií „Ako testovať“, „Build na testovanie“ a „Referencie (Producent)“ a `docs/PROJECT_STATE.md` (začiatočný stav). Ak hra bude mať výstupy mimo repa (buildy, merania), pridaj `.cleanup.json` (bod O).
3. Ak treba, urob `git init` a `git lfs install`. Potom commit `chore: init project with studio process` a `gh repo create <meno> --private --source . --push`.
4. Zapíš hru do štúdia:
   `powershell -NoProfile -ExecutionPolicy Bypass -File ..\new-game.ps1 -Path . -Register -RepoUrl <url>`
   (doplní `games.json` a `.gitignore` štúdia). Potom v `..` commitni a pushni štúdio.
5. Ak má hra dostávať nočného Producenta, vytvor naplánovanú úlohu `<hra>-producer-nightly` (kópia promptu z rally, iná cesta). Potom pokračuj pôvodnou úlohou používateľa.

## J) Koordinácia viacerých úloh
1. Ak zadanie obsahuje viac úloh, najprv ich vypíš ako zoznam (task list alebo checkboxy). Pri každej uveď veľkosť (S/M/L) a typ: kód / Unity / grafika.
2. Poradie je od najjednoduchšej po najzložitejšiu:
   - najprv S, potom M, nakoniec L,
   - pri rovnakej veľkosti ide najprv čistý kód (bez enginu), potom úlohy, ktoré potrebujú engine (editor, batchmode, testy, screenshoty).
3. Kto čo robí: podľa tabuľky v bode C a režimu z bodu L.
4. Paralelne smú bežať iba agenti (vrátane Antigravity), ktorí nesiahajú na rovnaké súbory a nespúšťajú naraz engine (bod C).
5. Koordinátor si prečíta sekciu „Otázky a rozhodnutia“ agentov, rozhodne a podľa potreby pošle max 1 pokračovanie alebo opravu.
6. Po každej úlohe: kontrola diffu a commit. Testy a build iba raz na konci dávky (bod F1, F1b), okrem úlohy, na ktorej výsledku závisí ďalšia (vtedy aspoň kompilácia).

## K) Strážca behu (zacyklenie, zaseknutie, dĺžka)
- **Časový odhad:** pri zaradení úlohy (bod B4) pripíš odhad: S ≈ 15 min, M ≈ 45 min, L po krokoch ≈ 60 min na krok. Odhad slúži na kontrolu, nie ako limit.
- **Dlhé príkazy** (Unity, testy, snapshoty, buildy > ~2 min) spúšťaj na pozadí (`run_in_background`) a medzitým rob inú nezávislú prácu. Nepolluj v krátkych intervaloch.
- **Kontrolný bod každých ~30 min** behu úlohy alebo dlhého príkazu (stačí pri najbližšom návrate z nástroja):
  1. Beží ešte? Rastie log? (`tools/unity_lock.ps1 -Status` ukáže `running=` a `logAge=`.)
  2. Je beh stále potrebný a primeraný zmene (bod F1)?
  3. **Beh, ktorý postupuje (log rastie, pribúdajú výsledky), sa nikdy nezastavuje kvôli dĺžke**, nech trvá koľko treba. Zastav ho iba vtedy, keď je zaseknutý (log ticho > 30 min a proces nič nerobí) alebo zjavne zbytočný (rieši už vyriešenú vec, testuje nezmenený kód). Vtedy ho ukonči (`TaskStop` / proces cez lock), zapíš dôvod do `docs/DECISIONS.md` a pokračuj inou prácou.
  4. Ak beh trvá oveľa dlhšie než odhad, iba to uveď v záverečnom zhrnutí (čo a prečo), nech sa nabudúce dá zrýchliť.
- **Zacyklenie:** rovnaká chyba 2× po sebe → zmeň prístup (iná hypotéza, menší krok). Krok, ktorý zlyhá 3×, zastav, označ ho `BLOKOVANÉ` v pláne / `docs/DECISIONS.md` (čo sa skúšalo, posledná chyba) a pokračuj ďalšou úlohou. Subagentovi pošli max 1 opravu, rovnako ako Antigravity.
- **Bez zbytočnej práce:** žiadna analýza „pre istotu“, žiadne opakované testy bez zmeny kódu, žiadny review malých diffov cez iného agenta.

## L) Kvóty a rozdeľovanie práce (Claude Max + Google AI Pro)
Cieľ: **práca sa nikdy nezastaví a žiadny limit sa nevyčerpá**. Claude Max sa má naplno využívať, Gemini je vzácnejší. Namiesto zastavenia sa práca presúva medzi agentmi a modelmi.

**1. Kontrola stavu** (na začiatku dávky úloh a pri každom kontrolnom bode z bodu K, nič navyše):
- Claude: `get_usage` (ak je dostupné): 5h okno `F` %, týždeň `W` %, a `E` = koľko % týždňa už uplynulo (7 dní mínus `resetsIn`).
- Gemini: riadok `[Kvóta Gemini | …]` z poslednej odpovede Antigravity, inak `mcp__antigravity__antigravity_usage` (nič nemíňa).

**2. Režim Claude** (koordinátor ostáva vždy Sonnet, mení sa iba model subagentov a rozdelenie práce podľa tabuľky v bode C):
| Režim | Kedy | Čo robiť |
|---|---|---|
| **PLNÝ VÝKON** | `W` < `E` − 5 a `F` < 70 | Claude naplno: paralelní Claude agenti (max 3), `implementer` smie na ťažký krok dostať `model: "opus"`, po zadaní berie aj P3 z backlogu. |
| **NORMÁL** | inak | stĺpec „PLNÝ VÝKON / NORMÁL“ v bode C, bez Opus, max 2 paralelní Claude agenti. |
| **ŠETRENIE** | `W` > `E` + 10 alebo `F` > 70 | stĺpec „ŠETRENIE“ v bode C: testy, review a ohraničené úlohy idú na Antigravity (ak nie je v `PRESMERUJ`), `reviewer` s `model: "haiku"`, max 1 paralelný Claude agent. |
| **ŠETRENIE+** | `F` > 85 alebo `W` > 90 | koordinátor iba koordinuje a kontroluje diffy. Jednoduché zmeny robí `implementer` s `model: "haiku"`, ohraničenú prácu `antigravity_task`. Bez paralelných Claude agentov. Po každom kroku commit. |
| **VYČERPANÉ** | `F` ≥ 95 alebo `W` ≥ 98 | hneď ulož stav: plán, `docs/PROJECT_STATE.md` (čo je hotové, ďalší krok, čas resetu z `get_usage`), WIP commit a push. Zvyšné ohraničené kroky plánu, ktoré nepotrebujú rozhodovanie, pošli `antigravity_task` (ak Gemini nie je v `PRESMERUJ`), skontroluj diff a commitni. Potom session ukonči so zhrnutím. Ďalšia session (aj naplánovaná) pokračuje podľa plánu po resete. |

**3. Režim Gemini** (stráži ho bridge sám, koordinátor iba reaguje):
- Bridge rozdelí zvyšok týždňa rovnomerne na dni do resetu a podľa dnešnej spotreby zníži úroveň modelu (`NORMÁL` → `ŠETRENIE` max `-medium` → `ŠETRENIE+` `-low` pre tester/task).
- Posledných 10 % týždňa je rezerva pre tvoje priame príkazy „cez Antigravity“.
- Keď vráti `ANTIGRAVITY_KVOTA` / `PRESMERUJ NA CLAUDE`, práca **nestojí**, iba sa odovzdá Claude:
  - `artist` → `implementer` (vizuál over screenshotom alebo snapshotom, obrázky prečíta koordinátor),
  - `tester` → koordinátor spustí Unity cez `tools/unity_lock.ps1` na pozadí a log zhrnie `explorer`,
  - `review` → `reviewer`,
  - `task` → `implementer` alebo `explorer`.
  - Uveď to v zhrnutí. Antigravity skús znova až pri ďalšej úlohe.
- Priamy príkaz používateľa „cez Antigravity“: volaj s `user_requested=true`. Pri nízkej kvóte beží na lacnejšom modeli, ale beží.

**4. Keď sú tesné oba:** nespomaľuj prácu zastavením, ale veľkosťou krokov: jeden agent naraz, menšie kroky, Haiku a `-low` modely, testy iba na konci dávky. Keď sú **vyčerpané oba** (Claude `VYČERPANÉ` a Gemini `PRESMERUJ`), urob iba uloženie stavu z riadku VYČERPANÉ a skonči; nič sa nestratí a práca pokračuje po prvom resete.

**5.** Rozhodnutie o režime zapíš jedným riadkom do záverečného zhrnutia (napr. `Režim: NORMÁL (F 40 %, W 35 %, E 50 %), Gemini NORMÁL`).

## M) Pauza štúdia (používateľ potrebuje celý výkon PC, napr. hra)
- **Keď používateľ napíše „pauza“, „pauzni“, „idem hrať“ a podobne**, koordinátor hneď spustí `powershell -NoProfile -ExecutionPolicy Bypass -File E:\GameStudio\pause.ps1` (s `-Hours N`, ak povedal dĺžku) a jednou vetou potvrdí. Na „koniec pauzy“ spustí `pause.ps1 -Off`. Pauzu nikdy nezapína ani nevypína sám od seba.
- `pause.ps1` **zmrazí všetko ťažké**, čo štúdio spustilo: Unity (aj kompilátory shaderov), Blender, Antigravity, `dotnet` buildy a ich podprocesy. Nemíňajú CPU, GPU, disk a nevydávajú zvuk. Skrytý strážca zmrazí aj každý ťažký proces, ktorý sa počas pauzy spustí. Po pauze všetko pokračuje presne tam, kde stálo (`-Hours` skončí samo).
- Počas pauzy (hook vypíše `PAUZA ŠTÚDIA`, alebo `pause.ps1 -Status` vráti exit 1) smie Claude robiť iba **veľmi ľahkú prácu**:
  - úpravy textu, kódu a docs, plánovanie a čítanie,
  - nič nespúšťa: žiadne Unity, Blender, buildy, testy, snapshoty, Python nástroje, prehliadač ani okná,
  - žiadne notifikácie ani zvuky (`PushNotification` nepoužívaj), žiadni paralelní agenti, najviac 1 subagent naraz,
  - Antigravity nevolá vôbec (pauza zmrazí `agy`; bridge vráti `PAUZA_STUDIA`). Čítanie a review robí Claude,
  - overenie a build odloží na koniec pauzy (`ČAKÁ NA BUILD`, bod F1b) a v zhrnutí napíše, čo treba ešte spustiť.
- Producent sa počas pauzy preskočí. Watchdog bridge čas pauzy nepočíta ako zaseknutie.

## N) Producent a backlog (automatická „pravá ruka“)
- Producent (skill `producer-review`) beží podľa plánu (napr. v noci) ako samostatná session. Číta testy, `progress/` screenshoty, stav projektu a referencie (YouTube, reálne zábery, iné hry). Píše **iba** nový súbor `docs/backlog/inbox/YYYY-MM-DD-producer.md`, nič necommituje, nespúšťa engine a pri pauze sa preskočí. Preto môže bežať súbežne s inou prácou. Beží **každý deň** (predvolene 3:00), týždenný súhrn pridá v nedeľu.
- **Koordinátor na začiatku session** (po bode B2): ak sú v `docs/backlog/inbox/` súbory, zlúči ich do `docs/BACKLOG.md` (bez duplicít, s prioritou P1–P3), spracované súbory presunie (`git mv`) do `docs/backlog/processed/` (nemaže, používateľ sa na ne môže odvolávať) a commitne (`docs: merge producer backlog`).
  - Položky „Na rozhodnutie používateľa“ idú do `docs/DECISIONS.md` ako `ČAKÁ NA SÚHLAS` (bod A).
- Keď používateľ nezadá úlohu (napr. naplánovaná session „pokračuj“) alebo dokončí zadanú dávku a session má ešte priestor, koordinátor berie položky z `docs/BACKLOG.md` zhora: P1, potom P2. P3 iba v režime Claude `PLNÝ VÝKON`. Pred každou položkou skontroluj režim (bod L). Zásahy do smeru hry nikdy bez súhlasu.
- **Pokyny používateľa cez Producenta** (`docs/backlog/inbox/*-user-orders.md`) sú priamy príkaz používateľa: položky `SCHVÁLENÉ` majú prednosť pred celým backlogom a robia sa v poradí, v akom ich používateľ uviedol. `ZAMIETNUTÉ` sa z backlogu vyradia. `Rozhodnutia používateľa` sa zapíšu do `docs/DECISIONS.md`, čím sa zodpovedajúce `ČAKÁ NA SÚHLAS` uzavrú.
- Návrhy Producenta sú názor, nie príkaz. Koordinátor ich posúdi a nezmyselné vyradí s jednou vetou dôvodu.

## O) Upratovanie disku (aby zbytočne nepribúdali GB)
- Týždenne (nedeľa 5:00) beží naplánovaná úloha `studio-cleanup`, ktorá spustí `E:\GameStudio\tools\cleanup.ps1 -Apply` a vypíše správu v chate. Ručne: bez `-Apply` je to iba prehľad (nanečisto).
- **Maže iba to, čo už preukázateľne netreba:**
  - staré logy, výsledky testov a medzisúbory buildov priamo v `E:\Temp` (iba koreň, > 14 dní), videoklipy Producenta v `E:\Temp\yt` (> 7 dní), nepoužití kandidáti assetov v `E:\Temp\asset-inbox` (> 30 dní). Limity sú parametre `cleanup.ps1`,
  - worktree, ktoré sú zlúčené do main, čisté a nečinné > 2 dni, a lokálne vetvy zlúčené do main (`git branch -d`, história ostáva),
  - Git LFS objekty, ktoré sú overene na GitHube a nepotrebujú ich posledné commity (`git lfs prune --verify-remote`),
  - staré výstupy buildov a meraní podľa `<hra>\.cleanup.json` (chránené adresáre sú v `keep`).
- **Nikdy nemaže:** nič, čo je v gite (plány v `docs/plans`, `PROJECT_STATE`, `HISTORY`, `DECISIONS`, `BACKLOG`, handoffy, `progress/`), worktree s necommitnutými zmenami alebo commitmi mimo main, nezlúčené vetvy, lock súbory a nič mladšie ako limit. Takéto položky iba vypíše ako „Ponechané“. Koordinátor ich pri najbližšej session dokončí (commit a merge) alebo zapíše do `docs/DECISIONS.md`, prečo ostávajú.
- Počas pauzy sa upratovanie preskočí.
- Nová hra: ak má mimo repa výstupy (buildy, merania), pridaj do koreňa `.cleanup.json` (`outputDirs`: `path`, `keep`, `olderThanDays`).
