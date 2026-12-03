# AI tím

Spoločné pravidlá pre všetky AI sú v `AGENTS.md` a `.ai/STUDIO_PROCESS.md`. Odovzdávanie práce ide cez `docs/handoffs/` (bod G procesu).

| Meno | Rola | Kedy použiť | Prístup | Auto volanie | Číta pokyny |
|---|---|---|---|---|---|
| Claude Code (Sonnet) | team leader, hlavný developer (koordinátor) | vždy, riadi prácu | `claude` (Claude Code) | – | `CLAUDE.md` → `.ai/STUDIO_PROCESS.md`, `AGENTS.md` |
| ChatGPT / Codex | second opinion: architektúra, review | zásadné rozhodnutia, veľké diffy | `codex exec "<prompt>"` alebo ručne cez prompt | áno, iba ak je nainštalované `codex` CLI, iba čítanie | `AGENTS.md` |
| GitHub Copilot | rýchle úpravy v editore, voliteľne review | drobnosti počas písania kódu v editore | VS Code; `copilot -p "<prompt>"` | nie | `.github/copilot-instructions.md` → `AGENTS.md` |
| Gemini | voliteľný druhý názor | podľa potreby | `gemini -p "<prompt>"` alebo ručne | áno, iba ak je nainštalované `gemini` CLI, iba čítanie | `GEMINI.md` → `AGENTS.md` |
| Google Antigravity (Gemini 4) | grafik/3D špecialista (`antigravity_artist`), QA tester a analyzátor logov (`antigravity_tester`), second opinion reviewer (`antigravity_review`), on-demand worker (`antigravity_task`) | grafika, 3D/Blender, Unity testy a dlhé logy, review veľkých diffov, vždy keď používateľ povie „cez Antigravity“ | MCP server `antigravity` (`mcp__antigravity__*`), vždy s absolútnym `working_directory` koreňa repa | áno | zadanie v prompte, `AGENTS.md` |

## Pravidlá
- CLI iných AI (`codex`, `gemini`, `copilot`) dostanú iba úlohu na čítanie alebo review. Nič neupravujú a necommitujú.
- Výnimka: **Antigravity cez MCP** smie pri `antigravity_artist`, `antigravity_tester` (s `allow_fixes=true`) a `antigravity_task` (`read_only=false`) upravovať súbory zo zadania a spúšťať testy, Blender a Unity (Unity vždy cez `tools/unity_lock.ps1`). `antigravity_review` je vždy iba na čítanie.
- Antigravity nikdy necommituje. Diff vždy skontroluje a commitne Claude koordinátor.
- Antigravity používaj výhradne s modelmi **Gemini** (predvolené Neon High/Medium). Nikdy Claude/Anthropic ani GPT modely a žiadny fallback na Opus. Kvótu stráži bridge (`[Kvóta Gemini | …]`, `antigravity_usage`). Pri `ANTIGRAVITY_KVOTA` platí fallback na Claude podľa bodu L procesu.
- Na podúlohu max 1 hlavné volanie + max 1 retry (`conversation_id`), výstup max 25–30 riadkov + `súbor:riadok`.
- Doplnenie alebo opravu k výstupu Antigravity pošli v ďalšom volaní s `conversation_id` z hlavičky jeho odpovede.
- Pred volaním CLI AI Claude overí, či CLI existuje (`Get-Command codex`). Ak neexistuje, pripraví prompt na skopírovanie.
- Výstup inej AI je názor. Rozhoduje koordinátor (Claude), bez otázok používateľovi.

## Ako pridať novú AI
1. Pridaj riadok do tabuľky vyššie v štúdiu (`process/.ai/AI_TEAM.md`): rola, kedy, prístup, auto volanie, pokyny.
2. Ak AI číta vlastný súbor s pokynmi, pridaj ho do `process/` (napr. `process/XYZ.md`). Súbor má byť krátky a odkazovať na `AGENTS.md` a `.ai/STUDIO_PROCESS.md`.
3. Zvýš `process/VERSION`, commitni a pushni štúdio. Potom spusti `sync-process.ps1`, alebo sa hry aktualizujú samy pri ďalšom otvorení.
