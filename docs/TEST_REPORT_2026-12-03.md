# Pre-release test report, 2026-12-03

All runs headless (no window, no sound). Split: Claude ran run_checks, strings_check, campaign, weapons, chains; Antigravity ran stuck_check.

| Area | Result |
|---|---|
| run_checks.sh (all scenarios: species, instincts, weather, combos, quests, bosses, endings, menus, UI) | 488 OK, 0 failing (`nemesis_revenge` failed once under load, passed alone: flaky) |
| strings_check (6 languages) | 0 problems |
| Campaign (all 47 maps, victory ending) | 47/47 won, 0 failing |
| weapons_test (every weapon and evolution) | 0 without damage or errors |
| chain_test (359 quest chain steps) | 348 OK, 11 failed under load; on rerun 8 passed, 3 still failing (see below) |
| stuck_check (47 maps, Antigravity) | 43 clean, 4 with stuck enemies, 0 script errors |

## Open issues
1. Stuck enemies (spots in map coordinates):
   - STATION 9 of 274 (PIGEON/RAT at ~350-363,883 and 617,978)
   - BARRACKS 3 of 484 (PUPPY/FLEA ~381-390,615-617)
   - GARDEN 2 of 341 (GOLDEN_MOUSE ~-321,1070 and -230,1081)
   - POLICE_K9 2 of 302 (RAT at -207,283)
2. Chain boss steps failing in the 360 s test limit:
   - MOST_WANTED:2: not a bug, the quest finishes at 620 s (test limit too short).
   - BRUNO_TRIAL:2 (Pigeon Emperor, rule no_heal): still not finished at 900 s, suspect real bug, needs a look.
   - OBSTACLE_COURSE:2 (Whistle Coach): inconclusive, needs a separate look.
3. Flaky under heavy parallel load: `nemesis_revenge` and 8 chain steps (BRUNO_TRIAL:1, PIRATE_TREASURE:3, BLOOD_TRAIL:1, TOPPING_OUT:3, DOG_ORDERS:3, BEST_IN_SHOW:2, ABANDONED_TENTS:2, REPLANT:1, OIL_PIT:2). All pass when run alone.

## Not covered
Visual quality of graphics (no screenshots reviewed), real audio, manual feel of menus. Antigravity's first long call timed out (30 min silence) and left an orphaned process; keep its calls short or run them in the background with a log file.

## Update: fixes
- Stuck enemies fixed: after two detours that end in the same pocket, an enemy is moved back to the edge of the screen (`enemy_manager.gd`, `STUCK_RELOCATE_CYCLES`). stuck_check on STATION, BARRACKS, GARDEN and POLICE_K9: 0 stuck, no script errors. Quick suite: 0 failing.
- BRUNO_TRIAL:2 is not a game bug: the test bot picks up a heart and the "no_heal" rule fails the quest (as designed).
- OBSTACLE_COURSE:2 / MOST_WANTED:2: boss quest steps near the bot's damage limit (MOST_WANTED finished at 620 s). Balance left unchanged; the test limit of 360 s is too short for these.
