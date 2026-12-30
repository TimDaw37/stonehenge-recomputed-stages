# The Recomputed Stages of Stonehenge (IntCal20 · v4.3)

An open, zero-CDN static web package containing the recomputed IntCal20 chronology of Stonehenge's five stages, supported by 20 Preseli and Wessex monuments, two interactive timeline explorers, six 300-DPI PNG charts, six open CSV datasets, raw MCMC output logs, and the C#/PowerShell Bayesian MCMC engine—built on **[chronology.sarsen.org](https://chronology.sarsen.org/) Version 4.3**.

## Package Contents
- `index.html` — Condensed web edition of *The Recomputed Stages of Stonehenge* (zero external requests, responsive mobile layout, click-to-zoom figures, full reference list, and print-to-PDF stylesheet)
- `explorer.html` — Zero-CDN 20-Monument Preseli & Wessex Interactive Timeline Explorer (Zero-Curation toggle, Preseli filter, Stonehenge/Silbury/West Kennet switches, Z/Y curation slider)
- `stonehenge-models.html` — Zero-CDN Stonehenge published vs. IntCal20 models (including Option B1), landscape synchronization, and SPD explorer
- `assets/explorer.css` — Local self-contained stylesheet for both explorers (no Tailwind CDN required)
- `paper/stonehenge_recomputed_stages_paper.md` — Full archival Markdown manuscript (~5,500 words, 37 references)
- `charts/` — Six PNG charts (`1720–1760 px` wide, `300 DPI` metadata: `fig1`–`fig6`)
- `data/` — Six open CSV datasets (41 monument phases, 36 Preseli v4.3 entries, 7 Stonehenge models, 6 curation tests, 25 ordering probabilities, and two-engine triangulation benchmark)
- `inputs/` — Open v4.3 catalogue inputs (`dates.csv` and `pairings.csv` from `chronology.sarsen.org`, CC BY 4.0)
- `code/` — `Calibrator.cs`, `StonehengeMCMC.cs`, and all 8 path-neutralized PowerShell MCMC scripts (`run_models.ps1`, `run_landscape.ps1`, `run_bluestone_options.ps1`, `run_wessex_part1.ps1`, `run_wessex_part2.ps1`, `run_wessex_clean.ps1`, `run_all_fresh.ps1`, `run_preseli_v43.ps1`)
- `logs/` — All 8 raw MCMC output logs (UTF-8)
- `LICENSE` — CC BY 4.0 licence and source-data attribution notice

## Reproducing the MCMC Runs
1. Download the official **IntCal20** curve from `https://intcal.org/curves/intcal20.14c` and save it as `inputs/intcal20.14c` (not redistributed in this repository).
2. On Windows PowerShell 5.1+ (.NET Framework 4.8), run any script directly from `code/`, for example:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\code\run_bluestone_options.ps1
   powershell -NoProfile -ExecutionPolicy Bypass -File .\code\run_all_fresh.ps1
   powershell -NoProfile -ExecutionPolicy Bypass -File .\code\run_preseli_v43.ps1
   ```
3. *Note on triangulation:* The Python/Numba benchmark column in `data/triangulation_two_engine.csv` (`python_gibbs_mcmc_intcal20`) summarizes an independent external recalculation not authored inside this repository; all C# posteriors in this study are reproduced directly by the scripts in `code/`.

## Viewing Offline or Deploying ($0 Static Hosting)
- **Offline / Local:** Double-click `index.html`, `explorer.html`, or `stonehenge-models.html` in any browser. All styling, charts, and downloads work 100% offline with zero external network requests.
- **GitHub Pages:** Push to a GitHub repository and enable **Settings → Pages → Deploy from `main` / `/ (root)`** (optional `CNAME` for `stages.sarsen.org`).
- **Google Firebase Hosting (Spark free tier):** A ready-to-use `firebase.json` is included; run `firebase init hosting` (public dir `.`) followed by `firebase deploy`.
