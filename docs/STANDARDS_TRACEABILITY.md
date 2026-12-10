# Standards Traceability & Ground-Truth Reference Cache

> **Purpose:** Permanent, compact citation map extracted directly from local ground-truth reference documents in `references/` (gitignored) so future development and defense reviews do not need to re-read raw multi-megabyte PDFs/TXTs.  
> **Audit Note:** `DPWH DO 75, s. 2024` was not found in `references/` during this audit; all clauses below are verified directly against the 8 reference files present locally.

---

## 1. NSCP 2015 — National Structural Code of the Philippines (Vol. 1, 7th Ed., ASEP)

Source file: `references/NSCP_2015.txt` (Chapter 3 — Earthworks and Foundations, pp. 3-5 to 3-14)

| Section / Table | Exact Ground-Truth Provision | App Mapping & Status |
|---|---|---|
| **Sec. 302.4.1** *(p. 3-5)* | Geotechnical report provisions may be waived for minor fills (`H < 2.0 m`) not intended to support structures. | Reference context only (field fill/borehole depth design is outside single-sample lab index scope). |
| **Sec. 303.1** *(p. 3-8)* | Exhaustive geotechnical study required for structures **2 storeys or higher**, or questionable/expansive/liquefiable/organic/compressible soils, or GWT within `1.5 m` below lowest floor, or when piles/ground improvement are anticipated. | Anchors Preliminary Laboratory Index Screening disclaimer (`scopeNote`). |
| **Table 303-1** *(p. 3-8)* | **Minimum required boreholes per structure** (footprint area $A$ in $\text{m}^2$):<br>• $A < 50\text{ m}^2$: **1 borehole**<br>• $50 \le A \le 500\text{ m}^2$: **2 boreholes**<br>• $A > 500\text{ m}^2$: **$2 + \lceil A / 1000 \rceil$** *(rounded up to nearest integer)* | Reference context only (borehole exploration layout is outside app scope). |
| **Sec. 303.2** *(p. 3-9)* | Soil definition and classification for Table 304-1 **shall be according to ASTM D-2487**. | Directly implemented by `+core/classifyUSCS.m`. |
| **Sec. 303.4** *(p. 3-9)* | **Liquefaction Study** is warranted if **both** conditions occur:<br>1. **Shallow groundwater, `≤ 2 m`**, AND<br>2. **Unconsolidated saturated sandy alluvium (`SPT N < 15`)**. *(Also see Sec. 303.9 for PGA per Sec. 208.6.2.)* | Triggers liquefaction verification caution in `+core/evaluateSuitability.m` whenever sandy soils (`SW`/`SP`/`SM`/`SP-SM`/`SW-SM`/`SC-SM`) are evaluated under `Shallow Building Foundation` (since GWT and SPT $N$ are not measured by this app). |
| **Sec. 303.5** *(p. 3-9)* | **Expansive Soils** — soils meeting **all four** provisions:<br>1. `PI ≥ 15` (ASTM D4318)<br>2. `> 10%` passing No. 200 (`75 μm`, ASTM D422)<br>3. `> 10%` smaller than `5 μm` (hydrometer, ASTM D422)<br>4. **Expansion Index > 20** (ASTM D4829) *(Item 4 alone suffices)*. | Matches `PI ≥ 15` swell risk threshold in `evaluateSuitability.m`; explicitly notes that confirming NSCP 303.5 expansive status requires hydrometer `< 5 μm` or ASTM D4829 Expansion Index. |
| **Sec. 304.2 & Table 304-1** *(pp. 3-13–3-14)* | **Presumptive Allowable Foundation & Lateral Pressures** (min. 300 mm width & 300 mm embedment; **excluded** for mud, organic silt/clay, peat, or unprepared fill):<br>• Class 3 (`GW`, `GP`): **$q_{\text{all}} = 100\text{ kPa}$**, lateral `30 kPa/m`, sliding coeff `0.35`<br>• Class 4 (`SW`, `SP`, `SM`, `SC`, `GM`, `GC`): **$q_{\text{all}} = 75\text{ kPa}$**, lateral `25 kPa/m`, sliding coeff `0.25`<br>• Class 5 (`CL`, `ML`, `MH`, `CH`): **$q_{\text{all}} = 50\text{ kPa}$** *(no width increase)*, lateral `15 kPa/m`, sliding `7 kPa` | Referenced in documentation & foundation advisory (app does not output design $q_{\text{all}}$ without site inspection/SPT). |

