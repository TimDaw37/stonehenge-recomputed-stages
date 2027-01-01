# The Recomputed Stages of Stonehenge
### An Audited IntCal20 Bayesian Chronology Anchored by the Preseli Bluestones, the Wessex Landscape, and a Zero-Curation Stress Test

---

## Abstract

Stonehenge is one of the most intensively radiocarbon-dated prehistoric monuments in Europe, yet published chronologies still diverge on its building stages by **175 to 250 years**, even when drawing on largely identical laboratory measurements. Using the open radiocarbon catalogue **[chronology.sarsen.org](https://chronology.sarsen.org/) Version 4.3** (166 sites, 1,712 determinations, 797 claims, and 4,404 reliability pairings, including 158 newly catalogued determinations across six Preseli sites in west Wales), we recompute **the five construction stages of Stonehenge on IntCal20** with a collapsed continuous-time Bayesian Markov Chain Monte Carlo (MCMC) engine, place them alongside **20 Preseli and Wessex monuments (3850–1300 cal BC)**, benchmark core Stonehenge events against an **independent Python/Numba MCMC recalculation**, and subject the prevailing assumption of bone and antler **curation** to a quantitative **Zero-Curation (“All Deposited Fresh”) stress test**.

Our audited synthesis presents a revised, stratigraphically complete **Five-Stage Chronology of Stonehenge (Option B1, $A_{\text{overall}} = 117.0\%$)**—preferred over closely competing alternatives—and five main conclusions:

1. **Model Structure Dwarfs Curve Drift:** Updating from IntCal09 to IntCal20 shifts most Stonehenge stage limits by only **5–10 years**, whereas stratigraphic attribution (such as whether Pit `WA 2448` dates the Sarsen Trilithons) shifts posterior medians by **~176 years**.
2. **Stage 1 (`3010–2925 cal BC`, med `2969`) Follows Flagstones and Early Preseli Quarrying:** On IntCal20 incorporating `OxA-27086`, models placing the Aubrey Holes *before* the main ditch fall below the 60% agreement threshold (`40–53%`). Stonehenge's primary antler-dated ditch postdates Dorset's **Flagstones** enclosure by **+229 yr ($P = 100\%$)** and **Carn Goedog's** peak dolerite quarrying (`3242→3160 cal BC`) by **+232 yr ($P = 99.0\%$)**. At Carn Goedog, short-lived hazel charcoal (`OxA-35154`, calibrated `3010–2880 cal BC`; 2-phase closing medians `2919→2907 cal BC`) indicates ditch closure is 96% likely younger than the start of Stonehenge's ditch, while Carn Goedog's peak platform overlaps Stonehenge's ditch-terminal cattle and deer bones (including Welsh-isotope jaw `OxA-4834`; offset **−32 yr**, $P = 37.4\%$). All modelled Preseli quarry dates carry v4.3's `Usable with a caveat` classification rather than `Sound`.
3. **Option B1 ($A = 117.0\%$) Offers a Complete Resolution of the Bluestonehenge–Stonehenge Timing Mismatch:** Stonehenge's Sarsen Circle (`med 2521`) and Trilithons rise inside a staggered Wessex mega-henge cascade (`Woodhenge Timbers 2615 → Mount Pleasant 2574 → Avebury 2532 → Stonehenge / Durrington / Marden 2521–2469`), prior to **Wessex Bell Beaker arrival (`med 2434 cal BC`, $P = 94.4\%$)**. Placing the Q and R Holes into **Stage 3a (`2387→2291 cal BC`)** links the dismantling of **Bluestonehenge (`SF491`, med `2327`)** and the cutting of the **Avenue** directly to Q/R erection—followed by **Stage 3b Q-Hole slighting (`OxA-4901`, `2242`)** and **Stage 4 Final Bluestones (`2112` & `2095`)**, resolving why `OxA-4900` falls below threshold ($A = 29\text{–}54\%$) if placed after Q-slighting.
4. **Stage 4 Final Bluestones (`2112` & `2095 cal BC`) Overlap an Early Bronze Age Preseli Activity Horizon (`2200–1940 cal BC`):** Version 4.3 documents Early Bronze Age charcoal dates across **Carn Menyn (`2192→1941`, oak)**, **Craig Rhos-y-felin Terrace L115 (`2114→2051`)**, and **Carn Goedog (`OxA-31681`, `2130–1895`)** whose broad 95% difference intervals overlap Stonehenge Stage 4 (`−122 to +209 yr` and `−186 to +106 yr`). In **Stage 5**, **Z Holes (`1843`)** remain **79–86% likely older** than **Y Holes (`1566`)** even under 150–200 yr mean antler curation.
5. **Zero-Curation (“All Deposited Fresh”) Stress Test:** Treating every bone and antler as freshly deposited produces severe statistical tension at **Fussell's Lodge** ($A$ drops `139.0% → 49.0%`) and leaves **Stonehenge `OxA-4900`** below threshold ($A = 47\%$), yet reveals two statistically viable alternatives: a **two-phase Stonehenge ditch** whose initial cut (`3239→3110`, $A = 90.6\%$) overlaps Carn Goedog and Flagstones, and an **open or episodically recut Woodhenge ditch** (`2601→2457`, span 152 yr, $A = 107.3\%$) that avoids the mechanical problem of quarrying chalk with dried, brittle 200-year-old antler picks.

---

## 1. Introduction: Why Stonehenge Still Has Competing Clocks

Since Richard Atkinson's mid-twentieth-century excavations (Atkinson 1956, 1979), Stonehenge's chronological framework has been revised repeatedly—from Cleal et al. (1995) and Bayliss et al. (1997), through Case (1997), Bronk Ramsey & Bayliss (2000), Marshall et al. (2012, Models 1–3), Darvill et al. (2012), and Willis et al. (2016), to Parker Pearson et al. (2020, 2022a). Nearly all of these syntheses draw on the same ~130 radiocarbon determinations from Stonehenge itself.

Yet published timelines still shift Stonehenge's **Sarsen Trilithons** by nearly two centuries (`2503` vs. `2327 cal BC`), leave **Bluestonehenge's dismantling** ~194 years after the sarsens and ~215 years before the dated final Bluestone Circle, debate whether the **Z and Y Holes** were dug together or three centuries apart, and diverge over how the **Preseli bluestone quarries** in west Wales relate to Salisbury Plain.

Four structural drivers account for most of this divergence:
1. **Stratigraphic Attribution Choices:** Assigning a contested context—such as Pit `WA 2448` (`OxA-4839`, `BM-46`) or Bluestone Circle 40c (`OxA-4900`)—to one stage rather than another shifts posterior medians by **150–200 years**, far exceeding the **~5–10 year** shift from IntCal09 to IntCal20.
2. **Legacy Laboratory and Context Contamination:** Unscreened 1980–1984 British Museum (`BM-`) determinations, pre-monument Old Land Surface (OLS) charcoal mixed into ditch-construction phases, and published table misprints (`UB-3789`, `OxA-4840`) distort phase boundaries when unscreened.
3. **Unexamined Taphonomic Assumptions (Curation vs. Residuality):** Labelling inconvenient bones or antlers as curated heirlooms or residual material improves model agreement easily, but without physical osteological or stratigraphic support it can become an untested modelling expedient.
4. **Site-by-Site Isolation:** Modelling Stonehenge in isolation obscures regional chronological constraints from **Preseli (west Wales)**, **Flagstones**, **Woodhenge**, **Durrington Walls**, **Bluestonehenge**, **Silbury Hill**, **Mount Pleasant**, and **Wessex Bell Beaker burials**.

This paper places **Stonehenge's five recomputed stages** at the centre of one unified **IntCal20** audit, evaluating how each stage relates to—and is constrained by—its wider Welsh and Wessex chronology.

---

## 2. The Recomputed Five Stages of Stonehenge (IntCal20)

Running published Stonehenge modelling traditions alongside five head-to-head bluestone architectural hypotheses (**Options A, B1, B2, C1, C2**) and our **Zero-Curation stress test (Test 2)** on a single IntCal20 engine (**Figure 2**; full model matrix in [stonehenge_models_comparison.csv](../data/stonehenge_models_comparison.csv)) yields our **Preferred Complete Interpretation (Option B1, $A_{\text{overall}} = 117.0\%$)**. Because closely competing models achieve comparable overall agreement—**Option B2** (Case 1997 residual sarsens, $A = 115.8\%$), **Option A** (Parker Pearson 2020/22, $A = 115.4\%$), and **Option C1** ($A = 118.8\%$, omitting Q-hole slighting)—Option B1 is presented here as the preferred stratigraphically complete interpretation rather than a uniquely proven sequence.

![Figure 2: Competing Stonehenge Stage Models (3450–1450 cal BC) and Zoom on Bluestonehenge–Stonehenge Timing (2620–1880 cal BC)](../charts/fig2_stonehenge_models_bluestones.png)

### Master Summary: Recomputed Stages of Stonehenge (Option B1 Preferred vs. Key Alternatives)

| Stonehenge Stage | Core Architectural Elements & Key Dates | Audited IntCal20 95% HPD (cal BC) | Median (cal BC) | Model Fit ($A$) | Key Competing Model / Stress-Test Alternative |
|---|---|---|---|---|---|
| **Stage 1** *(Ditch & Cemetery)* | Main Ditch (5 `Sound` UB antlers + 3 TAQ; 4 terminal bones TPQ); Cremation Cemetery (30 individuals, incl. `OxA-27086`) | Ditch: **3010–2925**<br>Cremations: **3070–2950 → 2860–2750** *(uniform, 95%)* | **2969**<br>**3003 → 2825** | **118.7%** / 105.7% | **Zero-Curation Test 1B ($A=90.6\%$):** Fresh terminal bones = Dig 1 (`3239→3110`, overlapping Flagstones & Carn Goedog) → Recut (`2970`). Trapezoid burials extend closing to `2570–2345` (92%, med `2500`). |
| **Stage 2** *(Sarsen Monument)* | Sarsen Circle (`UB-3821`) & Sarsen Trilithons (`OxA-4840`) **only** *(Q/R moved to Stage 3a)* | Start **2760–2470** → Transition **2480–2300** *(Circle `2575–2450`)* | **2564 → 2387**<br>*(Circle **2521**)* | **117.0%** | **Case M2 / Opt B2 ($A=115.8\%$):** Treating `UB-3821` & `OxA-4840` as residual TPQs fuses Sarsens + Q/R + BSH into `2347→2295`. **Marshall M1:** Including `WA 2448` shifts Trilithons to `2327` (−176 yr). |
| **Stage 3a** *(Bluestone Q/R & Avenue)* | **Bluestonehenge dismantled (`SF491`, med `2327`)** → **Q & R Double Circle** + **Avenue** + Pit `WA 2448` + Stonehole E | Transition **2480–2300** → **2345–2200** | **2387 → 2291**<br>*(`SF491` **2327**)* | **117.0%** | **Option A (Parker Pearson M3, $A=115.4\%$):** BSH dismantled into a Stage 3 central setting, leaving Q/R undated in Stage 2. |
| **Stage 3b** *(Q-Hole Slighting)* | Deliberate slighting of Q-Hole (`OxA-4901`, pig humerus in top fill) | **2310–2140** | **2242** | **124%** | **Option C2 Stress Test:** Enforcing `OxA-4901` before Outer Bluestone Circle drops `OxA-4900` below threshold ($A=54\%$; $29\%$ in independent run). |
| **Stage 4** *(Final Bluestones)* | Outer Bluestone Circle (`OxA-4878`) & Inner Bluestone Horseshoe (`OxA-4877`); `OxA-4900` treated as residual TPQ | Start **2285–2055** → End **2195–1975** | **2181 → 2054**<br>*(`4878` **2112**, `4877` **2095**)* | **117.0%** | **Option C1 ($A=118.8\%$):** `OxA-4900` dates Bluestone Circle directly w/ BSH (`2324`) **only** by omitting the Q-Hole slighting constraint (`OxA-4901`). |
| **Stage 5a** *(Z Holes)* | Z Hole 29 primary antler (`OxA-4836`) | **2090–1780 → 1975–1595** *(fresh `2015–1745`)* | **1843** *(fresh **1875**)* | **114.3%** | **Curation Stress Test:** Even under 150–200 yr mean antler curation ($\tau$), Z Holes remain **79.1–85.8% likely older** than Y Holes ($P(\text{coeval} \le 50\text{ yr}) \le 12.6\%$). |
| **Stage 5b** *(Y Holes)* | Y Hole 30 youngest stacked antler (`UB-3823`; `UB-3824`/`3822` curated TPQs, $T'=24.07$) | **1615–1515** *(phase end tail to 1295)* | **1566** | **114.3%** | **Zero-Curation Test 2:** Treating all 3 entangled antlers in Y Hole 30 as fresh fits ($A=91\text{–}102\%$) only if the clean chalk pit stayed open for **137 yr** (95%: 42–245 yr). |

---

## 3. Stage 1 (3010–2925 cal BC): The Ditch, Flagstones & Early Preseli Quarrying

### 3.1 Ditch–Aubrey Hole Order on IntCal20
In Marshall et al. (2012, Model 1), early cremations from Aubrey Hole 32 were modelled as *earlier* than the main enclosure ditch. Recomputing this hypothesis on **IntCal20** with `OxA-27086` alongside the five `Sound` Belfast primary ditch antlers (`UB-3787, 3788, 3790, 3792, 3793`) causes the "Aubrey Holes pre-date Ditch" order to fall below the 60% adequacy threshold (`AH32` $A = 40.1\%$, `Burial 007` $A = 52.9\%$). Instead, the audited primary ditch (`3010–2925 cal BC`, med **`2969 cal BC`**, $A_{\text{overall}} = 118.7\%$) closely accompanies and brackets the opening of the cremation cemetery (**3070–2950 → 2860–2750 cal BC**, 95% uniform phase, med `3003→2825`, $A = 105.7\%$; see Section 9.3 for trapezoid end-date sensitivity). Nearby, Woodlands Grooved Ware pits at **Bulford South** open slightly earlier (**3120–2940, med `3040`**, 83.1% before Stonehenge Ditch), while the **Longstones Enclosure** (`med 2931`) and **Cuckoo Stone** (`2915–2855`, med `2889`) fall within the closing decades of Stage 1.

### 3.2 Flagstones: An Earlier Chronological Precedent (+229 yr Older)
Comparing Stonehenge Stage 1 directly against the circular ditched funerary enclosure at **Flagstones** (Dorchester, Dorset) establishes clear chronological priority:
- **Flagstones Ditch Build** (5 clean antlers + `ETH-95255` TAQ, $A = 83.4\%$): **3330–3120 cal BC (med `3194`)** — **+229 years older** than Stonehenge's primary ditch (95%: +138 to +368 yr, $P = \mathbf{100.0\%}$).
- **Flagstones Funerary End** ($A = 94.5\%$): **3235–3045 cal BC (med `3125`)** — closing **+160 years before** Stonehenge's ditch was dug ($P = \mathbf{99.6\%}$).

While radiocarbon ordering alone cannot prove direct architectural descent, Flagstones provides an unambiguous fourth-millennium chronological precedent for circular ditched funerary enclosures in Wessex.

### 3.3 The Preseli Bluestone Bridge — Pulse 1 (`3470–2907 cal BC`) & The Waun Mawn Taphonomic Caveat
Version 4.3 of `chronology.sarsen.org` catalogues **158 determinations across six Preseli sites** (`Craig Rhos-y-felin` 55, `Carn Goedog` 27, `Waun Mawn` 43, `Carn Menyn` 12, `Castell Mawr` 16, and `Bayvil Farm` 5). From this audited corpus, **23 distinct radiocarbon determinations** directly date the Neolithic quarry/silting and Early Bronze Age stone-working contexts modelled in our five Preseli MCMC runs ([preseli_v43_results.txt](../logs/preseli_v43_results.txt)), while 35 radiocarbon determinations plus one OSL summary are tabulated in [preseli_bluestones_posteriors.csv](../data/preseli_bluestones_posteriors.csv) (excluding purely Mesolithic hearths and medieval/post-medieval colluvium). **Importantly, every Preseli quarry and Early Bronze Age determination used below is classified as `Usable with a caveat` in `chronology.sarsen.org` v4.3—none is rated `Sound`**—reflecting charcoal taphonomy and potential old-wood offsets in acidic upland soils.

![Figure 6: Two possible bluestone episodes (3600–1850 cal BC) and Waun Mawn's 7,600-year stonehole charcoal scatter. Of the 31 stonehole dates, 27 are not reliable (21 residual Mesolithic and 6 intrusive later material) and 4 are usable with a caveat.](../charts/fig6_preseli_to_stonehenge_bridge.png)

| Preseli Site & v4.3 Model | Modelled Lab Codes (all `Usable w/ caveat`) | IntCal20 95% HPD (cal BC) | Median (cal BC) | Offset vs. Stonehenge Benchmark (95% CI) | $P(A > B)$ |
|---|---|---|---|---|---|
| **Craig Rhos-y-felin Neo Quarry + Silt** *(CRF-All, 5 dates, $A=91.1\%$)* | `OxA-30502`, `SUERC-46205` + hollow-way `OxA-35412`, `35151`, `35152` | First **3520–3420** → Last **3105–2915** | **3474 → 3045** | First **+464 yr** (+310..+550) vs. SH St 1; Last **+41 yr** (−130..+308) | **99.9%** / 67.4% |
| **Carn Goedog Peak Platform** *(CG-Seq Ph 1, 4 dates, $A=118.3\%$)* | `OxA-31820`, `31821`, `31822`, `35183` | First **3345–3110** → Last **3315–3080** | **3242 → 3160** | **+232 yr** (+54..+365) vs. SH St 1; **−32 yr** (−236..+173) vs. SH ditch bones | **99.0%** / 37.4% |
| **Carn Goedog Closing + West Ditch** *(CG-Seq Ph 2, 2 dates, $A=118.3\%$)* | `OxA-35182` (oak) + **`OxA-35154`** (hazel, raw `3010–2880 cal BC`) | First **3010–2895** → Last **3005–2880** | **2919 → 2907** | **−92 yr** (−226..+14) vs. SH St 1 Start *(96% younger than SH St 1 start)* | 4.0% |
| **Waun Mawn Anchors & Pit 45** *(3 individual dates)* | `OxA-38433` (SH21 oak), `OxA-38436` (SH37 oak), `OxA-39634` (Pit 45 oak) | SH21 **3497–3346**; SH37 **3340–3030**; Pit 45 **3085–2913** | **3456 / 3224 / 2980** | SH37 **+209 yr** (+6..+355) vs. SH St 1; Pit 45 **−27 yr** (−172..+96) | **97.8%** / 31.5% |
| **Carn Menyn EBA F2 & Dolerite C7** *(PRE-CM-C02, 5 oak dates + 1 TPQ, $A=94.7\%$)* | `UBA-23208`, `22342`, `22344`, `21357`, `22343` (`UBA-22345` TPQ) | First **2295–2065** → Last **2035–1875** | **2192 → 1941** | **+46 yr** (−122..+209) vs. **Stonehenge St 4 Final Bluestones** | 70.1% |
| **Craig Rhos-y-felin EBA Terrace L115** *(PRE-CR-C03, 3 dates, $A=108.6\%$)* | `OxA-31779`, `31780` (hazel) + overlying `SUERC-46206` (Pomoideae) | First **2200–2040** → Last **2130–1970** | **2114 → 2051** | **−36 yr** (−186..+106) vs. **Stonehenge St 4 Final Bluestones** | 31.6% |
| **Carn Goedog EBA Pillar Recess** *(1 hazel date)* | `OxA-31681` (`3629±29`, ctx 119) | **2130–1895** | **2000** | **−157 yr** (−312..+17) vs. Stonehenge St 4 | 3.5% |

Three measured conclusions emerge from **Pulse 1**:
- **Quarry Timing Relative to Stonehenge Stage 1:** **Craig Rhos-y-felin's** initial occupation (`3474 cal BC`, +464 yr) and **Carn Goedog's** peak platform (`3242→3160`, +232 yr) decisively pre-date Stonehenge's primary antlers ($P = 99.0\text{–}99.9\%$). Craig Rhos-y-felin's hollow-way alluvium (`OxA-35152`, med `3045`) has a 67.4% probability of preceding Stonehenge Stage 1 (95% offset `−130 to +308 yr`), while at Carn Goedog, short-lived hazel in the west ditch (`OxA-35154`, raw `3010–2880 cal BC`; posterior medians `2919→2907`) is 96% likely younger than the start of Stonehenge's ditch (`−92 yr`, 95%: `−226 to +14 yr`), indicating quarry closure continued into the decades immediately following Stonehenge Stage 1.
- **Overlap with Stonehenge's Welsh-Isotope Cattle Jaw (`OxA-4834`):** Carn Goedog's peak extraction overlaps Stonehenge's four ditch-terminal cattle and deer bones (`OxA-4833..4842`) closely (**−32 yr**, 95%: `−236 to +173 yr`, $P = 37.4\%$) as well as Flagstones (`3194`). Because tooth-isotope work traces Stonehenge cattle jaw `SH-3929`/`OxA-4834` to west Wales (Evans et al. 2025), this overlap points either to Welsh–Wessex exchange around `3240–3160 BC` followed by 250 years of curation, or to an unrecognized earlier earthwork phase at Stonehenge (Section 8).
- **The Waun Mawn 7,600-Year Taphonomic Caveat:** Parker Pearson et al. (2021) proposed **Waun Mawn** as a dismantled proto-Stonehenge, with revised OSL estimates of **`3520–2940 BC`** (erection) and **`3490–2870 BC`** (dismantling) (Parker Pearson et al. 2022b). In `chronology.sarsen.org` v4.3, however, Waun Mawn's **31 stonehole radiocarbon dates** span **>7,600 years (`8514–2058 BP`, `7595 cal BC – AD 20`)**; v4.3 classifies **27** of the 31 determinations as `Not reliable for this claim` and only **4** as `Usable with a caveat`. Grouping the two Early Neolithic `Usable with a caveat` dates (`OxA-38432`, med `3567 BC`; `OxA-38435`, med `3575 BC`) with older pre-monument background charcoal yields **23 older residual fragments** (reaching `7595–7525 BC` in `OxA-38690` inside Stonehole 37 erection), **2 selected Middle Neolithic oak fragments** (`OxA-38433` erection `3456 BC`; `OxA-38436` removal fill `3224 BC`), and **6 Bronze/Iron Age intrusive dates** (including Iron Age `SUERC-82810` `354–125 BC` in Stonehole 37 erection)—versus v4.3's 21 + 4 + 6 grouping. Combined with Bevins et al.'s (2022) geochemical critique and Darvill's (2022) re-appraisal treating Waun Mawn as four separate multi-period elements (`PRE-WM-C03`), Waun Mawn's stonehole chronology cannot carry the same interpretive weight as Craig Rhos-y-felin or Carn Goedog. Non-stonehole **Pit 45** (`OxA-39634`, `3085–2913`) does confirm human activity on the moorland overlapping Stonehenge Stage 1 (`−27 yr`).

---

## 4. Stage 2 (2564–2387 cal BC): The Sarsen Monument Inside the Wessex Mega-Henge Cascade

Following a two-century lull across Wessex (`~2825–2660 cal BC`), Stonehenge enters its monumental sarsen phase (**Stage 2**). Our recomputation resolves two Stage 2 questions and situates the Sarsen Circle inside its regional wave (**Figure 3**).

![Figure 3: Stonehenge Stages 2–3 Inside the Third-Millennium Wessex Boom and Bell Beaker Hinge (2720–2150 cal BC)](../charts/fig3_megahenge_beaker_hinge.png)

### 4.1 Why the Sarsen Trilithon Controversy Is a Modelling Choice
In Marshall et al. (2012), Model 1 included two antlers from Pit `WA 2448` (`OxA-4839`, `BM-46`) inside the Trilithon phase (**2450–2210 cal BC**, med `2327`), whereas Model 3 treated `WA 2448` as later, shifting the Trilithons to **2585–2400 cal BC (med `2501–2503`)**—nearly simultaneous with the **Sarsen Circle (`UB-3821`, `2575–2450`, med `2521`; $P(\text{Circle} > \text{Trilithons}) = 61\%$)**. That **176-year gap** persists unchanged from IntCal09 to IntCal20: it is entirely a question of archaeological attribution. Under **Case (1997) / Option B2 ($A = 115.8\%$)**, dismissing *both* `UB-3821` and `OxA-4840` as residual TPQs shifts the entire sarsen monument into the Chalcolithic (`2347→2295 cal BC`).

### 4.2 Stonehenge's Place in the Staggered Wessex Mega-Henge Cascade
Once Old Land Surface TPQs and unreliable BM determinations are stripped across Wessex, the third-millennium boom unfolds as a **staggered ~100-year south-to-north cascade**:
1. **The Timber Prelude (`2660–2600 cal BC`):** **Woodhenge's Timber Circles A–C** (`2665–2530`, med **`2615 cal BC`**, $A=103.8\%$; Marshall et al. 2024) stand **+94 years before** Stonehenge's Sarsen Circle ($P = \mathbf{97.2\%}$; `99.5%` in our independent check), alongside Durrington's **MoD Post Alignments** (`med 2633`, $A=110.5\%$).
2. **Dorset & Avebury Lead:** **Mount Pleasant Henge Ditch** (clean AMS, $A=78.7\%$) opens first at **2645–2545 (med `2574`; 89.0% older than Stonehenge Sarsens, 78.1% older than Avebury)**, followed immediately by its **Palisade (`2558→2529`)** and **Site IV (`2515→2495`)**, and by **Avebury Henge Ditch** (`Gray 136` + `OxA-12557`, $A=109.8\%$, **med `2532–2527`; 71.2% older than or coeval with Stonehenge Sarsens**).
3. **Salisbury Plain & Vale of Pewsey Cluster Together (`2530–2470 cal BC`):** **Stonehenge Stage 2 Sarsens (`2521`)**, **Durrington Walls Grooved Ware Village (`2507→2480`, bimodal `2575–2540` / `2510–2475`, $A=77.1\%$)** *(subject to the `p3k14c` provenance caveat in Section 9.3)*, **Marden Henge (`2505→2490`)**, and **Hatfield Barrow (`2479→2469`, $A=145.4\%$)** cluster so tightly on an IntCal20 wiggle that Durrington Village and Stonehenge's Sarsens cannot be strictly ordered ($P = 53\text{–}66\%$).
4. **Silbury Hill Follows Stonehenge Sarsens:** **Silbury Hill (Preferred Model B, $A=143.0\%$; Marshall et al. 2013)** begins at **2505–2420 cal BC (med `2466`; 96.8% *after* Stonehenge Sarsens)** as Durrington Walls village closes, and finishes **119 years later** at **2440–2275 (med `2344`)**—overlapping Stonehenge Stage 3a and Bluestonehenge dismantling ($P = 55.9\%$). *(Model A, retaining late antlers `Sample 2` [$A=60\%$] and `GrA-27331`, stretches Silbury to `2053 cal BC` [415 yr, $A=122.5\%$], better read as a separate EBA modification.)*

---

## 5. Stage 3 (2387–2242 cal BC): The Bell Beaker Hinge & Bluestonehenge Timing

### 5.1 Bell Beakers Arrive Between Stages 2 and 3 (`2480–2380 cal BC`)
Our audited model of **16 dated Wessex Bell Beaker individuals** ($A = 95.5\%$) places Beaker arrival at **2535–2345 cal BC (68%: 2480–2380, med `2434 cal BC`)**. Within this horizon, the **Amesbury Archer** (`R_Combine` 3 dates, $T'=0.47$, **2455–2285, med `2350`**) is ~81 yr older than the **Stonehenge Archer** (`med 2286`, $P=79.8\%$) and ~90 yr older than his **Companion** (`med 2278`, $P=81.1\%$), while the **Boscombe Bowmen** primary burials span **`2414→2256 cal BC`**.

Pairwise ordering places Beaker arrival cleanly between Stonehenge's sarsen build and its Chalcolithic bluestone remodelling: Stonehenge's Sarsens stand **+94 years before** Beaker arrival ($P = \mathbf{94.4\%}$), while Beaker arrival precedes **Bluestonehenge dismantling** by **+98 years** ($P = \mathbf{89.4\%}$). Across Wessex, the same `2450–2250 cal BC` window sees **Mount Pleasant Layer 5 Beaker sarsen-burning (`2443→2401`)**, **Silbury Hill completion (`2344`)**, **Durrington Pit Circle 8A (`2322`, 99.9% after the village; Gaffney et al. 2020)**, and (under Marshall et al.'s curated model) **Woodhenge's Henge Ditch (`2414`, 84.5% after Durrington village)**.

### 5.2 Resolving the Bluestonehenge–Stonehenge Timing Mismatch (Options A–C2)
Bluestonehenge's dismantling—anchored by antler comb `SF491` and primary fills of Stoneholes A, C, and J (with `SUERC-26460` retained strictly as a TPQ)—dates to **2460–2210 cal BC (med `2394→2316`; `SF491` med `2327`, $A = 109.6\%$)**. Its median (`2327`) sits **~194 years after** Stonehenge's Sarsen Circle (`2521`), yet **~215 years before** the dated final Bluestone Circle (`OxA-4878`, `2112`) and Horseshoe (`OxA-4877`, `2095`).

Head-to-head testing of five architectural models (**Figure 2, Panel B**; [bluestone_options_results.txt](../logs/bluestone_options_results.txt)) compares the competing ways to bridge this gap:

| Model Option | Architectural Hypothesis Tested | $A_{\text{overall}}$ | Stratigraphic & Statistical Assessment |
|---|---|---|---|
| **Option A** *(Parker Pearson 2020/22)* | BSH dismantled → Stonehenge Stage 3 central setting; `OxA-4900` residual TPQ | **115.4%** | Good fit, but leaves Q & R Holes undated inside Stage 2. |
| **Option B1** *(Preferred Complete)* | **St 2 Sarsens only (`2564→2387`) → St 3a Q/R Double Circle + Avenue + BSH (`2387→2291`) → St 3b Q-Slighting (`OxA-4901`, `2242`) → St 4 Final Bluestones (`2112`, `2095`)** | **117.0%** | **Preferred stratigraphically complete fit.** Stones pulled from Bluestonehenge (`2327`) match the Avenue (`P=53.6%` overlap) and Q/R erection, standing ~50–100 yr before slighting at `2242`. |
| **Option B2** *(Case 1997 M2 Unified)* | `UB-3821` & `OxA-4840` residual TPQs → **Sarsens + Q/R + Avenue + BSH fuse into `2347→2295`** → Q-Slighting (`2247`) → St 4 (`2114`) | **115.8%** | Nearly tied in agreement with Option B1, but requires treating both primary sarsen antlers as residual without physical weathering proof. |
| **Option C1** *(Direct Circle, No Q-Slight)* | `OxA-4900` (`3865±50 BP`) dates Outer Bluestone Circle directly w/ BSH (`2324`); `OxA-4878` = later reset | *118.8%* | Higher raw agreement only because it omits the Q-Hole slighting constraint (`OxA-4901`). |
| **Option C2** *(Stratigraphic Stress Test)* | Enforces stratigraphy: Q-Hole slighting (`OxA-4901`, `2266`) **BEFORE** Bluestone Circle (`OxA-4900` + `OxA-4878`) | **98.1%** | **`OxA-4900` falls below threshold ($A = 54\%$ ours; $A = 29\%$ independent engine).** Indicates `OxA-4900` is unlikely to date the final Bluestone Circle if Q-slighting preceded it. |

---

## 6. Stages 4 & 5 (2200–1500 cal BC): Final Bluestones, EBA Preseli Activity & The Z/Y Holes

### 6.1 Stage 4 Final Bluestones (`2112` & `2095 cal BC`) & Preseli Pulse 2 (`2200–1940 cal BC`)
Stonehenge's permanent **Stage 4 Outer Bluestone Circle (`OxA-4878`, med `2112 cal BC`, $A=105\%$)** and **Inner Bluestone Horseshoe (`OxA-4877`, med `2095 cal BC`, $A=112\%$)** span **`2181 → 2054 cal BC`** (95%: `2285–1975`).

Version 4.3 of `chronology.sarsen.org` documents a noteworthy cluster of Early Bronze Age dates across **all three Preseli quarries** during the same broad window (`2200–1940 cal BC`, **Figure 6, Panel A**):
- **Carn Menyn Quarry (`12 dates`, `PRE-CM-C02`, $A = 94.7\%$):** Five oak charcoal dates from standing stone socket F2 (`UBA-23208`, `22342`, with `UBA-22345` as TPQ) and dolerite working floor C7 (`UBA-22344`, `21357`, `22343`) span **First `2295–2065` (med `2192`) → Last `2035–1875` (med `1941`)**, giving an offset against Stonehenge Stage 4 of **+46 yr** with a wide 95% interval of **−122 to +209 yr** ($P = 70.1\%$). Because these determinations are on *Quercus* charcoal, old-wood offsets could pull the true activity slightly younger.
- **Craig Rhos-y-felin EBA Terrace Layer 115 (`PRE-CR-C03`, $A = 108.6\%$):** Short-lived hazel and Pomoideae charcoal (`OxA-31779`, `31780`, `SUERC-46206`) beneath and overlying the abandoned prone monolith spans **`2114 → 2051 cal BC`** (offset **−36 yr**, wide 95% CI **−186 to +106 yr**, $P = 31.6\%$).
- **Carn Goedog Pillar Recess (`PRE-CG-C02`):** Short-lived hazel (`OxA-31681`, `2130–1895 cal BC`, med `2000`) sits **−157 yr** (95%: `−312 to +17 yr`, $P = 3.5\%$) later than Stonehenge Stage 4.

Because all of these determinations carry `Usable with a caveat` ratings and wide credible intervals, this Early Bronze Age Preseli horizon is best described as a suggestive chronological overlap with Stonehenge Stage 4 that merits targeted fieldwork rather than proven late-stage transport.

### 6.2 Stage 5a (Z Holes, `1843 BC`) vs. Stage 5b (Y Holes, `1566 BC`): Antler Curation Sensitivity
Stonehenge's final earthwork rings—the **Z Holes** (`OxA-4836` in Z Hole 29, med `1843`; fresh `1875`, overlapping EBA reuse at Durrington Walls `1895→1787`) and the **Y Holes** (`UB-3823` in Y Hole 30, `1615–1515`, med `1566`)—lie **~301 years apart** under a fresh-antler assumption ($P = 100.0\%$). Because Y Hole 30's three stacked antlers themselves span **+200 years** (`UB-3824` vs. `UB-3823`, $T'=24.07$) and Woodhenge's ditch pile spans **+241 years** (`GrM-21326` vs. `ETH-103635`; 5 remaining antlers $T'=25.85$, or $T'=31.8$ with `BM-677`), Bayliss et al. (1997) suggested Z Hole 29's single antler might also be curated, allowing Z and Y to be contemporary.

Convolving `OxA-4836` with an exponential curation prior $C \sim \text{Exp}(1/\tau)$ across $\tau = 0\text{–}200\text{ yr}$ (**Figure 5, Panel A**) tests that hypothesis quantitatively:
- At **$\tau = 0\text{ yr}$ (fresh):** Z−Y gap = **+301 yr** (+163 to +453), $P(Z > Y) = \mathbf{100.0\%}$, $P(|Z-Y| \le 50\text{ yr}) = \mathbf{0.0\%}$.
- At **$\tau = 100\text{ yr}$:** Z−Y gap = **+215 yr** (−90 to +404), $P(Z > Y) = \mathbf{93.6\%}$, $P(\text{coeval} \le 50\text{ yr}) = \mathbf{6.9\%}$.
- Even at **$\tau = 150\text{–}200\text{ yr}$** (comparable to the ~200 yr empirical pile spreads in Wessex): **Z Holes remain 79.1–85.8% likely older than Y Holes**, and contemporaneity within 50 years never exceeds **12.6%**. Stage 5a (Z) and Stage 5b (Y) are strongly favoured as separate Early-to-Middle Bronze Age interventions.

![Figure 5: Stonehenge Z/Y Hole Curation Sensitivity Curve and Headline Preseli–Wessex Ordering Probabilities](../charts/fig5_zy_curation_and_conundrums.png)

---

## 7. The Wider Regional Backbone: Twenty Preseli & Wessex Monuments (3850–1300 cal BC)

Placing Stonehenge's five stages inside the full audited **20-monument Preseli–Wessex panorama** (**Figure 1**, plotted across `3900–1400 cal BC` while Stage 5b Y Holes' outer 95% end tail extends to `1295 cal BC`; [wessex_master_posteriors.csv](../data/wessex_master_posteriors.csv)) clarifies three regional bookends:

![Figure 1: Master Audited Preseli–Wessex Chronology Across Twenty Monuments and Five Epochs (3850–1400 cal BC, v4.3)](../charts/fig1_wessex_master_timeline.png)

1. **Early Neolithic Predecessors (`3750–3350 cal BC`):** Long barrows open the regional sequence—**Fussell's Lodge** (clean Wysocki et al. 2007 Model 3, $A=139.0\%$: mortuary `3710–3645` [med `3663`] → barrow `3655–3630` [`3641`], **98.6% older** than Hambledon Main) and **Hambledon Hill South Long Barrow** (`3729→3369`, $A=98.1\%$)—followed by synchronous causewayed enclosures at **Windmill Hill** (`3648→3393`, $A=91.2\%$, excl. 21 unreliable) and **Hambledon Main** (`3610→3511`, $A=76.3\%$, excl. 19 unreliable; $P(\text{WMH} > \text{HMB})=55.6\%$), bridging into the **Greater & Lesser Stonehenge Cursuses** (`3483–3375`, $A=78.1\%$) alongside early **Craig Rhos-y-felin (`3474`)**.
2. **Re-Dated Preseli Enclosures:** Version 4.3 confirms that two circular Pembrokeshire enclosures once investigated as potential Neolithic henges are substantially later: **Bayvil Farm** (`5 dates`, `1260–840 cal BC`) is a Late Bronze Age ring-fort, and **Castell Mawr** (`16 dates`, `775–105 cal BC`) is an Early–Middle Iron Age hillfort (with only a pre-hillfort Beaker/EBA layer `OxA-30510`, `2290–2045 cal BC`).
3. **The Unresolved 900-Year Rift at West Kennet Palisades:** Across our 20 audited monuments, **West Kennet Palisades** represents the widest unresolved chronological split (**+915 yr gap, $P = 99.9\%$**): **Bayliss et al.'s (2017) 21 oak sapwood dates** (`3510–3375 → 3315–3025`, med `3406→3180`, $A=71.3\%$) place Enclosures 1 and 2 in the late fourth millennium (overlapping the Cursuses and Flagstones' earlier range), whereas **Pollard et al.'s (2020) 7 primary packing bone/antler dates** (`2705–2325 → 2335–1975`, med `2491→2197`, $A=87.0\%$) achieve higher internal agreement (+15.7 pts) and align directly with West Kennet Grooved Ware (`2444→2217`) and Mount Pleasant's palisade.

---

## 8. Stress-Testing the Assumptions: Curation vs. Zero-Curation (“All Deposited Fresh”)

Whenever bones or antlers from a single Stonehenge or Wessex deposit fail statistical consistency, archaeologists routinely invoke **curation** or **residuality**. Yet experimental and osteological studies of Neolithic chalk-mining tools show that while freshly shed red deer antler is elastic and resilient, **seasoned or dried antler loses moisture and becomes markedly more brittle**, limiting its service life as a percussive chalk pick unless re-soaked (Clutton-Brock 1984; Worley & Serjeantson 2014). To evaluate where curation is strongly forced by statistics and physical evidence versus where it masks viable alternatives, we re-ran four key sequences forbidding all curation and TPQ downgrades (**Figure 4**; [all_fresh_results.txt](../logs/all_fresh_results.txt); [curation_vs_fresh_comparison.csv](../data/curation_vs_fresh_comparison.csv)).

![Figure 4: Audited Curated/TPQ Models vs. Zero-Curation ('All Deposited Fresh') Diagnostic](../charts/fig4_curation_vs_fresh.png)

| Zero-Curation Test | Audited Curated $A_{\text{overall}}$ | All-Fresh $A_{\text{overall}}$ | All-Fresh Dates (cal BC) | Implied Span | Assessment |
|---|---|---|---|---|---|
| **Test 4: Fussell's Lodge** *(All femurs fresh → Barrow)* | **139.0%** | **49.0% (Below 60%)** | Start `3805–3660` → Barrow `3685–3630` | 69 yr (4–172) | **High statistical tension:** 3 weathered disarticulated femurs drop sharply (`OxA-13174` **$8\%$**, `GrA-28219` **$30\%$**, `OxA-12278` **$42\%$**), strongly supporting curation or prolonged multi-phase mortuary use. |
| **Test 1A: Stonehenge Ditch** *(1 Phase: 4 bones + 9 antlers)* | **118.7%** | **63.9% (Marginal)** | `3235–2945` (`3080`) → `3005–2870` (`2933`) | 125 yr (9–289) | **Strained:** `OxA-4833` falls below threshold (**$39\%$**). A single fresh digging event does not fit cleanly. |
| **Test 1B: Stonehenge Ditch** *(2 Phases: Fresh Bones → Recut Antlers)* | **118.7%** | **90.6% (Adequate)** | **Dig 1:** `3435–3035` → `3290–2995` (**`3239→3110`**)<br>**Recut:** `3007→2944` | ~130 yr gap | **Viable statistical alternative:** Overlaps **Carn Goedog (`3242→3160`)** & **Flagstones (`3194`)**—though subaerial weathering (Serjeantson 1995) and `OxA-4842`'s silt cut still favour curation. |
| **Test 1C: Stonehenge 7 UB Ditch Antlers** *(No dropping `3794`/`3789`)* | **118.7%** | **75.6% (Viable)** | `3110–2930` (`3014`) → `3005–2860` (`2930`) | **59 yr** (−27–147) | **Viable:** Episodic digging or maintenance over ~60 yr removes the need to exclude `UB-3794`/`3789`. |
| **Test 2: Stonehenge Full Sequence** *(7 Phases, Zero TPQs)* | **117.0%** | **76.6%** | 1a `3244→3116`, 1b `3007→2932`, 2 `2571→2414`, 3 `2335→2276`, 4 `2217→2111`, Z `1953→1841`, Y `1751→1535` | **Y30 open 137 yr** | **`OxA-4900` remains below threshold ($A=47\%$)** against Q-slighting; fresh Y Hole 30 requires an open pit for **137 yr** despite its clean unweathered chalk base. |
| **Test 3: Woodhenge Ditch Pile** *(All 5 remaining antlers fresh; BM-677 excluded)* | **104.3%** | **107.3% (High fit)** | First **`2601`** → Last **`2457`** (`2960–2495` → `2560–2130`) | **152 yr** (28–348) | **Competitive alternative to Marshall et al. (2024):** Ditch opens alongside timber rings (`~2615`) and remains open/recut ~152 yr, avoiding dried 200-yr-old picks. |

**Synthesis:** Physical and statistical evidence strongly supports ancestral curation at **Fussell's Lodge** and favours it at **Stonehenge's ditch terminals**, while **`OxA-4900`** conflicts with Q-hole slighting regardless of curation. Elsewhere—most notably **Woodhenge's ditch floor pile** and **Stonehenge's seven primary ditch antlers**—multi-decade episodic digging or open-feature reuse offers a statistically competitive alternative to long-term antler curation.

---

## 9. Methodology, Independent Two-Engine Triangulation & Provenance Caveats

### 9.1 IntCal20 Engine & Reliability Screening
All models run on **IntCal20** (`intcal20.14c`; Reimer et al. 2020) via [Calibrator.cs](../code/Calibrator.cs) (verified to 0–1 yr against `chronology.sarsen.org`) and our collapsed continuous-time MCMC sampler [StonehengeMCMC.cs](../code/StonehengeMCMC.cs) (analytically integrating $\theta_i$ across continuous phase boundaries under Nicholls & Jones 2001 / Bronk Ramsey 2009 priors; 150k–300k iterations, 2-chain median convergence $\le 4\text{ yr}$). Replicates are combined using Ward & Wilson (1978). Determinations flagged `Not reliable` for primary dating in `chronology.sarsen.org` v4.3 are excluded from primary phase likelihoods; two determinations (`SUERC-26460` at Bluestonehenge and `UBA-22345` at Carn Menyn) are retained solely as conservative `After`/TPQ constraints where contextually warranted, and Old Land Surface charcoal is strictly modelled as TPQs.

### 9.2 Independent Cross-Engine Triangulation (C# vs. Python/Numba)
To test whether our recomputed Stonehenge stages depend on sampler implementation, we benchmarked our C# posteriors against an independent Python/Numba Gibbs+MH recalculation (itself validated on IntCal09 against 48 printed limits of Marshall et al. 2012 to **5 yr median / 10 yr max**; [triangulation_two_engine.csv](../data/triangulation_two_engine.csv)). Core events match within **1–10 years**, while wider discrepancies at Durrington (`2–34 yr`), Bluestonehenge (`15–34 yr`), and Stage 1 Ditch (`60–91 yr`) trace cleanly to explicit model-structure differences:

| Event / Parameter (IntCal20) | **This Study (C# Collapsed MCMC)** | **Independent Python/Numba MCMC** | Triangulation Assessment |
|---|---|---|---|
| **Sarsen Circle (`UB-3821`)** | `2575–2450` (med **2521**) | M1/M3 `2580–2470` (**2519–2520**); Joint **2512** | **1–2 yr match.** Engine-invariant. |
| **Sarsen Trilithons (M3 vs. M1)** | M3 **2501** vs. M1 **~2330** | M3 **2503** vs. M1 **2327** | **2–3 yr match.** Confirms 176-yr model shift. |
| **Stonehole E (`OxA-4838/4837`)** | `2495–2360` (med **2446**) | Joint `2495–2360` (med **2448**) | **2 yr match.** |
| **Z Holes (fresh) & Y Holes** | Z **1875**; Y **1566** (`1615–1515`) | Z **1874–1875**; Y **1568** (`1615–1515`) | **0–2 yr match.** |
| **Woodhenge Timbers & Ditch** | Timbers **2615** (`97.2%` > Sarsens); Ditch **2414** (`84.5%` > DUR) | Timbers **2624** (`99.5%` > Sarsens); Ditch **2433** (`92.4%` > DUR; `A=112.9%`) | **Timbers 9 yr; ditch medians differ by 19 yr after both engines excluded BM-677.** |
| **Durrington Settlement (35 dates)** | Bimodal `2575–2540` / `2510–2475` → `2560–2525` / `2490–2455` | Bimodal `2575–2540` (49%) / `2510–2470` (47%) → `2560–2520` / `2490–2450` | **Matching IntCal20 bimodal split** (start medians differ by 34 yr across modes; end medians match to 2 yr). |
| **Bluestonehenge Dismantling** | `2460–2210` (`SF491` **2327**) | Removed `2450–2270` (**2361**); **71.3%** < Avenue, **99.99%** < BS Circle | **15–34 yr difference; independently reproduces Bluestonehenge timing mismatch.** |
| **Stage 1 Ditch** *(Structural Divergence)* | 5 `Sound` antlers: `3010–2925` (**2969**, $A=118.7\%$) | 9-antler post-boundary node: `2980–2750` (**2878–2909**) | Explained ~60–91 yr gap: retaining `UB-3789` ($A=47\%$) & `UB-3794` ($A=51\%$) with `Ditch dug` placed *after* `end_antlers` pulls ditch younger. |
| **Bluestone Circle (`OxA-4900`)** | Opt B1 (`4900` TPQ): **2112** ($A=117.0\%$) | Joint (`4900` in St 4 after `4901`): **2145** (**`OxA-4900` $A=29\%$**, $A_{\text{overall}}=70\%$) | **Independently confirms Option C2 diagnosis of `OxA-4900`.** |

### 9.3 Four Mandatory Data-Provenance & Prior Caveats
1. **Durrington Walls `p3k14c` Context Deficit:** Thirty of the 35 Durrington Walls settlement dates in the portal derive solely from the `p3k14c` synthetic compilation (Bird et al. 2022) without published excavation contexts.
2. **Published Table Misprints (`UB-3789` & `OxA-4840`):** Marshall et al. (2012) prints ditch antler `UB-3789` as `4430±18 BP` in its text table while modelling `4330±18 BP`; substituting a misprinted `OxA-4840` shifts the Sarsen Trilithons by ~89 yr (`2503 → 2414`).
3. **Prior Sensitivity of Stonehenge's Last Cremation Burial:** While cemetery opening is tightly anchored (`~3030–3000 cal BC`), the closing date depends strongly on boundary priors: our audited uniform model ends at `2860–2750 cal BC` (95%, med `2825`), the independent uniform run gives `2845–2705 (69%)` or `2570–2480 (26%)` (med `2781`), and Willis et al.'s (2016) trapezoid model shifts closing to `2570–2345 (92%)` (med `2500`).
4. **Stage Order Is a Prior, Not a Measurement:** Removing explicit inter-stage ordering widens Stonehenge Stage 2–4 outer limits by 60–150 yr while leaving individual monument medians largely stable.

---

## 10. Conclusions, Research Agenda & Companion Open Data Package

Recomputing Stonehenge on **IntCal20** inside its **20-monument Preseli–Wessex context** yields a coherent, cross-checked five-stage chronology (**Option B1, $A_{\text{overall}} = 117.0\%$**) while pinpointing three targeted laboratory and field tests needed to resolve the remaining debates:
1. **West Kennet Palisades (900-yr rift):** Compound-specific AMS and dendro-wiggle-matching on archived oak posts versus primary packing bone/antler.
2. **Woodhenge & Y Hole 30 Antler Piles:** Micro-wear, collagen, and diagenetic screening to distinguish weathered curated heirlooms from fresh working picks deposited over multi-generation open-feature recuts.
3. **Preseli–Stonehenge Early & EBA Connections:** Non-charcoal dating of Preseli ceremonial contexts and targeted investigation of the Early Bronze Age quarry horizon (`2200–1940 cal BC`) overlapping Stonehenge Stage 4.

### Companion Interactive Explorers, Figures, Datasets & Code
- **Web Edition & Interactive Explorers:** [Web Edition (`index.html`)](../index.html) · [20-Monument Explorer (`explorer.html`)](../explorer.html) · [Stonehenge Models & SPDs (`stonehenge-models.html`)](../stonehenge-models.html)
- **Six High-Resolution Figures (300 DPI metadata, 1720–1760 px wide):** [Figure 1](../charts/fig1_wessex_master_timeline.png) · [Figure 2](../charts/fig2_stonehenge_models_bluestones.png) · [Figure 3](../charts/fig3_megahenge_beaker_hinge.png) · [Figure 4](../charts/fig4_curation_vs_fresh.png) · [Figure 5](../charts/fig5_zy_curation_and_conundrums.png) · [Figure 6](../charts/fig6_preseli_to_stonehenge_bridge.png)
- **Six Open CSV Datasets:** [wessex_master_posteriors.csv](../data/wessex_master_posteriors.csv) · [preseli_bluestones_posteriors.csv](../data/preseli_bluestones_posteriors.csv) · [stonehenge_models_comparison.csv](../data/stonehenge_models_comparison.csv) · [curation_vs_fresh_comparison.csv](../data/curation_vs_fresh_comparison.csv) · [key_ordering_probabilities.csv](../data/key_ordering_probabilities.csv) · [triangulation_two_engine.csv](../data/triangulation_two_engine.csv)
- **Reproducible C# / PowerShell Engine & Inputs:** [Calibrator.cs](../code/Calibrator.cs) · [StonehengeMCMC.cs](../code/StonehengeMCMC.cs) · [inputs/dates.csv](../inputs/dates.csv) · [inputs/pairings.csv](../inputs/pairings.csv) · [All 8 run scripts (`code/`)](../code/run_preseli_v43.ps1) · [All 8 raw MCMC logs (`logs/`)](../logs/preseli_v43_results.txt)

---

## 11. References

- **Allen, M.J. et al.** (2016). Stonehenge's Avenue and 'Bluestonehenge'. *Antiquity* 90(352): 991–1008.
- **Atkinson, R.J.C.** (1956; rev. 1979). *Stonehenge*. London: Hamish Hamilton / Harmondsworth: Penguin.
- **Bayliss, A., Bronk Ramsey, C. & McCormac, F.G.** (1997). Dating Stonehenge. *Proceedings of the British Academy* 92: 39–59.
- **Bayliss, A., McAvoy, F. & Whittle, A.** (2007). The world recreated: redating Silbury Hill in its monumental landscape. *Antiquity* 81(311): 26–53.
- **Bayliss, A., Cartwright, C., Cook, G., Griffiths, S., Madgwick, R., Marshall, P. & Reimer, P.** (2017). Rings of fire and Grooved Ware settlement at West Kennet, Wiltshire. In P. Bickle, V. Cummings, D. Hofmann & J. Pollard (eds), *The Neolithic of Europe: Papers in Honour of Alasdair Whittle*, pp. 249–278. Oxford: Oxbow Books.
- **Bevins, R.E., Pearce, N.J.G., Parker Pearson, M. & Ixer, R.A.** (2022). Identification of the source of dolerites used at the Waun Mawn stone circle in the Mynydd Preseli, west Wales and implications for the proposed link with Stonehenge. *Journal of Archaeological Science: Reports* 45: 103556.
- **Bird, D., Miranda, L., Vander Linden, M., Robinson, E., Seguin, R.K., Bocinsky, R.K., Gilford, C., d'Alpoim Guedes, J., Kohler, T.A. & Freeman, J.** (2022). p3k14c, a synthetic global database of archaeological radiocarbon dates. *Scientific Data* 9: 27.
- **Bronk Ramsey, C.** (2009). Bayesian analysis of radiocarbon dates. *Radiocarbon* 51(1): 337–360.
- **Bronk Ramsey, C. & Bayliss, A.** (2000). Dating Stonehenge. In K. Lockyear, T.J.T. Sly & V. Mihailescu-Bîrliba (eds), *CAA 96: Computer Applications and Quantitative Methods in Archaeology*, BAR S845, pp. 29–39. Oxford: Archaeopress.
- **Case, H.** (1997). Stonehenge revisited. *Wiltshire Archaeological and Natural History Magazine* 90: 161–168.
- **Cleal, R.M.J., Walker, K.E. & Montague, R.** (1995). *Stonehenge in its Landscape: Twentieth-Century Excavations*. English Heritage Archaeological Report 10. London: English Heritage.
- **Clutton-Brock, J.** (1984). *Excavations at Grimes Graves, Norfolk, 1972–1976. Fascicule 1: Neolithic Antler Picks from Grimes Graves, Norfolk, and Durrington Walls, Wiltshire: A Biometrical Analysis*. London: British Museum Publications.
- **Craig, O.E. et al.** (2015). Feeding Stonehenge: cuisine and consumption at the Late Neolithic site of Durrington Walls. *Antiquity* 89(347): 1096–1109.
- **Darvill, T.** (2022). Mythical rings? Waun Mawn and Stonehenge Stage 1. *Antiquity* 96(390): 1515–1529.
- **Darvill, T., Marshall, P., Parker Pearson, M. & Wainwright, G.** (2012). Stonehenge remodelled. *Antiquity* 86(334): 1021–1040.
- **Daw, T.** (2026). *Wessex Neolithic Dates: An Open Catalogue and Claim-by-Claim Audit of Published Radiocarbon and Luminescence Measurements* (Version 4.3). Available at https://chronology.sarsen.org/ (https://doi.org/10.13140/RG.2.2.30998.59201; CC BY 4.0).
- **Evans, J., Parker Pearson, M., Madgwick, R. et al.** (2025). Sequential multi-isotope sampling through a *Bos taurus* tooth from Stonehenge, to assess comparative sources and incorporation times of strontium and lead. *Journal of Archaeological Science* 180: 106269. https://doi.org/10.1016/j.jas.2025.106269.
- **Gaffney, V. et al.** (2020). A massive, Late Neolithic pit structure associated with Durrington Walls Henge. *Internet Archaeology* 55. https://doi.org/10.11141/ia.55.4.
- **Marshall, P., Darvill, T., Parker Pearson, M. & Wainwright, G.** (2012). *Stonehenge, Amesbury, Wiltshire: Chronological Modelling*. English Heritage Research Report Series 1-2012.
- **Marshall, P., Bayliss, A., Leary, J., Campbell, G., Worley, F., Bronk Ramsey, C. & Cook, G.** (2013). The Silbury chronology. In J. Leary, D. Field & G. Campbell (eds), *Silbury Hill: The Largest Prehistoric Mound in Europe*, pp. 97–116. Swindon: English Heritage.
- **Marshall, P., Chadburn, A., Hajdas, I., Dee, M. & Pollard, J.** (2024). *Woodhenge, Durrington, Wiltshire: Radiocarbon Dating and Chronological Modelling*. Historic England Research Report Series 94/2024.
- **Nicholls, G. & Jones, M.** (2001). Radiocarbon dating with temporal order constraints. *Journal of the Royal Statistical Society: Series C (Applied Statistics)* 50(4): 503–521.
- **Parker Pearson, M. et al.** (2007). The age of Stonehenge. *Antiquity* 81(313): 617–639.
- **Parker Pearson, M. et al.** (2009). Who was buried at Stonehenge? *Antiquity* 83(319): 23–39.
- **Parker Pearson, M. et al.** (2015). Craig Rhos-y-felin: a Welsh bluestone megalith quarry for Stonehenge. *Antiquity* 89(348): 1331–1352.
- **Parker Pearson, M. et al.** (2019). Megalith quarries for Stonehenge's bluestones. *Antiquity* 93(367): 45–62.
- **Parker Pearson, M. et al.** (2020). *Stonehenge for the Ancestors, Part 1: Landscape and Monuments*. Leiden: Sidestone Press.
- **Parker Pearson, M. et al.** (2021). The original Stonehenge? A dismantled stone circle in the Preseli Hills of west Wales. *Antiquity* 95(379): 85–103.
- **Parker Pearson, M. et al.** (2022a). *Stonehenge for the Ancestors. Part 2: Synthesis*. Leiden: Sidestone Press.
- **Parker Pearson, M. et al.** (2022b). How Waun Mawn stone circle was designed and built, and when the Bluestones arrived at Stonehenge: a response to Darvill. *Antiquity* 96(390): 1530–1537. https://doi.org/10.15184/aqy.2022.132.
- **Pollard, J. et al.** (2020). *West Kennet Palisades, Avebury: an interim report on the Summer 2019 excavations*. Living with Monuments Project interim report.
- **Reimer, P.J. et al.** (2020). The IntCal20 Northern Hemisphere radiocarbon age calibration curve (0–55 cal kBP). *Radiocarbon* 62(4): 725–757.
- **Serjeantson, D.** (1995). Animal bone. In R.M.J. Cleal, K.E. Walker & R. Montague, *Stonehenge in its Landscape*, pp. 437–451. London: English Heritage.
- **Ward, G.K. & Wilson, S.R.** (1978). Procedures for comparing and combining radiocarbon age determinations: a critique. *Archaeometry* 20(1): 19–31.
- **Willis, C., Marshall, P., McKinley, J., Pitts, M., Pollard, J., Richards, C., Richards, J., Thomas, J., Waldron, T., Welham, K. & Parker Pearson, M.** (2016). The dead of Stonehenge. *Antiquity* 90(350): 337–356.
- **Worley, F. & Serjeantson, D.** (2014). Red deer antlers in Neolithic Britain and their use in the construction of monuments. In K. Baker, R. Carden & R. Madgwick (eds), *Deer and People*, pp. 119–131. Oxford: Windgather Press.
- **Wysocki, M., Bayliss, A. & Whittle, A.** (2007). Serious mortality: the date of the Fussell's Lodge long barrow. *Cambridge Archaeological Journal* 17(S1): 65–84.
