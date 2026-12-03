---
name: asset-sourcing
description: Hľadanie a sťahovanie licenčne čistých assetov (hlavne zvuky, aj textúry, modely, fonty) a nápadov z GitHubu. Kontrola licencie, staging mimo repa, registrácia licencie pri importe. Použi vždy, keď sa do hry má dostať niečo cudzie.
---

# Licenčne čisté assety a nápady

Cieľ: lepšie zvuky a assety z cudzích zdrojov, ale **vždy legálne použiteľné v komerčnej hre**. Keď si licenciou nie si istý, asset nepoužívaj.

## 1. Licencie
| Povolené | Podmienka |
|---|---|
| CC0, Public Domain, Unlicense | nič, aj tak zapíš zdroj |
| CC-BY 3.0 / 4.0 | uviesť autora (credits + register) |
| MIT, BSD, Apache-2.0, zlib | priložiť text licencie a copyright |
| SIL OFL (fonty) | priložiť licenciu |
| Pixabay Content License, Sonniss GDC Game Audio Bundle | iba ako súčasť hry, nie samostatne. Pri Sonniss zapíš verziu bundlu. |
| Kúpené (Unity Asset Store a pod.) | EULA predajcu, necommitovať do verejného repa |

**Zakázané:** NC (nekomerčné), ND, „free for personal use“, chýbajúca alebo nejasná licencia, ripy z hier a filmov, YouTube audio, zvuky z iných hier a AI generátory bez jasných komerčných práv.
**Na rozhodnutie používateľa** (zapíš do návrhov, nepoužívaj): CC-BY-SA, GPL a LGPL pri assetoch alebo kóde (copyleft).

## 2. Kde hľadať
- **Zvuky:** Freesound.org (filter licencie CC0/CC-BY), Sonniss GDC bundles, Pixabay Sounds, OpenGameArt (skontroluj licenciu každého súboru), Kenney (CC0).
- **Textúry a materiály:** ambientCG, Poly Haven (CC0).
- **Modely:** Poly Haven, Kenney (CC0). Sketchfab iba s CC0/CC-BY a so skontrolovaným pôvodom (žiadne ripy).
- **GitHub (nápady aj assety):** open-source hry žánru, audio enginy (napr. granulárna syntéza motora), shadery. Licenciu repa (`LICENSE`) aj konkrétneho súboru over pred použitím.

## 3. Bezpečnosť sťahovania
- Sťahuj iba **dátové súbory** (wav, ogg, flac, mp3, png, jpg, exr, tga, fbx, obj, gltf, ttf/otf, txt/md/zip s nimi).
- **Nikdy nespúšťaj** stiahnuté skripty, exe ani inštalátory. Z GitHubu kód iba čítaj kvôli nápadom. Ak ho chceš prevziať, prepíš ho do nášho kódu a pri permisívnej licencii uveď autora.
- `.blend` otváraj iba s vypnutým autorun skriptov (`blender --disable-autoexec`).
- Zip rozbaľ do nového prázdneho priečinka.

## 4. Staging (mimo repa)
- Kandidáti idú do `E:\Temp\asset-inbox\<hra>\YYYY-MM-DD-<téma>\`. Nikdy nie priamo do repa.
- Ku každému súboru patrí riadok v `SOURCE.md` v tom istom priečinku:
  `súbor | URL zdroja | autor | licencia + URL licencie | dátum stiahnutia | poznámka (čo s tým)`
- Max ~20 súborov a ~200 MB na jedno hľadanie. Staging sa po 30 dňoch maže (`tools/cleanup.ps1`).

## 5. Import do hry (iba koordinátor alebo `implementer` podľa zadania)
1. Over licenciu ešte raz na stránke zdroja.
2. Skopíruj súbor do repa (audio do priečinka zvukov hry, pozri `AGENTS.md`).
3. Text licencie ulož do `docs/licenses/` (ak tam ešte nie je) a záznam pridaj do registra assetov hry (napr. `docs/ThirdPartyAssets.md`, pri zvukoch aj `docs/audio/AUDIO_MANIFEST.md`) a pri CC-BY aj do credits.
4. Commit s registráciou v tom istom commite. Asset bez záznamu v registri sa nesmie commitnúť.