---

## 2. DPWH DGCS Volume 2C — Geological and Geotechnical Investigation (2015)

Source file: `references/DGCS-2C.txt` (Chapter 4, pp. 4-1 to 4-8; Annex B SPT/sampling, pp. B-5 to B-7)

| Section / Table | Exact Ground-Truth Provision | App Mapping & Status |
|---|---|---|
| **Sec. 4.2.1 — Roads** *(pp. 4-4–4-5)* | **Spacing:** `250 m` (`> 300 vpd` or heterogeneous) / `500 m` (`≤ 300 vpd` or homogeneous); reduced for soft/marshy or karst (`50 m`).<br>**Depth:** Light cut/fill (`≤ 1 m` height): max **`1.5 m` below proposed subgrade**. Deeper cuts: **`2.0 m` below base of cutting**. Soft clay / marshland: may reach `20–25 m` (CPT recommended). | Reference context only (field boring layout & depth outside lab index app scope). |
| **Sec. 4.2.2 — Roads Lab Data** *(p. 4-5)* | Required lab tests: mechanical sieve, hydrometer, specific gravity, Atterberg limits, moisture-density (Proctor), **CBR**, and natural moisture content. | Confirms our `scopeNote` exclusions (no hydrometer, Proctor, or CBR). |
| **Sec. 4.3.1 & Table 4-2 — Bridges** *(pp. 4-5–4-6)* | Unidentified bridge foundations: **`30 m`** or `3 m` into sound rock. Shallow bridge footings: penetrate unsuitable strata into competent bearing stratum. | Confirms bridge & deep foundation studies are outside lab index scope. |
| **Sec. 4.4.1 & Tables 4-3, 4-4 — Retaining Walls & Cuts** *(pp. 4-6–4-7)* | **Spacing:** Min. 1 boring per wall; `≤ 30 m` spacing for walls `> 30 m` long.<br>**Depth (Table 4-4):** **`0.75 to 1.5 × wall height`** below final ground line; if deep stability/settlement concern, continue until **3 successive SPT `N > 30`**. | Reference context only (field exploration depth outside app scope). |
| **Sec. 4.5.1 — Structures** *(p. 4-8)* | **Spacing:** Corners + center (min. 4 corners + interior for large low-load warehouses).<br>**Depth (large structures):** **`30 m`** or until **3 successive SPT `N > 30`**. | Confirms deep structural boring investigations are outside lab index scope. |
| **Annex B — SPT & Sampling** *(L4525–4605)* | Standard SPT / split-spoon sampling interval: **`≤ 1.5 m` (5 ft)** in homogeneous strata and at **every change of strata**. Depth recorded to `0.030 m` (`0.1 ft`). | Reference context only (in-situ SPT sampling is outside app scope). |

---

## 3. DPWH Blue Book Volume II — Standard Specifications for Highways, Bridges and Airports

Source file: `references/DPWH-BB-V2.txt` (Part C Earthwork & Part D Subbase/Base Course)

