# HANDOFF – overdragelse til nyt Vibe Code-projekt

Dette dokument giver en ny Vibe Code-session (i et nyt projekt knyttet til
`leifibsen/testapp1`) alt baggrunden, den behøver. Læs også `AGENTS.md` – den er
projektets regelsæt og læses automatisk.

## 1. Nuværende status (ved overdragelsen)

- **Version:** `261220d` (fælles for web + APK). Seneste release:
  **[v261220d](https://github.com/leifibsen/testapp1/releases/tag/v261220d)** med
  `TestApp1-261220d.apk` (45 MB).
- **Web live:** https://leifibsen.github.io/testapp1/ – to faner:
  - **Spil:** kryss og bolle mod computeren (X), tre niveauer (let/middel/svær-minimax),
    stilling i `localStorage`.
  - **NFC:** Web NFC-skanning (Chrome på Android) – serienummer (håndterer telefoner
    der ikke oplyser UID), NDEF-tekst/URI-poster, tomme brikker.
- **APK:** Flutter-kilde-overlay i `mobile/` (kun `lib/main.dart` + `pubspec.yaml`),
  NFC via `flutter_nfc_kit ^3.7`, NFC-tilladelse injiceret af CI med `sed`.
  applicationId låst: **`dk.leifibsen.testapp1`**.
- **Backend:** ingen endnu. Supabase er planlagt (repo-secrets `SUPABASE_URL`/
  `SUPABASE_KEY` + datalag `data.js` iflg. AGENTS.md §4) – ikke påbegyndt.
- Spillets logik findes i **to implementeringer** (web: vanilla JS; APK: Dart) –
  hold dem i synk (AGENTS.md §1).

## 2. Automatiserede flows (virker, rør ikke ved uden grund)

| Handling | Resultat |
|---|---|
| Merge PR til `main` | `deploy-pages.yml` deployer web + `build-apk.yml` bygger APK-artefakt (version aflæses fra `appVersion` i `mobile/lib/main.dart`) |
| Tag `v<version>` pushes fra **brugerens egen konto** | APK bygges og lægges automatisk på GitHub Release |
| Live-verificering efter deploy | curl af version/stier – outputtet er det eneste bevis |

## 3. Begrænsninger og de manuelle trin

- Sessionens GitHub App-token har kun **Actions: read** → agenten kan **ikke**
  dispatche eller re-køre workflows (HTTP 403). Brugeren kan give app'en
  Actions: write i GitHub-indstillingerne, hvis det skal automatiseres væk.
- **Udgivelse af release:** brugeren opretter tag `v<version>` via
  *Releases → Draft new release → Create new tag on publish*. App-pushede tags
  udløser **ikke** workflows – det skal være fra brugerens egen konto.
- GitHub Releases kan ikke oprettes af agenten (sandbox-politik).
- Pages er aktiveret én gang for alt (Source: GitHub Actions).

## 4. Faldgruber der allerede er kost (jf. AGENTS.md §10)

1. Pages skulle aktiveres manuelt første gang (fixet – genopstår ikke).
2. `const antal` fjernet men stadigt brugt → Dart-kompilerfejl i CI. Ret **brugen**,
   ikke bare definitionen.
3. `flutter_nfc_kit` 3.7 har **ikke** `ndefRead`/`NDEFRecord` – brug
   `readNDEFRawRecords()` (hex-payload) + egen dekodning (se `_postTekst` i
   `mobile/lib/main.dart`).
4. Glemte import af pakken man bruger → kompilerer fint lokalt i hovedet, ikke i CI.

## 5. Idéer til næste trin (uafklaret ved overdragelsen)

- NFC-**skrivning**: omskriv gamle brikker til ny URL (MIFARE Ultralight – kan
  skrives; testapp1 skannede fx en gammel DigJim-brik der pegede på gamle sitet).
- Supabase: projekt + secrets + datalag (fx spilstatistik eller brik-registrering).
- Flere spilfunktioner: to spillere, turnering, historik.

## 6. Startprompt til den første session i det nye projekt

```
Arbejd videre på testapp1 (leifibsen/testapp1).
Læs AGENTS.md (regelsæt) og HANDOFF.md (status og begrænsninger) først.
Nuværende version: 261220d. Seneste release: v261220d.
Arbejdsgang: vibe/<opgave>-branch → PR → merge → CI bygger web + APK-artefakt.
Udgivelse af ny version: brugeren opretter tag v<version> via GitHub UI
(agenten kan ikke dispatche workflows eller oprette releases).
```
