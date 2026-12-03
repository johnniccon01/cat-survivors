---
name: handoff
description: Formálne odovzdanie otázky alebo review inej AI z .ai/AI_TEAM.md (Antigravity cez MCP, Codex, Copilot, Gemini CLI) cez súbor docs/handoffs. Použi pre second opinion na zásadnú architektúru.
---

# Handoff inej AI (bod G procesu)

1. Z `.ai/AI_TEAM.md` vyber AI podľa roly. Predvolene **Antigravity** cez `mcp__antigravity__antigravity_review` (absolútny `working_directory` = koreň repa).
2. Vytvor `docs/handoffs/YYYY-MM-DD-<tema>-<ai>.md`:
   ```markdown
   # <Téma> → <AI>
   ## Zadanie
   ## Kontext
   (súbory, commity, krátky popis; nie celé súbory)
   ## Otázky
   1. ...
   ## Odpoveď
   (vyplní druhá AI)
   ## Záver
   (vyplní Claude: čo z odpovede preberáme a prečo)
   ```
3. Zavolaj AI iba na čítanie: Antigravity cez MCP, iné cez CLI, ak existuje (`Get-Command codex -ErrorAction SilentlyContinue`), napr. `codex exec "Prečítaj docs/handoffs/<súbor> a AGENTS.md. Odpovedz na otázky. Nič nemeň."`. Odpoveď skráť a zapíš do sekcie Odpoveď.
4. Ak žiadna AI nie je dostupná automaticky, prompt na skopírovanie (max ~10 riadkov) daj iba do záverečného zhrnutia a nečakaj na odpoveď.
5. Odpoveď posúď (je to názor, nie príkaz), sám rozhodni, vyplň Záver a pokračuj. Používateľa sa nepýtaj.
