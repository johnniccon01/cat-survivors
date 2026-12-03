---
name: finish-task
description: Ukončenie úlohy alebo dávky - overenie primerané zmene, povinný build hry na testovanie, commit, docs/PROJECT_STATE.md, push, upratanie a krátky záver. Postup je bod F procesu.
---

# Koniec úlohy (bod F procesu `.ai/STUDIO_PROCESS.md`)

0. Pauza? `powershell -NoProfile -ExecutionPolicy Bypass -File E:\GameStudio\pause.ps1 -Status` (exit 1 = pauza): nič nespúšťaj, zapíš `ČAKÁ NA BUILD (pauza štúdia)` do `docs/PROJECT_STATE.md` a pokračuj bodom 3.
1. **Overenie** podľa „Ako testovať“ v `AGENTS.md`, iba primerane zmene (F1). Unity vždy cez `tools/unity_lock.ps1`, na pozadí, logy do `E:\Temp`. Kto spúšťa a kto číta log: bod C.
2. **Build na testovanie** (F1b, povinný na konci zadania/dávky): podľa „Build na testovanie“ v `AGENTS.md`, z aktuálneho main. Pri zlyhaní max 3 opravy, potom `BLOKOVANÉ`.
3. **Commit:** iba súvisiace súbory (nikdy `git add .`), conventional commits. Ak hook aktualizoval proces, pridaj aj tie súbory.
4. **Docs:** `docs/PROJECT_STATE.md` (max ~60 riadkov, staré do `docs/HISTORY.md`), `docs/DECISIONS.md` pri rozhodnutí, plán pri L úlohe.
5. **Push** (nikdy force).
6. **Uprac** dočasné súbory tejto úlohy mimo repa a vlastný zlúčený worktree (F5).
7. **Záver** 2–3 riadky: čo je hotové, rozhodnutia, režim kvót, **cesta k buildu a 3–5 vecí na vyskúšanie**, odporúčanie `/clear`. `ČAKÁ NA SÚHLAS` / `BLOKOVANÉ` na prvý riadok.
