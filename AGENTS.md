# AGENTS.md – regler for udvikling, byg, test og udgivelse

Gælder for hele repoet `leifibsen/testapp1`. Alle ændringer – af mennesker og af
AI-agenten (Vibe Code) – følger reglerne her. Reglerne opdateres, når der læres noget
nyt; denne fil er projektets fælles hukommelse.

## 1. Projektet

- **Kryss og bolle** – spilleren (X) mot datamaskinen (O) med tre vanskelighedsgrader
  (lett = tilfeldig, middels = 70 % minimax, vanskelig = full minimax).
- To faner i appen: **Spil** og **NFC** (skanning af NFC-brikker). Web: Web NFC
  (Chrome på Android; håndterer telefoner der ikke oplyser serienummer). APK:
  `flutter_nfc_kit`; NFC-tilladelsen injiceres i CI med `sed` i det scaffoldede manifest
  (skal gentages, hvis manifestet engang lægges i repoet som overlay).
- Web-app først, **ingen backend ennå** – Supabase (Postgres + Auth) kommer senere; da
  legges repo-secrets `SUPABASE_URL`/`SUPABASE_KEY` til og datalaget (`data.js`) opprettes.
- Web-deploy: GitHub Pages via GitHub Actions. APK: GitHub Releases via tag
  (`build-apk.yml`, kilde-overlay i `mobile/`).
- Spillets logikk finnes i **to implementasjoner** (web: vanilla JS; APK: Flutter/Dart) –
  hold dem i synk ved endringer i regler eller vanskelighetsgrader.

## 2. Struktur

| Sti | Indhold | Rolle |
|---|---|---|
| `index.html` | Web-app: fanene Spil + NFC (statisk HTML/CSS/JS) | Browseren |
| `mobile/` | Flutter-kilde-overlay (lib, pubspec) til **TestApp1.apk** | Android-appen |
| `.github/workflows/` | CI | `deploy-pages.yml` (Pages), `build-apk.yml` (APK) |
| `AGENTS.md` | Dette regelsæt | Projektets hukommelse |

**applicationId er låst**: `dk.leifibsen.testapp1` (fra `--org dk.leifibsen
--project-name testapp1` i CI). Ændres det, kan APK'en ikke installeres som opdatering.

Byg-output i git undtages `app/` m.fl. kun, når CI lægger det der – kilde og byg
adskilles altid.

## 3. Konventioner

- Brugertekster og fejlbeskeder: **dansk (da)**. Kodekommentarer og interne navne: dansk/norsk.
- Design-tokens (farver, typografi, afstande) defineres ét sted (CSS `:root`-variabler)
  og genbruges overalt – ingen hardkodede farver. Kontrast skal være høj nok til dårligt
  lys: mørk tekst på lys baggrund, tydelige kantfarver på aktive elementer.
- Layout: **telefonformat** (app-kort på max ~380 px, `dvh`-baseret højde, `viewport-fit=cover`)
  – samme størrelse som fremtidens APK/WebView, så web-versionen er reference-layoutet.
- En afvist forretningsregel vises som **besked**, ikke som fejl. Fejl vises altid med
  forståelig dansk tekst – aldrig rå tekniske stakke.

## 4. Datalag – invariant

- UI'et kender **kun funktionerne i datalaget** og de objekter, de returnerer. Ingen side
  kalder Supabase direkte, kender tabel-/kolonnenavne eller bygger REST-URLs.
- Alle fejl kastes som en samlet fejltype med norsk brugertekst.
- Skiftes backend (fx til Azure), skrives kun datalaget om – UI'erne er urørte.

## 5. Versionsregel

- Format: **`v<yymmdd><x>`** – `x` = løbende bogstav (a, b, c, …) inden for samme dag.
- **Én fælles version i alle dele samtidig** (web, mobil, datalag) – inkl. cache-busterne
  (`?v=`) i `<script>`-tags, som ellers let slæber efter med gamle numre.
- Bump-PR merges **før** tagget. Tag `v<version>` push → CI bygger APK + GitHub Release.
- Build-nummer afledes deterministisk af tagget og går **aldrig** baglæns.

## 6. Secrets og Supabase

- Nøgler står **aldrig** i koden: koden bruger placeholders (`__SUPABASE_URL__` /
  `__SUPABASE_KEY__`); værdierne bor udelukkende i repo-secrets.
- CI injicerer dem ved build og **fejler med det samme**, hvis et secret mangler eller er
  tomt.
- Ingen service-/private-nøgler i repoet – nogensinde. Sikkerheden ligger i RLS i
  Supabase.

## 7. Byg, deploy og udgivelse

- Deploy **kun** via `deploy-pages.yml` (Pages-kilde = GitHub Actions) ved merge til main.
- **Base-stien i web-builds skal matche Pages-stien** (fx `--base-href /testapp1/app/`).
  En forkert base-sti får browseren til at hente kode fra et helt andet site – svært
  findelig fejl; værdien nævnes eksplicit her og ændres kun bevidst.
- APK bygges **kun** af `build-apk.yml` (kilde-overlay scaffoldes i CI, app-id låst:
  `dk.leifibsen.testapp1`) – **automatisk ved hver merge til main** (artefakt på run-siden,
  version aflæses fra `appVersion` i `mobile/lib/main.dart`) og ved tag `v<version>`, hvor
  APK'en automatisk lægges på **GitHub Release**. Ingen nøgler eller APK'er i git.
- Udgivelse af en ny version: opret tag `v<version>` **fra din egen GitHub-konto**
  (fx via Releases → Draft new release) – app-pushes udløser ikke tag-workflows, og
  sessionens app-token har kun Actions: read (kan ikke dispatche).
- Efter hver deploy verificeres det **deployede output** live (version, stier, indhold) –
  outputtet er det eneste bevis.

## 8. Test og verificering

- Inden merge: de snævreste relevante tjek først (smoke-test af ændret side, lint, build),
  derefter bredere.
- Efter deploy: live-tjek af den deployede version og de ændrede funktioner.

## 9. Git-arbejdsgang

- **Aldrig direkte push til `main`** – alt via `vibe/<opgave>-<suffix>`-branch → PR →
  godkendelse → merge → automatisk deploy.
- Kun de filer, opgaven ændrer, committes – ingen `git add -A`, ingen unrelated ændringer.
- Force-push kun på egne PR-branches med `--force-with-lease`.

## 10. Lærdom / faldgruber

- **Pages skal aktiveres manuelt én gang** (`Settings → Pages → Source: GitHub Actions`):
  GitHub App-tokenet kan ikke oprette sitet automatisk, så første deploy fejler i
  `configure-pages` med «Resource not accessible by integration». Efter aktivering
  re-kør deploy-manuelt fra run-siden (agenten kan ikke re-køre workflows).
- [Nye faldgruber skrives her med rodårsag og den regel, der forhindrer gentagelse.]