| Item / Subsection | Exact Ground-Truth Provision | App Mapping & Status |
|---|---|---|
| **Item 102 — Excavation** *(pp. 10–12)* | Covers roadway, drainage, borrow excavation, and removal/disposal of unsuitable material from roadbed and beneath embankments. | Referenced for undercut-and-replace recommendations. |
| **Item 104.2 (1) — Selected Borrow, for Topping** *(p. 17)* | • **100% passing `75 mm` (3 in.)** square opening sieve<br>• **`≤ 15%` passing `0.075 mm` (No. 200)** (AASHTO T 11)<br>• **`LL ≤ 30`** (AASHTO T 89)<br>• **`PI ≤ 6`** (AASHTO T 90) | Explicitly checked in `+core/evaluateSuitability.m` for `Highway Subgrade` & `Retaining Wall Backfill`. |
| **Item 104.2 (2) — Unsuitable Material** *(p. 17)* | Prohibited in embankments:<br>• (a) grass, roots, sewerage<br>• (b) organic soils (peat, muck)<br>• (c) **`LL > 80` and/or `PI > 55`**<br>• (d) natural water content `> 100%`<br>• (e) natural density `≤ 800 kg/m³` | Criterion **(c)** (`LL > 80 || PI > 55`) enforced in `+core/evaluateSuitability.m` to force `UNSUITABLE (POOR)` for highway embankment/backfill; (a, b, d, e) noted in scope disclaimer. |
| **Item 104.3 — Embankment Compaction** *(pp. 17–19)* | Scarify existing ground `150 mm`; place embankment in horizontal layers **`≤ 200 mm` loose thickness**; compact to required MDD (AASHTO T 99 / T 180). | Reflected in lift-compaction recommendations (`≤ 200 mm` loose lifts). |
| **Item 200.2 — Aggregate Subbase Course** *(pp. 25–26)* | Passing `50 mm` = `100%`, `25 mm` = `55–85%`, `9.5 mm` = `40–75%`, `No. 200` = `0–12%`; **`Pass No. 200 ≤ 0.66 × Pass No. 40`**; **`LL ≤ 35`**, **`PI ≤ 12`**; LA Abrasion `≤ 50%`; soaked **CBR `≥ 25%`** (AASHTO T 180 Method D); max compacted lift `150 mm`. | Reference benchmark in docs (CBR & LA Abrasion outside app scope). |
| **Item 201.2 — Aggregate Base Course** *(pp. 27–28)* | Grading A (`37.5 mm` 100%, `No. 200` `2–14%`) or B (`25 mm` 100%, `No. 200` `5–15%`); **`Pass No. 200 ≤ 0.66 × Pass No. 40`**; **`LL ≤ 25`**, **`PI ≤ 6`**. | Reference benchmark in docs. |

---

## 4. ASTM D2487-06 (USCS) & AASHTO M 145

Sources: `references/_cache/ASTM-D2487.txt`, `references/AASHTO-M-145.txt`

