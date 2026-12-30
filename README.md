# The Recomputed Stages of Stonehenge (IntCal20 · v4.3)

A self-contained, zero-backend static web package containing the full narrative paper, two interactive timeline explorers, six high-DPI publication charts, six open CSV datasets, and the reproducible C#/PowerShell IntCal20 Bayesian MCMC engine—built on **[chronology.sarsen.org](https://chronology.sarsen.org/) Version 4.3**.

## Package Contents
- `index.html` — Web monograph edition of *The Recomputed Stages of Stonehenge* (with sticky TOC, light/dark toggle, click-to-zoom figures, and print-to-PDF layout)
- `explorer.html` — 20-Monument Preseli & Wessex Interactive Timeline Explorer (with Zero-Curation toggle, Preseli filter, model switches, and Z/Y curation slider)
- `stonehenge-models.html` — Stonehenge M1–M7 stage comparison & landscape SPD explorer
- `charts/` — Six 300-DPI publication PNG charts (`fig1`–`fig6`)
- `data/` — Six open CSV datasets (41 monument posteriors, 36 Preseli v4.3 dates, 7 Stonehenge models, 6 curation tests, 25 ordering probabilities, and two-engine triangulation benchmark)
- `code/` — `Calibrator.cs`, `StonehengeMCMC.cs`, and PowerShell MCMC scripts
- `paper/stonehenge_recomputed_stages_paper.md` — Full archival Markdown manuscript

## Free Hosting Deploy Options ($0)

### Option A: GitHub Pages (Recommended for `*.sarsen.org` alongside `chronology.sarsen.org`)
1. Push this folder to a GitHub repository (e.g., `TimDaw37/stonehenge-recomputed-stages` or a `/stages/` subfolder of `wessex-neolithic-dates`).
2. In **Settings → Pages**, set **Source** to `Deploy from a branch` (`main` / `/ (root)`).
3. Optional: add a `CNAME` file containing `stages.sarsen.org` and point a DNS `CNAME` record to `timdaw37.github.io`.

### Option B: Google Firebase Hosting (Free Spark Tier — Custom Domain + HTTPS)
```bash
npm install -g firebase-tools
firebase login
firebase init hosting   # select existing/new project, public dir = ".", single-page app = No
firebase deploy
```
*(A ready-to-use `firebase.json` is already included in this folder.)*

### Option C: Local / Offline Preview
Double-click `index.html` in any browser—all charts, CSV downloads, and navigation work locally with no web server required.
