# AGENTS.md – regler for udvikling, byg, test og udgivelse

Gælder for hele repoet `leifibsen/testapp1`. Alle ændringer – af mennesker og af
AI-agenten (Vibe Code) – følger reglerne her. Reglerne opdateres, når der læres noget
nyt; denne fil er projektets fælles hukommelse.

## 1. Projektet

- Ny app: web-app til browseren **og** Android-APK af samme funktionalitet.
- Backend: **Supabase** (Postgres + Auth). Databasen ligger **ikke** i dette repo.
- Web-deploy: GitHub Pages via GitHub Actions. APK: GitHub Releases via tag.
- [Udfyldes: hvad appen konkret gør, målgruppe, eventuel hjemmeside-URL.]

## 2. Struktur

| Sti | Indhold | Rolle |
|---|---|---|
| `index.html` m.fl. | Web-app-kilde (statisk HTML/CSS/JS) | Browseren |
| `app/` | Kompileret web-build af mobilappen | Genereret af CI – redigeres aldrig manuelt |
| `mobile/` | Mobil-app-kilde (kilde-overlay) | Kilde til APK'en |
| `data.js` | Datalag | **Alle** backend-kald samles her (se regel 4) |
| `.github/workflows/` | CI | `deploy-pages.yml`, `build-apk.yml` |
| `AGENTS.md` | Dette regelsæt | Projektets hukommelse |

Byg-output i git undtages `app/` m.fl. kun, når CI lægger det der – kilde og byg
adskilles altid.

## 3. Konventioner

- Brugertekster og fejlbeskeder: **norsk (nb)**. Kodekommentarer: dansk/norsk.
- Design-tokens (farver, typografi, afstande) defineres ét sted (CSS `:root`-variabler)
  og genbruges overalt – ingen hardkodede farver.
- En afvist forretningsregel vises som **besked**, ikke som fejl. Fejl vises altid med
  forståelig norsk tekst – aldrig rå tekniske stakke.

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
  [udfyld applicationId]) og udgives som **GitHub Release** – aldrig manuelt, aldrig i git.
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

- [Tom fra start. Hver fundet fejl skrives her med rodårsag og den regel, der forhindrer
  gentagelse – fx kom base-href-reglen i regel 7 af en reel fejl.]