| Standard & Clause | Exact Ground-Truth Rule | Code Audit Verdict |
|---|---|---|
| **ASTM D2487 Sec. 1.2 & 9.5** | Group symbols apply strictly to the **minus `75 mm` (3-in.) fraction**; `+75 mm` cobbles/boulders reported separately. | **Aligned** (`SieveTable` starts at `75 mm`). |
| **ASTM D2487 Sec. 9.4** | **Hydrometer analysis is NOT necessary for USCS soil classification** (only needed if `< 5 μm` or full PSD below No. 200 is required). | **Important clarification** for `scopeNote` & defense! |
| **ASTM D2487 Sec. 11.1 & Table 1** | Fine-grained (`≥ 50%` passing No. 200):<br>• `CL-ML`: **on or above A-Line** and `4 ≤ PI ≤ 7`<br>• `CL`: `LL < 50`, **on or above A-Line** (`PI ≥ PI_A`), and `PI > 7`<br>• `ML`: `LL < 50`, below A-Line (`PI < PI_A`) **or `PI < 4`**<br>• `CH`: `LL ≥ 50`, **on or above A-Line**<br>• `MH`: `LL ≥ 50`, below A-Line | **FIXED & VERIFIED** in `+core/classifyUSCS.m` (Test 9c). |
| **ASTM D2487 Sec. 11.3 / 3.1.3** | Organic soils (`OL`/`OH`): $\text{LL}_{\text{oven-dried}} / \text{LL}_{\text{not-dried}} < 0.75$. Peat (`Pt`): visual/fibrous organic matter. | Out of scope (inorganic mineral soils only); clearly stated in `scopeNote`. |
| **ASTM D2487 Sec. 12.1–12.3** | Coarse (`< 50%` fines): Gravel if `% Gravel > % Sand` (`> 50%` of coarse retained on No. 4); Sand if `% Sand ≥ % Gravel`. Clean (`< 5%` fines): `GW` needs `Cu ≥ 4` & `1 ≤ Cc ≤ 3`; `SW` needs `Cu ≥ 6` & `1 ≤ Cc ≤ 3`. | **Aligned** in `classifyUSCS.m`. |
| **ASTM D2487 Sec. 12.4** | Coarse with `> 12%` fines: `GC`/`SC` if `PI ≥ PI_A && PI > 7`; `GC-GM`/`SC-SM` if fines plot in `CL-ML` hatched zone (`4 ≤ PI ≤ 7 && PI ≥ PI_A`); `GM`/`SM` if `PI < PI_A || PI < 4`. | **Aligned** in `classifyUSCS.m`. |
| **ASTM D2487 Sec. 12.5 & NOTE 10** | Coarse with **`5% to 12%` fines** (dual symbol):<br>• If fines plot as `CL`/`CH` (`PI ≥ PI_A && PI > 7`) → `*-GC` / `*-SC` (*with clay*)<br>• **NOTE 10:** If fines plot as `CL-ML` (`4 ≤ PI ≤ 7 && PI ≥ PI_A`) → **`*-GC` / `*-SC` (*with silty clay*)** *(e.g. 10% fines, LL=20, PI=6 → `SP-SC`)*<br>• If fines plot as `ML`/`MH` (`PI < PI_A || PI < 4`) → `*-GM` / `*-SM` (*with silt*) | **FIXED & VERIFIED** in `+core/classifyUSCS.m` (Tests 9a & 9b). |
| **AASHTO M 145 Table 1, Table 2 & Sec. 6–7** | Left-to-right elimination (`A-1-a` → `A-1-b` → `A-3` → `A-2-4..7` for `≤ 35%` passing No. 200; `A-4..A-7-6` for `> 35%`).<br>`GI = (F - 35)[0.2 + 0.005(LL - 40)] + 0.01(F - 15)(PI - 10)` rounded to nearest whole number, floored at `0`; `A-2-6`/`A-2-7` use PI term only; `A-1`, `A-3`, `A-2-4`, `A-2-5` and NP soils (Sec. 7.1.6) have `GI = 0`. `GI = 0` = good, `GI ≥ 20` = very poor (Sec. 7.3). | **Aligned & Verified** in `+core/classifyAASHTO.m` (incl. Sec. 7.1.6 NP guard, Test 9d). |

---

## 5. Lab QA Checks — ASTM D4318-17 & ASTM D6913

Sources: `references/ASTM-D4318-17.txt`, `references/ASTM-D6913.txt`

| Standard & Clause | Exact Lab Procedure / QA Requirement | App Status |
|---|---|---|
| **ASTM D4318-17 Sec. 12** | **Method A (Multipoint LL):** Tested on minus No. 40 (`425 μm`) fraction. Requires **3 trials** spanning `25–35`, `20–30`, and `15–25` blows (groove closed `13 mm`). Method B (One-Point): `20–30` blows only. | App checks inverted flow curve (`slope ≥ 0`) and `R² < 0.85`; recommended future/optional QA warning if blow counts do not bracket `15–35`. |
| **ASTM D4318-17 Sec. 4.3 / 16** | **Plastic Limit (PL):** Roll soil into `3.2 mm` (`1/8 in.`) thread until crumbling; report `NP` if thread cannot be rolled or `PL ≥ LL`. | App traps `PL > LL + 0.5` and handles `NP`. |
| **ASTM D6913 Sec. 11 & 12** | Mechanical sieving `75 mm` down to `0.075 mm`; **composite sieving loss limit `≤ 0.5%` / `≤ 2%`** depending on stage; avoid sieve overloading. | App validates non-negative weights and positive total mass; composite sieving & sieve loss % are lab prep steps upstream of table entry. |

