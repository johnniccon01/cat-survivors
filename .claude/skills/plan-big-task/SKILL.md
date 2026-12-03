---
name: plan-big-task
description: Postup pre veľkú úlohu (L) - nový systém, refaktor, fyzika, ťažký bug, veľa súborov. Vytvorí plán v docs/plans, ukáže ho a pokračuje bez čakania; prácu rozdelí podľa bodu C procesu.
---

# Veľká úloha (L)

Pravidlá sú v bode D procesu (`.ai/STUDIO_PROCESS.md`), kto čo robí v bode C, režim kvót v bode L.

1. Fakty z neznámeho kódu zisti cez `explorer` (Haiku). Nečítaj celé repo.
2. Vytvor `docs/plans/YYYY-MM-DD-<tema>.md`:
   ```markdown
   # <Téma>
   Stav: rozpracovaný | hotový | ČAKÁ NA SÚHLAS
   ## Cieľ
   ## Dotknuté systémy a súbory
   ## Kroky
   - [ ] 1. ... (kto: koordinátor / implementer / explorer / antigravity_artist / ...)
   ## Riziká
   ## Ako overiť
   ```
3. Ukáž plán v 5–10 riadkoch a **pokračuj bez čakania**. Na súhlas čakaj iba pri zozname „Nikdy nemeniť bez súhlasu“ v `AGENTS.md` alebo pri zmene celého projektu (bod A, `ČAKÁ NA SÚHLAS`); nezávislé kroky medzitým rob.
4. Po každom kroku skontroluj diff, odškrtni krok a commitni.
5. Na konci review celého diffu (bod D5), potom skill `finish-task`.
6. Ak sa úloha nestihne: aktualizuj plán a `docs/PROJECT_STATE.md`, commitni, odporuč `/clear`.
