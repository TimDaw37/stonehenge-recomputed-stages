# The Recomputed Stages of Stonehenge
### An Audited IntCal20 Bayesian Chronology Anchored by the Preseli Bluestones, the Wessex Landscape, and a Zero-Curation Stress Test

---

## Abstract

Stonehenge is the most intensively radiocarbon-dated prehistoric monument in the world, yet published chronologies still disagree on its building stages by **175 to 250 years**—even when drawing from the exact same laboratory measurements. Using the updated open radiocarbon catalogue **[chronology.sarsen.org](https://chronology.sarsen.org/) Version 4.3** (166 sites, 1,712 determinations, 797 claims, 4,404 reliability pairings, including 158 newly curated determinations across six Preseli bluestone sites in west Wales), we recompute **the five construction stages of Stonehenge on IntCal20** with a collapsed continuous-time Bayesian MCMC engine, anchor them against **20 synchronized Preseli and Wessex monuments (3850–1300 cal BC)**, validate our core Stonehenge posteriors against an **independent Python/Numba MCMC implementation**, and subject the prevailing assumption of bone and antler **"curation"** to a quantitative **Zero-Curation (“All Deposited Fresh”) stress test**.

Our audited synthesis establishes a revised, stratigraphically complete **Five-Stage Chronology of Stonehenge (Option B1, $A_{\text{overall}} = 117.0\%$)** and five headline conclusions:

1. **Model Structure Dwarfs Curve Drift:** Updating from IntCal09 to IntCal20 shifts most Stonehenge stage limits by only **5–10 years**, whereas stratigraphic attribution (such as whether Pit `WA 2448` dates the Sarsen Trilithons) shifts medians by **~176 years**.
2. **Stage 1 (`3010–2925 cal BC`, med `2969`) Follows Flagstones & Preseli Pulse 1:** On IntCal20 with `OxA-27086`, models placing the Aubrey Holes *before* the main ditch fail agreement (`40–53%`). Stonehenge's primary antler-dated ditch postdates Dorset's **Flagstones** enclosure by **+229 yr ($P=100\%$)** and **Carn Goedog's** peak dolerite quarrying (`3242→3160 cal BC`) by **+232 yr ($P=99.0\%$)**—yet Carn Goedog's west ditch closes on short-lived hazel (`OxA-35154`) at **`2919→2907 cal BC`** right as Stonehenge Stage 1 opens, while Carn Goedog's peak aligns synchronously (**−32 yr**) with Stonehenge's Welsh-isotope ditch-terminal cattle jaw (`OxA-4834`).
3. **Stage 2 Sarsens (`2564–2387 cal BC`, med `2521`) & Stage 3 (`2387–2242 cal BC`) Resolve the Bluestonehenge Paradox:** Stonehenge's Sarsen Circle and Trilithons rise inside a staggered Wessex mega-henge cascade (`Woodhenge Timbers 2615 → Mount Pleasant 2574 → Avebury 2532 → Stonehenge / Durrington / Marden 2521–2469`), immediately before **Wessex Bell Beakers arrive (`med 2434 cal BC`, $P=94.4\%$)**. Removing the Q and R Holes from Stage 2 into **Stage 3a (`2387→2291 cal BC`)** directly aligns the dismantling of **Bluestonehenge (`SF491`, med `2327`)** and the cutting of the **Avenue** with Q/R erection—followed by **Stage 3b Q-Hole slighting (`OxA-4901`, `2242`)** and **Stage 4 Final Bluestones (`2112` & `2095`)**, resolving why `OxA-4900` fails ($A=29\text{–}54\%$) if placed after Q-slighting.
4. **Stage 4 Final Bluestones (`2112` & `2095 cal BC`) Coincide with a Pan-Preseli Early Bronze Age Pulse (`2200–1940 cal BC`):** Version 4.3 reveals synchronized EBA bluestone activity across **Carn Menyn (`2192→1941`)**, **Craig Rhos-y-felin Terrace L115 (`2114→2051`)**, and **Carn Goedog (`2130–1895`)** right as Stonehenge's final Bluestone Circle and Horseshoe take shape—while **Stage 5a Z Holes (`1843`)** remain **79–86% likely older** than **Stage 5b Y Holes (`1566`)** even under extreme 150–200 yr antler curation.
5. **What Breaks Under Zero-Curation (“All Deposited Fresh”):** Forcing all bones and antlers to be deposited fresh **falsifies zero-curation outright** at **Fussell's Lodge** ($A$ crashes `139% → 49%`) and **Stonehenge `OxA-4900`** ($A=47\%$), yet reveals two statistically robust alternatives: a **two-phase Stonehenge ditch** whose initial cut (`3239→3110`, $A=90.6\%$) coincides with Carn Goedog and Flagstones, and an **open/recut Woodhenge ditch** (`2602→2400`, span 208 yr, **$A=99.9\%$**) that eliminates the mechanical paradox of quarrying chalk with brittle 200-year-old antler picks.

---

## 1. Introduction: Why Stonehenge Still Has Competing Clocks

Since Richard Atkinson's mid-twentieth-century excavations, Stonehenge's chronological framework has been rewritten at least seven times—from Cleal et al. (1995) and Bayliss et al. (1997), through Case (1997), Bronk Ramsey & Bayliss (2000), Marshall et al. (2012, Models 1–3), Darvill et al. (2012), and Willis et al. (2016), to Parker Pearson et al. (2020, 2022). Remarkably, nearly all of these syntheses draw on the same core suite of ~130 radiocarbon determinations from Stonehenge itself.

Why, then, do published timelines still shift Stonehenge's **Sarsen Trilithons** by nearly two centuries (`2503` vs. `2327 cal BC`), place **Bluestonehenge's dismantling** ~200 years out of step with Stonehenge's dated bluestone settings, debate whether the **Z and Y Holes** were dug together or three centuries apart, and diverge sharply over how the **Preseli bluestone quarries** in west Wales connect to Salisbury Plain?

Four structural drivers create almost all of the disagreement:
1. **Stratigraphic Attribution Choices:** Assigning a single contested feature—such as Pit `WA 2448` (`OxA-4839`, `BM-46`) or Bluestone Circle 40c (`OxA-4900`)—to one stage rather than another moves posterior medians by **150–200 years**, dwarfing the **~5–10 year** shift from updating IntCal09 to IntCal20.
2. **Legacy Laboratory & Context Contamination:** Unscreened 1980–1984 British Museum (`BM-`) determinations, pre-monument Old Land Surface (OLS) charcoal mixed into ditch-construction phases, and published table misprints (`UB-3789`, `OxA-4840`) distort phase boundaries if not systematically audited.
3. **Unexamined Taphonomic Shortcuts (“Curation” vs. “Residuality”):** Declaring inconvenient bones or antlers to be "curated heirlooms" or "residual" resolves poor agreement indices effortlessly—yet without independent osteological or stratigraphic proof, it risks turning Bayesian modelling into an unfalsifiable fudge.
4. **Site-by-Site Isolation:** Modelling Stonehenge in isolation hides decisive cross-regional constraints from **Preseli (west Wales)**, **Flagstones**, **Woodhenge**, **Durrington Walls**, **Bluestonehenge**, **Silbury Hill**, **Mount Pleasant**, and **Wessex Bell Beaker burials**.

This paper puts **Stonehenge's five recomputed stages** at the center of one unified **IntCal20** audit, showing step by step how each stage locks into—or is challenged by—its surrounding Welsh and Wessex chronology.

---

## 2. The Recomputed Five Stages of Stonehenge (IntCal20)

Running all published Stonehenge modelling traditions alongside five head-to-head bluestone architectural hypotheses (**Options A, B1, B2, C1, C2**) and our **Zero-Curation stress test (Test 2)** on a single IntCal20 engine (**Figure 2**; full model matrix in [stonehenge_models_comparison.csv](../data/stonehenge_models_comparison.csv)) yields our **Preferred Audited Sequence (Option B1, $A_{\text{overall}} = 117.0\%$)**.

![Figure 2: Competing Stonehenge Stage Models (3450–1450 cal BC) and Zoom on the Bluestonehenge–Stonehenge Alignment (2620–1880 cal BC)](../charts/fig2_stonehenge_models_bluestones.png)

### Master Summary: Recomputed Stages of Stonehenge (Option B1 Preferred vs. Key Alternatives)

| Stonehenge Stage | Core Architectural Elements & Key Dates | Audited IntCal20 95% HPD (cal BC) | Median (cal BC) | Model Fit ($A$) | Key Competing Model / Stress-Test Alternative |
|---|---|---|---|---|---|
| **Stage 1** *(Ditch & Cemetery)* | Main Ditch (5 `Sound` UB antlers + 3 TAQ; 4 terminal bones TPQ); Cremation Cemetery (30 individuals, incl. `OxA-27086`) | Ditch: **3010–2925**<br>Cremations: **3070–2950 → 2860–2750** *(uniform)* | **2969**<br>**3003 → 2825** | **118.7%** / 105.7% | **Zero-Curation Test 1B ($A=90.6\%$):** Fresh terminal bones = Dig 1 (`3239→3110`, coeval w/ Flagstones & Carn Goedog!) → Recut (`2970`). Trapezoid burials extend end to `2570–2345` (med `2500`). |
| **Stage 2** *(Sarsen Monument)* | Sarsen Circle (`UB-3821`) & Sarsen Trilithons (`OxA-4840`) **only** *(Q/R moved to Stage 3a)* | Start **2760–2470** → Transition **2480–2300** *(Circle `2575–2450`)* | **2564 → 2387**<br>*(Circle **2521**)* | **117.0%** | **Case M2 / Opt B2 ($A=115.8\%$):** Treating `UB-3821` & `OxA-4840` as residual TPQs fuses Sarsens + Q/R + BSH into one Chalcolithic surge (`2347→2295`). **Marshall M1:** Including `WA 2448` drags Trilithons to `2327` (−176 yr). |
| **Stage 3a** *(Bluestone Q/R & Avenue)* | **Bluestonehenge dismantled (`SF491`, med `2327`)** → **Q & R Double Circle** + **Avenue** + Pit `WA 2448` + Stonehole E | Transition **2480–2300** → **2345–2200** | **2387 → 2291**<br>*(`SF491` **2327**)* | **117.0%** | **Option A (Parker Pearson M3, $A=115.4\%$):** BSH dismantled into a Stage 3 central setting, leaving Q/R undated in Stage 2. |
| **Stage 3b** *(Q-Hole Slighting)* | Deliberate dismantling/slighting of Q-Hole (`OxA-4901`, pig humerus in top fill) | **2310–2140** | **2242** | **124%** | **Option C2 Stress Test:** Enforcing `OxA-4901` before Outer Bluestone Circle causes `OxA-4900` to **fail ($A=54\%$; $29\%$ in independent run)**! |
| **Stage 4** *(Final Bluestones)* | Outer Bluestone Circle (`OxA-4878`) & Inner Bluestone Horseshoe (`OxA-4877`); `OxA-4900` treated as residual TPQ | Start **2285–2055** → End **2195–1975** | **2181 → 2054**<br>*(`4878` **2112**, `4877` **2095**)* | **117.0%** | **Option C1 ($A=118.8\%$):** `OxA-4900` dates Bluestone Circle directly w/ BSH (`2324`) **only** by omitting the Q-Hole slighting constraint (`OxA-4901`). |
| **Stage 5a** *(Z Holes)* | Z Hole 29 primary antler (`OxA-4836`) | **2090–1780 → 1975–1595** *(fresh `2015–1745`)* | **1843** *(fresh **1875**)* | **114.3%** | **Curation Stress Test:** Even under extreme 150–200 yr mean antler curation ($\tau$), Z Holes remain **79.1–85.8% likely older** than Y Holes ($P(\text{coeval} \le 50\text{ yr}) \le 12.6\%$). |
| **Stage 5b** *(Y Holes)* | Y Hole 30 youngest stacked antler (`UB-3823`; `UB-3824`/`3822` curated TPQs, $T'=24.07$) | **1615–1515** | **1566** | **114.3%** | **Zero-Curation Test 2:** Treating all 3 entangled antlers in Y Hole 30 as fresh fits ($A=91\text{–}102\%$) only by holding the clean chalk pit open for **137 yr** (95%: 42–245 yr). |

---

## 3. Stage 1 (3010–2925 cal BC): The Ditch, Flagstones & Preseli Bluestone Pulse 1

### 3.1 Resolving the Ditch–Aubrey Hole Order on IntCal20
In Marshall et al. (2012, Model 1), early cremations from Aubrey Hole 32 were placed *prior* to the digging of Stonehenge's circular ditch. Recomputing this hypothesis on **IntCal20** with the high-precision cremation determination `OxA-27086` alongside the five `Sound` Belfast primary ditch antlers (`UB-3787, 3788, 3790, 3792, 3793`) causes the "Aubrey Holes pre-date Ditch" sequence to **fail agreement cleanly** (`AH32` $A = 40.1\%$, `Burial 007` $A = 52.9\%$). Instead, the audited primary ditch (`3010–2925 cal BC`, med **`2969 cal BC`**, $A_{\text{overall}} = 118.7\%$) opens Stage 1 and initiates Britain's largest Neolithic cremation cemetery (**3070–2950 → 2860–2750 cal BC**, med `3003→2825`, $A = 105.7\%$ under a uniform phase; see Section 9.2 for trapezoid end-date sensitivity). Immediately nearby, Woodlands Grooved Ware pits at **Bulford South** open slightly earlier (**3120–2940, med `3040`**, 83.1% before Stonehenge Ditch), while the **Longstones Enclosure** (`med 2931`) and **Cuckoo Stone** (`2915–2855`, med `2889`) bracket the closing decades of Stage 1.

### 3.2 Flagstones: Stonehenge's Confirmed Prototype (+229 yr Older)
Comparing Stonehenge Stage 1 directly against the circular ditched funerary enclosure at **Flagstones** (Dorchester, Dorset) settles their architectural priority conclusively:
- **Flagstones Ditch Build** (5 clean antlers + `ETH-95255` TAQ, $A = 83.4\%$): **3330–3120 cal BC (med `3194`)** — **+229 years older** than Stonehenge's primary ditch (95%: +138 to +368 yr, $P = \mathbf{100.0\%}$).
- **Flagstones Funerary End** ($A = 94.5\%$): **3235–3045 cal BC (med `3125`)** — closing **+160 years before** Stonehenge's ditch was dug ($P = \mathbf{99.6\%}$).

### 3.3 The Preseli Bluestone Bridge — Pulse 1 (`3470–2907 cal BC`) & The Waun Mawn Warning
Integrating all **158 Preseli determinations across six Pembrokeshire sites** from `chronology.sarsen.org` Version 4.3 ([preseli_bluestones_posteriors.csv](../data/preseli_bluestones_posteriors.csv); `preseli_v43_results.txt` (not included in this bundle)) demonstrates that Welsh bluestone extraction occurred in **two synchronized pulses separated by nearly a millennium** (**Figure 6**).

![Figure 6: Two-Pulse Preseli–Wessex Bluestone Bridge (3600–1850 cal BC) and Waun Mawn's 7,600-Year Stonehole Charcoal Scatter](../charts/fig6_preseli_to_stonehenge_bridge.png)

| Preseli Site & v4.3 Model | Key Lab Determinations (BP) | IntCal20 95% HPD (cal BC) | Median (cal BC) | Offset vs. Stonehenge Benchmark | $P(A > B)$ |
|---|---|---|---|---|---|
| **Craig Rhos-y-felin Neo Quarry + Silt** *(CRF-All, $A=91.1\%$)* | `OxA-30502`, `SUERC-46205` + hollow-way `OxA-35412/35151/35152` | First **3520–3420** → Last **3105–2915** | **3474 → 3045** | First **+464 yr** vs. SH St 1 (`2969`); Last **+41 yr** | **99.9%** / 67.4% |
| **Carn Goedog Peak Platform** *(CG-Seq Ph 1, $A=118.3\%$)* | `OxA-31820`, `31821`, `31822`, `35183` | First **3345–3110** → Last **3315–3080** | **3242 → 3160** | **+232 yr** vs. SH St 1 (`2969`); **−32 yr** vs. SH Welsh cow bones! | **99.0%** / 37.4% |
| **Carn Goedog Closing + West Ditch** *(CG-Seq Ph 2, $A=118.3\%$)* | `OxA-35182` oak + short-lived hazel **`OxA-35154`** (`4307±30`) | First **3010–2895** → Last **3005–2880** | **2919 → 2907** | **−92 yr** vs. SH St 1 Ditch Start *(closes right after SH St 1!)* | 4.0% *(96% younger)* |
| **Waun Mawn Anchors & Pit 45** *(v4.3 PRE-WM)* | `OxA-38433` (SH21), `OxA-38436` (SH37), Pit 45 `OxA-39634` (`4376±23`) | SH21 **3497–3346**; SH37 **3340–3030**; Pit 45 **3085–2913** | **3456 / 3224 / 2980** | SH37 **+209 yr** vs. SH St 1; Pit 45 **−27 yr** *(coeval w/ SH St 1)* | **97.8%** / 31.5% |
| **Carn Menyn EBA Socket F2 & Dolerite C7** *(PRE-CM-C02, $A=94.7\%$)* | `UBA-23208`, `22342`, `22344`, `21357`, `22343` (`22345` TPQ) | First **2295–2065** → Last **2035–1875** | **2192 → 1941** | **+46 yr** vs. **Stonehenge Stage 4 Final Bluestones** (`2112/2095`) | **70.1%** *(synchronous!)* |
| **Craig Rhos-y-felin EBA Terrace L115** *(PRE-CR-C03, $A=108.6\%$)* | `OxA-31779`, `31780` + overlying `SUERC-46206` | First **2200–2040** → Last **2130–1970** | **2114 → 2051** | **−36 yr** vs. **Stonehenge Stage 4 Final Bluestones** | **31.6%** *(synchronous!)* |
| **Carn Goedog EBA Pillar Recess** *(PRE-CG-C02)* | `OxA-31681` (`3629±29`, hazel, base of recess ctx 119) | **2130–1895** | **2000** | **−157 yr** vs. Stonehenge Stage 4 *(late EBA tail)* | 3.5% |

In **Pulse 1**, three critical connections anchor Stonehenge Stage 1:
- **Both Quarries Seal Right Around Stonehenge Stage 1:** At **Craig Rhos-y-felin**, newly added hollow-way alluvium dates (`OxA-35412`, `35151`, `35152`) seal the quarry around **`3045 cal BC`** (`+41 yr` before Stonehenge Stage 1); at **Carn Goedog**, short-lived hazel charcoal (`OxA-35154`) in the west ditch fill seals the quarry at **`2919→2907 cal BC`** (96% *after* Stonehenge's ditch was dug).
- **The Welsh-Isotope Cattle Jaw Synchrony (`~3240–3160 cal BC`):** Carn Goedog's peak spotted-dolerite platform (`3242→3160 cal BC`) pre-dates Stonehenge's primary antlers by **+232 yr ($P=99.0\%$)**, yet aligns to within **−32 yr ($P=37.4\%$)** of Stonehenge's four ditch-terminal cattle and red-deer bones (`OxA-4833..4842`)—including cattle jaw `SH-3929`/`OxA-4834`, whose tooth isotopes trace the animal directly to **Wales**—and **Flagstones (`3194 cal BC`)**. Either Welsh-Wessex contact around `3240–3160 BC` produced heirloom cattle relics curated for 250 years before burial in Stonehenge's `2969 BC` ditch, *or* Stonehenge's initial ditch cut occurred alongside Carn Goedog and Flagstones (Section 8).
- **The Waun Mawn 7,600-Year Taphonomic Caveat:** While Parker Pearson et al.'s (2021) two selected oak dates (`OxA-38433` `3456 BC`, `OxA-38436` `3224 BC`) and revised 2022 OSL (`3520–2940` / `3490–2870 BC`) bridge that interval, v4.3 shows that Waun Mawn's **31 stonehole charcoal determinations span >7,600 years (`8514–2058 BP`, `7595 cal BC – AD 20`)**: 23 residual Mesolithic/Early Neolithic fragments (including `7595–7525 BC` inside Stonehole 37's erection fill), 6 intrusive Bronze/Iron Age fragments (including Iron Age `SUERC-82810`, `354–125 BC` in Stonehole 37 erection!), and only 2 Middle Neolithic oaks—compounded by Bevins et al.'s (2022) geochemical critique and Darvill's re-appraisal (`PRE-WM-C03`). Non-stonehole **Pit 45** (`OxA-39634`, `3085–2913`) confirms human presence right at Stonehenge Stage 1 (`−27 yr`), but Waun Mawn's stonehole chronology cannot bear the same evidential weight as Craig Rhos-y-felin or Carn Goedog.

---

## 4. Stage 2 (2564–2387 cal BC): The Sarsen Monument Inside the Wessex Mega-Henge Cascade

Following a two-century lull across Wessex (`~2825–2660 cal BC`), Stonehenge enters its monumental stone phase (**Stage 2**). Our recomputation resolves two long-running Stage 2 debates and places the Sarsen Circle inside its exact regional wave (**Figure 3**).

![Figure 3: Stonehenge Stages 2–3 Inside the Third-Millennium Wessex Boom and Bell Beaker Hinge (2720–2150 cal BC)](../charts/fig3_megahenge_beaker_hinge.png)

### 4.1 Why the Sarsen Trilithon Controversy Is Purely a Modelling Choice
In Marshall et al. (2012), Model 1 included two antlers from Pit `WA 2448` (`OxA-4839`, `BM-46`) inside the Trilithon phase, pulling the Sarsen Trilithons down to **`2450–2210 cal BC` (med `2327`)**. Model 3 treated `WA 2448` as a later stone-removal/re-setting feature, moving the Trilithons up to **`2585–2400 cal BC` (med `2501–2503`)**—virtually simultaneous with the **Sarsen Circle (`UB-3821`, `2575–2450`, med `2521`; $P(\text{Circle} > \text{Trilithons}) = 61\%$)**. That **176-year gap** persists unchanged from IntCal09 to IntCal20: it is entirely a question of archaeological attribution, not calibration drift. Meanwhile, **Case (1997) / Option B2 ($A=115.8\%$)** demonstrates that only if *both* `UB-3821` and `OxA-4840` are dismissed as residual TPQs can the entire Sarsen monument shift down into the Chalcolithic (`2347→2295 cal BC`).

### 4.2 Stonehenge's Exact Place in the Staggered Wessex Mega-Henge Cascade
Once Old Land Surface TPQs and unreliable BM determinations are stripped across Wessex, the third-millennium boom unfolds not as one instantaneous event, but as a **staggered ~100-year south-to-north cascade**:
1. **The Timber Prelude (`2660–2600 cal BC`):** **Woodhenge's Timber Circles A–C** (`2665–2530`, med **`2615 cal BC`**, $A=103.8\%$) stand **+94 years before** Stonehenge's Sarsen Circle ($P = \mathbf{97.2\%}$; `99.5%` in our independent triangulation check), alongside Durrington's **MoD Post Alignments** (`med 2633`, $A=110.5\%$).
2. **Dorset & Avebury Lead:** **Mount Pleasant Henge Ditch** (clean AMS, $A=78.7\%$) opens first at **2645–2545 (med `2574`; 89.0% older than Stonehenge Sarsens, 78.1% older than Avebury)**, followed immediately by its **Palisade (`2558→2529`)** and **Site IV (`2515→2495`)**, and by **Avebury Henge Ditch** (`Gray 136` + `OxA-12557`, $A=109.8\%$, **med `2532–2527`; 71.2% older than or synchronous with Stonehenge Sarsens**).
3. **Salisbury Plain & Vale of Pewsey Erupt Together (`2530–2470 cal BC`):** **Stonehenge Stage 2 Sarsens (`2521`)**, **Durrington Walls Grooved Ware Village (`2507→2480`, bimodal `2575–2540` / `2510–2475`, $A=77.1\%$)** *(subject to the critical `p3k14c` context caveat in Section 9.2)*, **Marden Henge (`2505→2490`)**, and **Hatfield Barrow (`2479→2469`, $A=145.4\%$)** all fire synchronously—so tightly clustered on an IntCal20 wiggle that Durrington Village and Stonehenge's Sarsens cannot be strictly ordered ($P = 53\text{–}66\%$).
4. **Silbury Hill Follows Stonehenge Sarsens:** **Silbury Hill (Preferred Model B, $A=143.0\%$)** begins at **2505–2420 cal BC (med `2466`; 96.8% *after* Stonehenge Sarsens)** right as Durrington Walls village closes, and finishes its vast chalk mound **119 years later** at **2440–2275 (med `2344`)**—statistically synchronous with Stonehenge Stage 3a and Bluestonehenge dismantling ($P = 55.9\%$). *(Model A, retaining late antlers `Sample 2` [$A=60\%$] and `GrA-27331`, stretches Silbury to `2053 cal BC` [415 yr, $A=122.5\%$], better read as a discrete EBA capping event.)*

---

## 5. Stage 3 (2387–2242 cal BC): The Bell Beaker Hinge & Solving the Bluestonehenge–Q/R Paradox

### 5.1 Bell Beakers Arrive Right at the Stage 2 → Stage 3 Hinge (`2480–2380 cal BC`)
Our audited model of **16 dated Wessex Bell Beaker individuals** ($A = 95.5\%$) places Beaker arrival at **2535–2345 cal BC (68%: 2480–2380, med `2434 cal BC`)**. Within this horizon, the **Amesbury Archer** (`R_Combine` 3 dates, $T'=0.47$, **2455–2285, med `2350`**) is ~81 yr older than the **Stonehenge Archer** (`med 2286`, $P=79.8\%$) and ~90 yr older than his **Companion** (`med 2278`, $P=81.1\%$), while the **Boscombe Bowmen** primary burials span **`2414→2256 cal BC`**.

Pairwise ordering pins Beaker arrival squarely between Stonehenge's sarsen build and its Chalcolithic bluestone remodelling: Stonehenge's Sarsens stand **+94 years before** Beaker arrival ($P = \mathbf{94.4\%}$), while Beaker arrival precedes **Bluestonehenge dismantling** by **+98 years** ($P = \mathbf{89.4\%}$). Across Wessex, the exact same `2450–2250 cal BC` window triggers **Mount Pleasant Layer 5 Beaker sarsen-burning (`2443→2401`)**, **Silbury Hill completion (`2344`)**, **Durrington Pit Circle 8A (`2322`, 99.9% after the village)**, and (under Marshall et al.'s curated model) **Woodhenge's Henge Ditch (`2388`, 90.1% after Durrington village)**.

### 5.2 Solving the Bluestonehenge–Stonehenge Timing Paradox (Options A–C2)
Bluestonehenge (on the River Avon) presents a striking chronological puzzle: its dismantling—anchored by antler comb `SF491` and primary fills of Stoneholes A, C, and J (with `SUERC-26460` properly treated as a TPQ)—dates tightly to **2460–2210 cal BC (med `2394→2316`; `SF491` med `2327`, $A = 109.6\%$)**. That is **~200 years AFTER** Stonehenge Stage 2 Sarsens (`2521`), yet **~200 years BEFORE** Stonehenge's dated final Bluestone Circle (`OxA-4878`, `2112`) and Horseshoe (`OxA-4877`, `2095`).

Head-to-head testing of five architectural models (**Figure 2, Panel B**; `bluestone_options_results.txt` (not included in this bundle)) resolves the mismatch:

| Model Option | Architectural Hypothesis Tested | $A_{\text{overall}}$ | Stratigraphic & Statistical Verdict |
|---|---|---|---|
| **Option A** *(Parker Pearson 2020/22)* | BSH dismantled → Stonehenge Stage 3 central setting; `OxA-4900` residual TPQ | **115.4%** | Fits cleanly, but leaves the undated Q & R Holes marooned in Stage 2. |
| **Option B1** *(Preferred Complete)* | **St 2 Sarsens only (`2564→2387`) → St 3a Q/R Double Circle + Avenue + BSH (`2387→2291`) → St 3b Q-Slighting (`OxA-4901`, `2242`) → St 4 Final Bluestones (`2112`, `2095`)** | **117.0%** | **Highest stratigraphically complete fit.** Stones pulled from Bluestonehenge (`2327`) travel directly up the newly cut Avenue (`P=53.6%` synchronous) into the Q/R Double Circle, stand ~50–100 yr, and are slighted at `2242` before Stage 4! |
| **Option B2** *(Case 1997 M2 Unified)* | `UB-3821` & `OxA-4840` residual TPQs → **Sarsens + Q/R + Avenue + BSH fuse into one Chalcolithic surge (`2347→2295`)** → Q-Slighting (`2247`) → St 4 (`2114`) | **115.8%** | Statistically tied with Option B1, but requires dismissing both primary sarsen antlers as residual without physical proof. |
| **Option C1** *(Direct Circle, No Q-Slight)* | `OxA-4900` (`3865±50 BP`) dates Outer Bluestone Circle directly w/ BSH (`2324`); `OxA-4878` = later reset | *118.8%* | **Artificially high only by omitting Q-Hole slighting (`OxA-4901`).** |
| **Option C2** *(Stratigraphic Stress Test)* | Enforces stratigraphy: Q-Hole slighting (`OxA-4901`, `2266`) **BEFORE** Bluestone Circle (`OxA-4900` + `OxA-4878`) | **98.1%** | **`OxA-4900` FAILS ($A = 54\%$ ours; $A = 29\%$ independent engine)!** Proves `OxA-4900` cannot date the final Bluestone Circle if Q-slighting came first. |

**Option B1 ($A=117.0\%$)** thus provides the cleanest, most parsimonious resolution of Stonehenge Stage 3 without discarding primary sarsen dates or violating Q-hole stratigraphy.

---

## 6. Stages 4 & 5 (2200–1500 cal BC): Final Bluestones, Preseli Pulse 2 & The Z/Y Holes

### 6.1 Stage 4 Final Bluestones (`2112` & `2095 cal BC`) & Preseli Pulse 2 (`2200–1940 cal BC`)
Stonehenge's permanent **Stage 4 Outer Bluestone Circle (`OxA-4878`, med `2112 cal BC`, $A=105\%$)** and **Inner Bluestone Horseshoe (`OxA-4877`, med `2095 cal BC`, $A=112\%$)** emerge at **`2181 → 2054 cal BC`** (95%: `2285–1975`).

One of the most unexpected revelations of `chronology.sarsen.org` **Version 4.3** is that **all three Preseli bluestone quarries simultaneously light up during this exact Early Bronze Age window (`2200–1940 cal BC`)** (**Figure 6, Panel A**):
- **Carn Menyn Quarry (`12 dates`, `PRE-CM-C02`, $A = 94.7\%$):** Standing stone socket F2 (`UBA-23208`, `22342`, with `22345` as TPQ) and dolerite working floor C7 (`UBA-22344`, `21357`, `22343`) span **First `2295–2065` (med `2192`) → Last `2035–1875` (med `1941`)** — **+46 yr ahead of / synchronous with Stonehenge Stage 4 ($P = 70.1\%$)**.
- **Craig Rhos-y-felin EBA Terrace Layer 115 (`PRE-CR-C03`, $A = 108.6\%$):** Artificial terrace construction beneath the abandoned prone monolith (`OxA-31779`, `31780`, plus overlying `SUERC-46206`) spans **`2114 → 2051 cal BC`** — **−36 yr / dead-center synchronous with Stonehenge Stage 4 ($P = 31.6\%$)**.
- **Carn Goedog Pillar Recess (`PRE-CG-C02`):** Short-lived hazel (`OxA-31681`, `2130–1895 cal BC`, med `2000`) at the base of a pillar recess extends the same EBA Preseli horizon.

Whether this **Preseli Pulse 2** reflects renewed EBA ritual revisiting of ancestral stone sources or late-stage quarrying for Stonehenge's final bluestone rearrangement, its tight synchrony with Stonehenge Stage 4 is now an empirical fact of the v4.3 radiocarbon record.

### 6.2 Stage 5a (Z Holes, `1843 BC`) vs. Stage 5b (Y Holes, `1566 BC`): Antler Curation Sensitivity
Stonehenge's final earthwork rings—the **Z Holes** (`OxA-4836` in Z Hole 29, med `1843`; fresh `1875`, overlapping EBA reuse at Durrington Walls `1895→1787`) and the **Y Holes** (`UB-3823` in Y Hole 30, `1615–1515`, med `1566`)—lie **~301 years apart** under a fresh-antler assumption ($P = 100.0\%$). Because Y Hole 30's three stacked antlers themselves span **+200 years** (`UB-3824` vs. `UB-3823`, $T'=24.07$) and Woodhenge's ditch pile spans **+241 years** ($T'=31.8$), Bayliss et al. (1997) suggested Z Hole 29's single antler might also be curated, allowing Z and Y to be contemporary.

Convolving `OxA-4836` with an exponential curation prior $C \sim \text{Exp}(1/\tau)$ across $\tau = 0\text{–}200\text{ yr}$ (**Figure 5, Panel A**) tests that hypothesis directly:
- At **$\tau = 0\text{ yr}$ (fresh):** Z−Y gap = **+301 yr** (+163 to +453), $P(Z > Y) = \mathbf{100.0\%}$, $P(|Z-Y| \le 50\text{ yr}) = \mathbf{0.0\%}$.
- At **$\tau = 100\text{ yr}$:** Z−Y gap = **+215 yr** (−90 to +404), $P(Z > Y) = \mathbf{93.6\%}$, $P(\text{coeval} \le 50\text{ yr}) = \mathbf{6.9\%}$.
- Even at **$\tau = 150\text{–}200\text{ yr}$** (matching the maximum ~200 yr empirical pile spreads in Wessex): **Z Holes remain 79.1–85.8% likely older than Y Holes**, and contemporaneity within 50 years never exceeds **12.6%**. Stage 5a (Z) and Stage 5b (Y) are strongly favoured as separate Early-to-Middle Bronze Age interventions.

![Figure 5: Stonehenge Z/Y Hole Curation Sensitivity Curve and Headline Preseli–Wessex Ordering Probabilities](../charts/fig5_zy_curation_and_conundrums.png)

---

## 7. The Wider Regional Backbone: Twenty Preseli & Wessex Monuments (3850–1300 cal BC)

Placing Stonehenge's five stages inside the full audited **20-monument Preseli–Wessex panorama** (**Figure 1**; [wessex_master_posteriors.csv](../data/wessex_master_posteriors.csv)) clarifies three foundational regional bookends:

![Figure 1: Master Audited Preseli–Wessex Chronology Across Twenty Monuments and Five Epochs (IntCal20, v4.3)](../charts/fig1_wessex_master_timeline.png)

1. **Early Neolithic Predecessors (`3750–3350 cal BC`):** Long barrows open the sequence—**Fussell's Lodge** (clean Model 3, $A=139.0\%$: mortuary `3710–3645` [med `3663`] → barrow `3655–3630` [`3641`], **98.6% older** than Hambledon Main) and **Hambledon Hill South Long Barrow** (`3729→3369`, $A=98.1\%$)—followed by synchronous causewayed enclosures at **Windmill Hill** (`3648→3393`, $A=91.2\%$, excl. 21 unreliable) and **Hambledon Main** (`3610→3511`, $A=76.3\%$, excl. 19 unreliable; $P(\text{WMH} > \text{HMB})=55.6\%$), bridging directly into the **Greater & Lesser Stonehenge Cursuses** (`3483–3375`, $A=78.1\%$) right as **Craig Rhos-y-felin (`3474`)** opens in Wales.
2. **Debunked Preseli "Neolithic Henges":** Version 4.3 proves that two circular Pembrokeshire enclosures once suspected as Preseli Neolithic henges are far later: **Bayvil Farm** (`5 dates`, `1260–840 cal BC`) is a Late Bronze Age ring-fort, and **Castell Mawr** (`16 dates`, `775–105 cal BC`) is an Early–Middle Iron Age hillfort (with only a single Beaker/EBA layer `OxA-30510`, `2290–2045 cal BC`).
3. **The Unresolved 900-Year Rift at West Kennet Palisades:** Across all 20 audited monuments, **West Kennet Palisades** remains Britain's deepest unresolved chronological chasm (**+915 yr gap, $P = 99.9\%$**): **Bayliss et al.'s (2017) 21 oak sapwood dates** (`3510–3375 → 3315–3025`, med `3406→3180`, $A=71.3\%$) place it beside Flagstones and the Cursuses, whereas **Pollard et al.'s (2020) 7 primary packing bone/antler dates** (`2705–2325 → 2335–1975`, med `2491→2197`, $A=87.0\%$) achieve higher internal agreement (+15.7 pts) and align directly with West Kennet Grooved Ware (`2444→2217`) and Mount Pleasant's palisade.

---

## 8. Stress-Testing the Assumptions: Curation vs. Zero-Curation (“All Deposited Fresh”)

Whenever bones or antlers from a single Stonehenge or Wessex deposit fail statistical consistency, archaeologists routinely invoke **curation** or **residuality**. Yet skepticism is essential: fresh antler is resilient, whereas **dried antler becomes brittle within a few years** and cannot quarry solid Wessex chalk. To test where curation is genuinely proven versus where it masks viable alternatives, we re-ran our MCMC models forbidding *all* curation and TPQ downgrades (**Figure 4**; `all_fresh_results.txt` (not included in this bundle); [curation_vs_fresh_comparison.csv](../data/curation_vs_fresh_comparison.csv)).

![Figure 4: Audited Curated/TPQ Models vs. Zero-Curation ('All Deposited Fresh') Diagnostic](../charts/fig4_curation_vs_fresh.png)

| Zero-Curation Test | Audited Curated $A_{\text{overall}}$ | All-Fresh $A_{\text{overall}}$ | All-Fresh Dates (cal BC) | Implied Span | Verdict |
|---|---|---|---|---|---|
| **Test 4: Fussell's Lodge** *(All femurs fresh → Barrow)* | **139.0%** | **49.0% (CRASH)** | Start `3805–3660` → Barrow `3685–3630` | 69 yr (4–172) | **Hard falsification of 'All Fresh':** 3 weathered ancestral femurs crash (`OxA-13174` **$8\%$**, `GrA-28219` **$30\%$**, `OxA-12278` **$42\%$**). Curation proven. |
| **Test 1A: Stonehenge Ditch** *(1 Phase: 4 bones + 9 antlers)* | **118.7%** | **63.9% (Strained)** | `3235–2945` (`3080`) → `3005–2870` (`2933`) | 125 yr (9–289) | **Strained:** `OxA-4833` fails (**$39\%$**). One fresh digging event is untenable. |
| **Test 1B: Stonehenge Ditch** *(2 Phases: Fresh Bones → Recut Antlers)* | **118.7%** | **90.6% (PASSES)** | **Dig 1:** `3435–3035` → `3290–2995` (**`3239→3110`**)<br>**Recut:** `3007→2944` | ~130 yr gap | **Major alternative:** Aligns Stonehenge Dig 1 directly with **Carn Goedog (`3242→3160`)** & **Flagstones (`3194`)**—though subaerial weathering (Serjeantson 1995) and `OxA-4842`'s silt cut still favour curation. |
| **Test 1C: Stonehenge 7 UB Ditch Antlers** *(No dropping `3794`/`3789`)* | **118.7%** | **75.6% (Viable)** | `3110–2930` (`3014`) → `3005–2860` (`2930`) | **59 yr** (−27–147) | **Viable:** Episodic digging/maintenance over ~60 yr removes the need to drop `UB-3794`/`3789`. |
| **Test 2: Stonehenge Full Sequence** *(7 Phases, Zero TPQs)* | **117.0%** | **76.6%** | 1a `3244→3116`, 1b `3007→2932`, 2 `2571→2414`, 3 `2335→2276`, 4 `2217→2111`, Z `1953→1841`, Y `1751→1535` | **Y30 open 137 yr** | **`OxA-4900` STILL FAILS ($A=47\%$)** against Q-slighting; fresh Y Hole 30 requires an open pit for **137 yr** despite its clean unweathered chalk base. |
| **Test 3: Woodhenge Ditch Pile** *(All 6 antlers fresh)* | **97.4%** | **99.9% (PASSES!)** | First **`2602`** → Last **`2400`** (`2950–2500` → `2490–1985`) | **208 yr** (66–453) | **Reverses Marshall et al. (2024):** Ditch starts alongside timber rings (`~2615`) and remains open/recut ~208 yr, avoiding brittle 200-yr-old picks! |

**Bottom line:** Curation is demonstrably real at **Fussell's Lodge** and backed by weathering/stratigraphy at **Stonehenge's ditch terminals**, while **`OxA-4900`** fails stratigraphy regardless of curation. Elsewhere—especially **Woodhenge's ditch pile** and **Stonehenge's 7 primary ditch antlers**—multi-decade episodic digging or open-feature reuse is a statistically equal or superior alternative to curating brittle antlers.

---

## 9. Methodology, Independent Two-Engine Triangulation & Provenance Caveats

### 9.1 IntCal20 Engine & Reliability Screening
All models run on **IntCal20** (`intcal20.14c`; Reimer et al. 2020) via [Calibrator.cs](../code/Calibrator.cs) (verified to 0–1 yr against `chronology.sarsen.org`) and our collapsed continuous-time MCMC sampler [StonehengeMCMC.cs](../code/StonehengeMCMC.cs) (analytically integrating $\theta_i$ across continuous phase boundaries under Nicholls & Jones 2001 / Bronk Ramsey 2009a priors; 150k–300k iterations, 2-chain median convergence $\le 4\text{ yr}$). Determinations flagged `Not reliable` in `chronology.sarsen.org` v4.3 are excluded, and Old Land Surface charcoal is strictly modelled as TPQs.

### 9.2 Independent Cross-Engine Triangulation (C# vs. Python/Numba)
To ensure our recomputed Stonehenge stages are not artifacts of a single codebase, we triangulated our C# posteriors against an independent Python/Numba Gibbs+MH implementation (`chronoengine.py`, independently benchmarked on IntCal09 against 48 printed limits of Marshall et al. 2012 to **5 yr median / 10 yr max**; [triangulation_two_engine.csv](../data/triangulation_two_engine.csv)):

| Event / Parameter (IntCal20) | **This Study (C# Collapsed MCMC)** | **Independent Python/Numba MCMC** | Triangulation Verdict |
|---|---|---|---|
| **Sarsen Circle (`UB-3821`)** | `2575–2450` (med **2521**) | M1/M3 `2580–2470` (**2519–2520**); Joint **2512** | **1–2 yr match.** Engine-invariant. |
| **Sarsen Trilithons (M3 vs. M1)** | M3 **2501** vs. M1 **~2330** | M3 **2503** vs. M1 **2327** | **2–3 yr match.** Confirms 176-yr model shift. |
| **Stonehole E (`OxA-4838/4837`)** | `2495–2360` (med **2446**) | Joint `2495–2360` (med **2448**) | **2 yr match.** |
| **Z Holes (fresh) & Y Holes** | Z **1875**; Y **1566** (`1615–1515`) | Z **1874–1875**; Y **1568** (`1615–1515`) | **0–2 yr match.** |
| **Woodhenge Timbers & Ditch** | Timbers **2615** (`97.2%` > Sarsens); Ditch **2388** (`90.1%` > DUR) | Timbers **2624** (`99.5%` > Sarsens); Ditch **2398** (`98.3%` > DUR) | **9–10 yr match** (curated antler model). |
| **Durrington Settlement (35 dates)** | Bimodal `2575–2540` / `2510–2475` → `2560–2525` / `2490–2455` | Bimodal `2575–2540` (49%) / `2510–2470` (47%) → `2560–2520` / `2490–2450` | **Identical IntCal20 bimodal split.** |
| **Bluestonehenge Dismantling** | `2460–2210` (`SF491` **2327**) | Removed `2450–2270` (**2361**); **71.3%** < Avenue, **99.99%** < BS Circle | **Independently confirms Bluestonehenge paradox.** |
| **Stage 1 Ditch** *(Structural Divergence)* | 5 `Sound` antlers: `3010–2925` (**2969**, $A=118.7\%$) | 9-antler post-boundary node: `2980–2750` (**2878–2909**) | Explained ~60–90 yr gap: retaining `UB-3789` ($A=47\%$) & `UB-3794` ($A=51\%$) after `end_antlers` pulls ditch younger. |
| **Bluestone Circle (`OxA-4900`)** | Opt B1 (`4900` TPQ): **2112** ($A=117.0\%$) | Joint (`4900` in St 4 after `4901`): **2145** (**`OxA-4900` crashes $A=29\%$**, $A_{\text{overall}}=70\%$) | **Independent confirmation of our Option B1 diagnosis.** |

### 9.3 Four Mandatory Data-Provenance & Prior Caveats
1. **Durrington Walls `p3k14c` Context Deficit:** Thirty of the 35 Durrington Walls settlement dates in the portal derive solely from the `p3k14c` compilation (Bird et al. 2022) without published stratigraphic context descriptions.
2. **Published Table Misprints (`UB-3789` & `OxA-4840`):** Marshall et al. (2012) prints ditch antler `UB-3789` as `4430±18 BP` in its text table while modelling `4330±18 BP`; a misprinted `OxA-4840` shifts the Sarsen Trilithons by ~89 yr (`2503 → 2414`).
3. **Prior Sensitivity of Stonehenge's Last Cremation Burial:** While cemetery opening is tightly anchored (`~3030–3000 cal BC`), the closing date shifts from `2845–2705 (69%)` (uniform) to `2570–2345 (92%)` (trapezoid, Willis et al. 2016) — leaving the end of Stonehenge cremation burial genuinely prior-sensitive.
4. **Stage Order Is a Prior, Not a Measurement:** Removing explicit inter-stage ordering widens Stonehenge Stage 2–4 outer limits by 60–150 yr while preserving individual event medians.

---

## 10. Conclusions, Research Agenda & Companion Open Data Package

Recomputing Stonehenge on **IntCal20** inside its full **20-monument Preseli–Wessex context** yields a tight, cross-verified five-stage biography (**Option B1, $A_{\text{overall}} = 117.0\%$**) while pinpointing exactly three targeted laboratory/field tests needed to settle the remaining open questions:
1. **West Kennet Palisades (900-yr rift):** Compound-specific AMS & dendro-wiggle-matching on archived oak posts vs. primary packing bone/antler.
2. **Woodhenge & Y Hole 30 Antler Piles:** Micro-wear, collagen, and diagenetic screening to distinguish brittle curated heirlooms from fresh picks dropped over multi-generation open-feature recuts.
3. **Early Preseli–Stonehenge Link (`3250–2950 cal BC`) & EBA Pulse 2 (`2200–1940 cal BC`):** Non-charcoal dating of Preseli ceremonial contexts and targeted evaluation of whether Stonehenge's Stage 4 bluestones drew fresh EBA rock from Carn Menyn / Craig Rhos-y-felin.

### Companion Interactive Dashboards, Charts & Open Datasets
- **Interactive Dashboards:** [explorer.html](../explorer.html) *(20 monuments, Zero-Curation toggle, Preseli filter, Z/Y slider)* · [stonehenge-models.html](../stonehenge-models.html) *(Stonehenge M1–M7 & landscape SPDs)*
- **Six High-DPI Figures:** [Figure 1](../charts/fig1_wessex_master_timeline.png) · [Figure 2](../charts/fig2_stonehenge_models_bluestones.png) · [Figure 3](../charts/fig3_megahenge_beaker_hinge.png) · [Figure 4](../charts/fig4_curation_vs_fresh.png) · [Figure 5](../charts/fig5_zy_curation_and_conundrums.png) · [Figure 6](../charts/fig6_preseli_to_stonehenge_bridge.png)
- **Six Open CSV Datasets:** [wessex_master_posteriors.csv](../data/wessex_master_posteriors.csv) · [preseli_bluestones_posteriors.csv](../data/preseli_bluestones_posteriors.csv) · [stonehenge_models_comparison.csv](../data/stonehenge_models_comparison.csv) · [curation_vs_fresh_comparison.csv](../data/curation_vs_fresh_comparison.csv) · [key_ordering_probabilities.csv](../data/key_ordering_probabilities.csv) · [triangulation_two_engine.csv](../data/triangulation_two_engine.csv)
- **Reproducible Code & Raw Logs:** [Calibrator.cs](../code/Calibrator.cs) · [StonehengeMCMC.cs](../code/StonehengeMCMC.cs) · `preseli_v43_results.txt` (not included in this bundle) · `all_fresh_results.txt` (not included in this bundle) · `bluestone_options_results.txt` (not included in this bundle)