---

## 6. Probset Cross-Check Summary (`+core/` Executed in MATLAB)

Verified by running `+core/computeGradation.m`, `classifyUSCS.m`, and `classifyAASHTO.m` directly against worked problems in `references/SC-Numericals.txt` and `references/GTech-Sample-Problems.txt` (Besavilla Review Center), plus ASTM D2487-06 edge cases:

| Problem Source | Key Inputs | Published Answer | Current `+core/` Output | Audit Verdict |
|---|---|---|---|---|
| `SC-Numericals` Ex. 3.1 | No.4=100, No.10=93.2, No.40=81, No.200=60.2; LL=41.2, PL=15.5 | `A-7-6 (12)` | `A-7-6 (12)` | **PASS (Exact)** |
| `SC-Numericals` Ex. 3.2 | 3/8"=100, No.4=76.5, No.10=60, No.40=39.7, No.200=15.2; LL=31.6, PL=12.8 | `SC` | `SC` | **PASS (Exact)** |
| `SC-Numericals` Ex. 3.3 | 1"=100 .. No.4=48, No.10=30, No.40=17, No.100=10, No.200=2; NP | `GW` | `GW` (`Cu=60.04, Cc=2.96`) | **PASS (Exact)** |
| `SC-Numericals` Ex. 3.4 | No.4=100, No.10=93.2, No.40=81, No.200=60.2; LL=44, PL=18 | `CL` | `CL` | **PASS (Exact)** |
| `SC-Numericals` Ex. 3.5 / 3.6 | No.4=85, No.10=70, No.40=66, No.200=41; LL=33, PI=13 | `SC` / `A-6 (0)`* | `SC` / `A-6 (2)` | **PASS (`+core/` right)** — Book printed `0.02` instead of `0.2` in GI formula (`(41-35)[0.2+0.005(33-40)]+0.01(26)(3) = 1.77 → 2`). |
| `Besavilla` USCS Sample A | #4=90 .. #100=9, #200=4; NP | `SW` | `SW` (`Cu=13.81, Cc=1.29`) | **PASS (Exact)** |
| `Besavilla` USCS / AASHTO B | #4=100 .. #40=51, #200=33; LL=46, PL=29 (PI=17) | `SC`* / `A-2-7 (1)` | `SM` / `A-2-7 (1)` | **AASHTO PASS; USCS `+core/` right** — A-Line at LL=46 is `0.73(46-20)=18.98 > PI=17`, so ASTM D2487 gives `SM` (answer-key typo in review sheet). |
| `Besavilla` USCS / AASHTO C | #4=100 .. #40=84, #200=63; LL=47, PL=24 (PI=23) | `CL` / `A-7-6 (13)` | `CL` / `A-7-6 (13)` | **PASS (Exact)** |
| `Besavilla` AASHTO Soil A | #10=92, #40=53, #200=17; LL=35, PL=20 (PI=15) | `A-2-6 (0)` | `A-2-6 (0)` | **PASS (Exact)** |
| `ASTM D2487-06` Sec. 12.5 Note 10 | Sand, 10% fines; LL=20, PL=14 (PI=6, `CL-ML`) | `SP-SC` | **`SP-SC`** | **PASS (Fixed & Verified — Test 9a)** |
| `ASTM D2487-06` `PI < 4` above A-line | Sand, 8% fines; LL=22, PL=20 (PI=2, `ML`) | `SP-SM` | **`SP-SM`** | **PASS (Fixed & Verified — Test 9b)** |
