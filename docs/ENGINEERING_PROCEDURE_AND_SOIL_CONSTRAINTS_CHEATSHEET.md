# Geotechnical Engineering Procedure & Soil Constraints Cheat Sheet

**Project:** `SoilClassifierApp` (BSCE Computer Programming — Group 2)  
**Purpose:** Fast-reference Q&A defense guide linking every laboratory procedure, soil behavior constraint, and project suitability rule in `+core/` directly to your **Official Reference List** (`docs/SoilClassifierApp_Final_Documentation.html`, p. 18), complete with verified **Chapters, Sections, Tables, and Page Numbers**.

> **Citation Legend:**  
> - **`[R1]`–`[R9]`** = Entries already in your Official Reference List (`SoilClassifierApp_Final_Documentation.html`, p. 18).  
> - **Page numbers** for `[R1]`–`[R5]`, `[R8]`, and `[R9]` are verified directly against your local `references/` files.  
> - **`[R7]` (Das & Sobhan, 2018, 9th ed.)** is cited by verified **Chapter / Section / Table** (exact page numbers depend on print/SI edition).  
> - **`[SUPP]`** = Supplemental geotechnical manuals (USBR, NAVFAC, FHWA, USACE, US EPA) used for preliminary screening heuristics in `+core/evaluateSuitability.m` that are *not* currently listed on p. 18 of your Final Documentation (cite as supplemental industry practice if asked).

---

## 1. Official Reference Key (Matched to Final Documentation, p. 18)

| Tag | Reference | Scope in `SoilClassifierApp` |
|---|---|---|
| **`[R1]`** | **AASHTO (2017).** *AASHTO M 145-91: Classification of Soils and Soil-Aggregate Mixtures for Highway Construction Purposes.* | AASHTO groups (`A-1-a`–`A-7-6`), Group Index (`GI`), highway subgrade ratings (`pp. M 145-1 to M 145-8`). |
| **`[R2]`** | **ASEP (2015).** *National Structural Code of the Philippines (NSCP 2015), Vol. I* (7th ed., Ch. 3). | Philippine building geotechnical scope, borehole count, USCS mandate, liquefaction trigger, expansive soil criteria, presumptive bearing values (`pp. 3-5 to 3-14`). |
| **`[R3]`** | **ASTM International (2006).** *ASTM D2487-06: Unified Soil Classification System (USCS).* | Inorganic mineral soil symbols, Casagrande chart, A-Line, dual symbols (`5%–12%` fines), organic exclusion (`pp. 1–8`). |
| **`[R4]`** | **ASTM International (2017).** *ASTM D4318-17: Liquid Limit, Plastic Limit, and Plasticity Index.* | Multipoint LL at `N = 25` blows, `3.2 mm` PL thread rolling, Non-Plastic (`NP`) rules (`pp. 3, 8–13`). |
| **`[R5]`** | **ASTM International (2017).** *ASTM D6913/D6913M-17: Particle-Size Distribution Using Sieve Analysis.* | Mechanical sieving (`75 mm` down to `0.075 mm`), sieving mass-loss QA (`pp. 2–3, 14–23`). |
| **`[R6]`** | **Besavilla, V. I. (2018).** *Geotechnical Engineering Review Problems and Solutions.* | Independent worked USCS & AASHTO verification benchmarks (`tests/testVerification.m`, Test 10). |
| **`[R7]`** | **Das, B. M., & Sobhan, K. (2018).** *Principles of Geotechnical Engineering* (9th ed.). | Gradation (`Ch. 2`), Plasticity (`Ch. 4`), Classification (`Ch. 5`), Compaction & Rollers (`Ch. 6`), Permeability & Hazen (`Ch. 7`), Seepage (`Ch. 8`), Compressibility (`Ch. 11`), Shear Strength (`Ch. 12`), Lateral Earth Pressure (`Ch. 13–14`), Shallow Foundations (`Ch. 16`), Subsoil Exploration (`Ch. 17`). |
| **`[R8]`** | **DPWH (2013).** *Standard Specifications for Public Works and Highways, Vol. II (Blue Book).* | Part C Earthwork: Unsuitable removal (`Item 102`), Selected Borrow & Unsuitable limits (`Item 104.2`), compaction lifts (`Item 104.3`), Subgrade Prep (`Item 105`), Subbase/Base (`Items 200–201`), Lime Stabilization (`Item 203`) (`pp. 10–30`). |
| **`[R9]`** | **DPWH (2015).** *DGCS Vol. 2C: Geological and Geotechnical Investigation.* | Field borehole spacing/depths for roads, bridges, retaining walls, and buildings (`Ch. 4, pp. 4-4 to 4-8`); SPT sampling (`Annex B, pp. B-2 to B-6`). |

---

## 2. End-to-End Philippine Geotechnical Engineering Procedure

This is the exact field-to-design workflow and **where `SoilClassifierApp` sits (Steps 2–4)**:

| Stage | Engineering Procedure & Mandatory Constraints | Exact Citation (Ref, Chapter, Section, Page) | In App? |
|---|---|---|---|
| **1. Field Exploration & Sampling** | • **Buildings:** Full geotech report required for `≥ 2 storeys`, questionable/expansive/liquefiable/organic soils, or `GWT ≤ 1.5 m`. Min. boreholes: `< 50 m²` → 1; `50–500 m²` → 2; `> 500 m²` → `2 + ceil(A/1000)`.<br>• **Roads:** Boreholes every `250 m` (`> 300 vpd` or variable) or `500 m` (`≤ 300 vpd`), `50 m` in soft/karst; depth `1.5 m` (cut/fill `≤ 1 m`), `2.0 m` (deeper cuts), up to `20–25 m` in soft clay.<br>• **Retaining Walls:** Min. 1 per wall (`≤ 30 m` spacing if `L > 30 m`); depth `0.75–1.5 × H` or 3 successive `SPT N > 30`.<br>• **Bridges / Large Structures:** `30 m` depth (or `3 m` into sound rock / 3 successive `N > 30`).<br>• **SPT Sampling:** Split-spoon at `≤ 1.5 m` intervals and every stratum change. | **`[R2]`** Ch. 3, Sec. 302.4.1 (p. 3-5), Sec. 303.1 & Table 303-1 (p. 3-8)<br>**`[R9]`** Ch. 4, Sec. 4.2.1 (pp. 4-4–4-5), Sec. 4.3.1 & Table 4-2 (pp. 4-5–4-6), Sec. 4.4.1 & Tables 4-3, 4-4 (pp. 4-6–4-7), Sec. 4.5.1 (p. 4-8); Annex B (pp. B-2–B-6)<br>**`[R7]`** Ch. 17 | **Outside App** *(Field phase)* |
| **2. Lab Index Testing & QA** | • **Mechanical Sieve Analysis:** Sieve `75 mm` (3-in.) down to `0.075 mm` (No. 200); `+75 mm` reported separately; control sieving mass loss (`≤ 0.5%` / `≤ 2.0%`); compute `% Gravel`, `% Sand`, `% Fines`, $D_{10}, D_{30}, D_{60}, C_u, C_c$.<br>• **Atterberg Limits:** Minus No. 40 (`425 μm`) fraction; Method A multipoint LL (`3` trials across `25–35`, `20–30`, `15–25` blows) interpolated at `N = 25` blows; PL rolled to `3.2 mm` (`1/8 in.`) thread; report `NP` if thread cannot be rolled or `PL ≥ LL`.<br>• **Hydrometer Note:** *Not* required for USCS classification, but required if verifying `< 5 μm` expansive clay fraction. | **`[R5]`** Sec. 11–12 (pp. 2–3, 14, 17–18, 21–23)<br>**`[R3]`** Sec. 1.2 (p. 1), Sec. 9.4–9.5 (p. 7)<br>**`[R4]`** Sec. 4.3 (pp. 3, 11–12), Sec. 12 (pp. 8–9, 11, 13), Sec. 16 (p. 11)<br>**`[R7]`** Ch. 2 & Ch. 4 | **YES** (`computeGradation.m`, `computeAtterberg.m`) |
| **3. Soil Classification** | • **USCS (Required by NSCP):** Inorganic mineral soils only (`< 50%` fines = Coarse; `≥ 50%` fines = Fine). Clean coarse (`< 5%`): `GW` (`Cu ≥ 4, 1 ≤ Cc ≤ 3`), `SW` (`Cu ≥ 6, 1 ≤ Cc ≤ 3`). Dual coarse (`5%–12%`): `CL-ML` fines → `*-GC`/`*-SC` (Note 10). Fine: A-Line `PI = 0.73(LL − 20)`; `CL-ML` (`4 ≤ PI ≤ 7` on/above A-Line); `CL`/`CH` on/above A-Line; `ML`/`MH` below A-Line or `PI < 4`.<br>• **AASHTO (Highway Standard):** Left-to-right elimination (`≤ 35%` fines → `A-1`..`A-2-7`; `> 35%` → `A-4`..`A-7-6`); Group Index `GI` rounded, floored at `0` (`GI = 0` for `NP`, `A-1`, `A-3`, `A-2-4`, `A-2-5`; PI-term only for `A-2-6`/`A-2-7`). | **`[R2]`** Ch. 3, Sec. 303.2 (p. 3-9)<br>**`[R3]`** Table 1 (pp. 2–3), Figs. 1–5 (pp. 4–6), Sec. 11.1–11.4 (p. 7), Sec. 12.1–12.5 & Note 10 (p. 8)<br>**`[R1]`** Tables 1–2 (p. M 145-2), Sec. 3.2 & 5 (pp. M 145-3–4), Sec. 6 (pp. M 145-5–6), Sec. 7.1.6 (p. M 145-7)<br>**`[R7]`** Ch. 5 | **YES** (`classifyUSCS.m`, `classifyAASHTO.m`) |
| **4. Preliminary Suitability Screening** | • Evaluate suitability for **Highway Subgrade**, **Shallow Building Foundation**, **Retaining Wall Backfill**, and **Earth Dam / Pond Liner**.<br>• Estimate drainage/permeability (Hazen guarded to uniform clean sands), shrink-swell hazard (`PI` + NSCP 303.5), compaction roller & DPWH `≤ 200 mm` lifts, stabilization need, and NSCP 303.4 liquefaction caution. | **`[R1]`** Sec. 7.1.1–7.1.2 (p. M 145-7), Sec. 7.3 (p. M 145-8)<br>**`[R2]`** Ch. 3, Sec. 303.4–303.5 (p. 3-9), Table 304-1 (pp. 3-13–3-14)<br>**`[R8]`** Part C, Items 102, 104.2, 104.3 (pp. 10–13, 18–20)<br>**`[R7]`** Ch. 6–8, 11–14, 16 | **YES** (`evaluateSuitability.m`) |
| **5. Final Design & Permitting** | • **Roads:** Proctor OMC/MDD (AASHTO T 99/T 180), soaked CBR (AASHTO T 193), FDT (AASHTO T 191/T 205), LA Abrasion.<br>• **Buildings:** SPT $N_{60}$, GWT depth, liquefaction $FS_L$ (PGA per NSCP Sec. 208.6.2), triaxial/UCS, 1-D consolidation, Expansion Index (`ASTM D4829`), signed & sealed Geotech Report for OBO/DPWH. | **`[R2]`** Ch. 3, Sec. 303.1 (p. 3-8), Sec. 303.4–303.5 (p. 3-9), Sec. 303.9 & 304.1 (p. 3-12)<br>**`[R8]`** Item 104.3.3 (pp. 19–20), Items 200.2–201.2 (pp. 25–28)<br>**`[R9]`** Ch. 4, Sec. 4.2.2 (p. 4-5)<br>**`[R7]`** Ch. 6, 11, 12, 16, 17 | **Outside App** *(Mandatory sign-off)* |

---

## 3. Project-by-Project Engineering Constraints & Acceptance Rules

### Project A: Highway Subgrade & Embankment
*Code Basis: **`[R1]`** AASHTO M 145 + **`[R8]`** DPWH Blue Book Vol. II + **`[R9]`** DPWH DGCS Vol. 2C + **`[R7]`** Das & Sobhan Ch. 5–6.*

| Decision / Constraint | Exact Quantitative Rule | Exact Citation |
|---|---|---|
| **Disqualified / Unsuitable Material** | Prohibited in embankments if **`LL > 80` and/or `PI > 55`** *(also organic/peat/muck, grass/roots, natural `w > 100%`, or natural density `≤ 800 kg/m³`)*. Must **undercut and replace**. | **`[R8]`** Part C, Item 104.2(2)(a)–(e) (p. 18); Item 102.2.9 (p. 13)<br>**`[R1]`** Sec. 5.3 (p. M 145-4, organic soils unsuitable) |
| **Selected Borrow for Topping** | **`100%` passing `75 mm` (3 in.)**, **`≤ 15%` passing `0.075 mm` (No. 200)**, **`LL ≤ 30`**, **`PI ≤ 6`**. | **`[R8]`** Part C, Item 104.2(1) (p. 18); Item 105.2 (p. 22, top `150 mm` of subgrade) |
| **SUITABLE (`GOOD`) Subgrade** | **`A-1-a`, `A-1-b`, `A-3`, `A-2-4`, `A-2-5`** — rated *"Excellent to Good"* / *"satisfactory as subgrade when properly drained and compacted"*; `GI = 0` = good. | **`[R1]`** Tables 1–2 (p. M 145-2); Sec. 7.1.1 (p. M 145-7); Sec. 7.3 (p. M 145-8) |
| **CAUTION (`FAIR`) Subgrade** | **`A-2-6`, `A-2-7`, `A-4`** — clayey granular or silty soils ranging from fair to poor; require drainage, moisture control near OMC, and subbase/thicker base. | **`[R1]`** Tables 1–2 (p. M 145-2); Sec. 7.1.2 (p. M 145-7) |
| **UNSUITABLE (`POOR`) Subgrade** | **`A-5`, `A-6`, `A-7-5`, `A-7-6`** (or DPWH Item 104.2 disqualified) — high clay/elastic silt plasticity causes pumping & swelling; `GI ≥ 20` = very poor. | **`[R1]`** Tables 1–2 (p. M 145-2); Sec. 7.1.2 (p. M 145-7); Sec. 7.3 (p. M 145-8) |
| **Compaction & Lift Control** | Scarify existing ground `150 mm`; place horizontal layers **`≤ 200 mm` loose thickness**; compact to MDD (AASHTO T 99 / T 180) verified via FDT (AASHTO T 191 / T 205). | **`[R8]`** Part C, Item 104.3 / 104.3.3 (pp. 18–20)<br>**`[R7]`** Ch. 6 (Proctor & Field Compaction) |
| **Subbase / Base Benchmarks *(Ref. only)*** | **Item 200 Subbase:** `No. 200 = 0–12%`, `Pass #200 ≤ 0.66 × Pass #40`, `LL ≤ 35`, `PI ≤ 12`, `CBR ≥ 25%`, `LA ≤ 50%`. **Item 201 Base:** `LL ≤ 25`, `PI ≤ 6`. **Item 203:** Lime-stabilized base option. | **`[R8]`** Part D, Item 200.2 (pp. 25–26), Item 201.2 (pp. 27–28), Item 203 (p. 30)<br>**`[R9]`** Ch. 4, Sec. 4.2.2 (p. 4-5) |

---

### Project B: Shallow Building Foundation
*Code Basis: **`[R2]`** NSCP 2015 Ch. 3 + **`[R3]`** ASTM D2487 + **`[R7]`** Das & Sobhan Ch. 11, 12, 16, 17 + **`[SUPP]`** USBR / NAVFAC DM 7.1.*

| Decision / Constraint | Exact Quantitative Rule | Exact Citation |
|---|---|---|
| **USCS Mandate & Presumptive Hierarchy** | Soil classification for Table 304-1 **shall follow ASTM D2487**. Presumptive allowable bearing (min. `300 mm` width & embedment; **excluded** for mud, organic, peat, unprepared fill):<br>• Class 3 (`GW`, `GP`): **$q_{\text{all}} = 100\text{ kPa}$**, lateral `30 kPa/m`, sliding `0.35`<br>• Class 4 (`SW`, `SP`, `SM`, `SC`, `GM`, `GC`): **$q_{\text{all}} = 75\text{ kPa}$**, lateral `25 kPa/m`, sliding `0.25`<br>• Class 5 (`CL`, `ML`, `MH`, `CH`): **$q_{\text{all}} = 50\text{ kPa}$**, lateral `15 kPa/m`, sliding `7 kPa` | **`[R2]`** Ch. 3, Sec. 303.2 (p. 3-9); Sec. 304.2 & Table 304-1 (pp. 3-13–3-14)<br>**`[R3]`** Table 1 (pp. 2–3) |
| **SUITABLE (`GOOD`) Screening** | Clean/slightly silty-clayey gravels & sands (`GW`, `GP`, `SW`, `SP`, and dual symbols starting with them) — favorable granular index profile & low consolidation settlement; **must verify relative density via SPT**. | **`[R2]`** Table 304-1 (pp. 3-13–3-14)<br>**`[R7]`** Ch. 11 & Ch. 16<br>**`[SUPP]`** USBR Earth Manual; NAVFAC DM 7.1 |
| **CAUTION (`FAIR`) Screening** | Dirty granular (`GM`, `GC`, `SM`, `SC`) or low-plasticity clay (`CL`, `CL-ML`) with **`PI ≤ 20`** — moderate bearing potential; requires SPT $N$-values, settlement check, and drainage control. | **`[R2]`** Table 304-1 (pp. 3-13–3-14); Sec. 303.11 (p. 3-12)<br>**`[R7]`** Ch. 11 & Ch. 16 |
| **UNSUITABLE (`POOR`) Screening** | High-plasticity clay (`CH`), elastic/low-plasticity silt (`MH`, `ML`), or `CL` with `PI > 20` — high compressibility / expansive risk; consider deep foundations or soil replacement. | **`[R2]`** Sec. 303.1 (p. 3-8), Sec. 303.5 (p. 3-9)<br>**`[R7]`** Ch. 11 (Consolidation) & Ch. 16 |
| **Liquefaction Study Trigger** | Mandatory caution on sandy soils (`SW`, `SP`, `SM`, `SP-SM`, `SW-SM`, `SC-SM`): liquefaction study warranted if **BOTH** (1) **shallow GWT `≤ 2 m`** AND (2) **unconsolidated saturated sandy alluvium (`SPT N < 15`)** occur. | **`[R2]`** Ch. 3, Sec. 303.4 (p. 3-9); Sec. 303.9 (p. 3-12, PGA per Sec. 208.6.2) |
| **Expansive Soil Verification** | Expansive if **all 4** hold: (1) `PI ≥ 15` (ASTM D4318), (2) `> 10%` passing No. 200, (3) `> 10%` `< 5 μm` (hydrometer), (4) `EI > 20` (ASTM D4829) *(Item 4 alone suffices)*. | **`[R2]`** Ch. 3, Sec. 303.5 (p. 3-9)<br>**`[R4]`** Sec. 12 & 16 (pp. 8–13) |

---

### Project C: Retaining Wall Backfill
*Code Basis: **`[R8]`** DPWH Blue Book Vol. II + **`[R9]`** DPWH DGCS Vol. 2C + **`[R7]`** Das & Sobhan Ch. 7, 13–14 + **`[SUPP]`** FHWA-NHI-10-024 (GEC 11) / AASHTO LRFD / NAVFAC DM 7.2.*

| Decision / Constraint | Exact Quantitative Rule | Exact Citation |
|---|---|---|
| **DPWH Unsuitable Disqualification** | **`LL > 80` and/or `PI > 55`** → immediately `UNSUITABLE (POOR)` due to severe lateral swell pressure and poor drainage. | **`[R8]`** Part C, Item 104.2(2)(c) (p. 18) |
| **SUITABLE (`GOOD`) Backfill** | **`Fines ≤ 12%` AND `PI ≤ 6`** — free-draining granular backfill prevents hydrostatic pore-pressure buildup behind the wall. Also checks DPWH Selected Borrow (`100% pass 75 mm`, `fines ≤ 15%`, `LL ≤ 30`, `PI ≤ 6`). | **`[R8]`** Part C, Item 104.2(1) (p. 18)<br>**`[R7]`** Ch. 7 & Ch. 13–14 (drainage & lateral pressure)<br>**`[SUPP]`** FHWA-NHI-10-024 (GEC 11); AASHTO LRFD (`≤ 15%` fines, `PI ≤ 6`); NAVFAC DM 7.2 |
| **CAUTION (`FAIR`) Backfill** | **`12% < Fines ≤ 25%` AND `PI ≤ 15`** — semi-pervious; mandatory weep holes and geotextile filter drains to prevent hydrostatic buildup. | **`[R7]`** Ch. 7, Ch. 13–14, Ch. 18 (geosynthetic filters)<br>**`[SUPP]`** NAVFAC DM 7.2 |
| **UNSUITABLE (`POOR`) Backfill** | **`Fines > 25%` OR `PI > 15`** — poor drainage, high lateral swell/at-rest earth pressures. | **`[R7]`** Ch. 13–14<br>**`[SUPP]`** NAVFAC DM 7.2 |
| **Compaction & Exploration Rules** | Place in **`≤ 200 mm` loose lifts** with filter/weep drainage (use lightweight compaction near wall face to avoid excess compaction-induced lateral stress). Field borings: `≤ 30 m` spacing, depth `0.75–1.5 × H`. | **`[R8]`** Part C, Item 104.3 (pp. 18–20)<br>**`[R9]`** Ch. 4, Sec. 4.4.1 & Tables 4-3, 4-4 (pp. 4-6–4-7)<br>**`[SUPP]`** NAVFAC DM 7.2 |

---

### Project D: Earth Dam / Pond Liner
*Code Basis: **`[R7]`** Das & Sobhan Ch. 6–8 + **`[SUPP]`** USBR Earth Manual; US EPA (EPA/600/R-93/182); Daniel (1993) / Benson.*

| Decision / Constraint | Exact Quantitative Rule | Exact Citation |
|---|---|---|
| **SUITABLE (`GOOD`) Barrier** | **`CL`, `CH`, `GC`, `SC` AND `Fines ≥ 25%`** — cohesive clay/clayey matrix provides low permeability; must confirm lab hydraulic conductivity **`k ≤ 1 × 10⁻⁷ cm/s`** (falling-head/flexible-wall). *Caveat for Q&A: `CH` gives very low $k$ for pond liners, but earth dam cores require extra shear-strength and desiccation-crack checks compared to `CL`/`SC`/`GC`.* | **`[R7]`** Ch. 7 (Table 7.1: clay `k < 10⁻⁷ cm/s`) & Ch. 8 (Seepage)<br>**`[SUPP]`** USBR Earth Manual; US EPA (EPA/600/R-93/182); Daniel (1993) (`≥ 20–30%` fines) |
| **CAUTION (`FAIR`) Barrier** | **`GM`, `SM`, `ML`, `CL-ML` AND `Fines ≥ 15%`** — moderate seepage (`10⁻³` to `10⁻⁷ cm/s`); requires heavy kneading compaction or bentonite/clay blending. | **`[R7]`** Ch. 7 (Table 7.1) & Ch. 8<br>**`[SUPP]`** USBR Earth Manual |
| **UNSUITABLE (`POOR`) Barrier** | Clean/low-fines gravels & sands (`GW`, `GP`, `SW`, `SP`, dual symbols `< 15%` fines) or `MH` — too porous/piping-prone to retain water without excessive seepage. | **`[R7]`** Ch. 7 (Table 7.1) & Ch. 8<br>**`[SUPP]`** USBR Earth Manual |
| **Compaction Moisture & Roller** | **Knead-compact (sheepsfoot/padfoot) wet of OMC** to break clods and create a dispersed clay fabric that minimizes macro-voids and lowers field $k$. | **`[R7]`** Ch. 6 (wet vs. dry of optimum structure & Sec. 6.7 sheepsfoot rollers)<br>**`[SUPP]`** USBR Earth Manual; Benson / Daniel |

---

## 4. Cross-Cutting Engineering Index Rules (`+core/evaluateSuitability.m`)

| Parameter | Rule in Code | Exact Citation |
|---|---|---|
| **Hazen Permeability ($k$)** | $k = 1.0 \cdot D_{10}^2$ (`cm/s`, $D_{10}$ in `mm`) applied **only** when `fines < 5%`, `Cu ≤ 5`, and `0.05 ≤ D10 ≤ 3.0 mm` *(classical lower bound `0.1 mm`, widened to `0.05 mm` for screening)*. Otherwise falls back to USCS order-of-magnitude $k$ bands (`10⁻¹–10⁻²`, `10⁻³–10⁻⁵`, `10⁻⁵–10⁻⁷`, `10⁻⁷–10⁻⁹ cm/s`). | **`[R7]`** Ch. 7 (Table 7.1 & Empirical $k$ / Hazen's formula)<br>**`[SUPP]`** Hazen (1892/1911); Holtz & Kovacs; NAVFAC DM 7.1 |
| **Shrink-Swell Tiers** | `PI < 15` = Low; `15 ≤ PI ≤ 25` = Moderate; `PI > 25` = High Expansive Risk. If `PI ≥ 15` and `fines > 10%`, appends NSCP 303.5 confirmation notice (`< 5 μm` hydrometer or ASTM D4829 `EI > 20`). | **`[R2]`** Ch. 3, Sec. 303.5 (p. 3-9)<br>**`[R7]`** Ch. 4<br>**`[SUPP]`** Holtz & Gibbs (1956); Chen (1988) |
| **Compaction Roller** | Coarse-grained (`< 50%` fines) AND `PI ≤ 15` → **Vibratory Smooth-Drum Roller**; else → **Sheepsfoot / Padfoot Roller**. | **`[R7]`** Ch. 6, Sec. 6.7 (Field Compaction)<br>**`[SUPP]`** USBR Earth Manual; NAVFAC DM 7.2 |
| **Index $\phi'$ Screening Range** | Coarse (`PI ≤ 15`): $\phi' \approx 32^\circ\text{–}38^\circ$; Fine/cohesive: $\phi' \approx 20^\circ\text{–}28^\circ$ — explicitly labeled non-design; verify via SPT/triaxial. | **`[R7]`** Ch. 12 (Shear Strength of Soil)<br>**`[SUPP]`** NAVFAC DM 7.1; USBR Earth Manual |
| **Stabilization Trigger** | `PI > 20` or `LL > 45` → **Lime or Cement stabilization** *(lime preferred over straight cement when `PI > 20` to flocculate clay)*; `fines > 35%` → strict moisture control near OMC; else mechanical compaction near OMC. | **`[R8]`** Part D, Item 203 (p. 30, Lime Stabilized Base)<br>**`[R1]`** `> 35%` silt-clay threshold (p. M 145-2)<br>**`[SUPP]`** USACE TM 5-822-14 (UFC 3-250-11); FHWA-NHI-05-037 |

---

## 5. Soil-by-Soil Constraints Matrix (All 12 Built-In Soils + Organic Exclusion)

| USCS (`[R3]`) | Typical AASHTO (`[R1]`) | Drainage / $k$ (`[R7]` Ch. 7) | Primary Hazards & Roller (`[R2]`, `[R7]` Ch. 6) | Highway Subgrade (`[R1]`, `[R8]`) | Shallow Foundation (`[R2]`, `[R7]`) | Retaining Wall Backfill (`[R8]`, `[SUPP]`) | Earth Dam / Pond Liner (`[R7]`, `[SUPP]`) |
|---|---|---|---|---|---|---|---|
| **`GW`** *(Well-Graded Gravel)* | `A-1-a (0)` | Free-draining (`10⁻¹–10⁻² cm/s`) | Low swell; **Vibratory** roller; `≤ 200 mm` lifts | **GOOD** *(Meets DPWH 104.2 Selected Borrow)* | **GOOD** *(NSCP Table 304-1: `100 kPa` class; verify SPT)* | **GOOD** *(Free-draining; DPWH 104.2)* | **POOR** *(Too porous; excessive seepage)* |
| **`SW`** *(Well-Graded Sand)* | `A-1-b (0)` | Free-draining (`10⁻¹–10⁻² cm/s`; Hazen skipped if `Cu > 5`) | Low swell; **NSCP 303.4 liquefaction check**; **Vibratory** | **GOOD** *(DPWH 104.2 if `LL≤30, PI≤6`)* | **GOOD** *(Table 304-1: `75 kPa` class + **NSCP 303.4** check)* | **GOOD** *(Free-draining granular)* | **POOR** *(Too porous)* |
| **`SP`** *(Poorly-Graded Sand)* | `A-3 (0)` | Free-draining (**Hazen $k$** if `Cu ≤ 5, fines < 5%`) | Uniform sand — **high NSCP 303.4 liquefaction caution**; **Vibratory** | **GOOD** *(Needs confinement/compaction; AASHTO Sec. 7.1.1)* | **GOOD** *(Table 304-1: `75 kPa` class + **NSCP 303.4** check)* | **GOOD** *(Free-draining)* | **POOR** *(Too porous)* |
| **`SP-SM`** *(Poorly-Graded Sand w/ Silt)* | `A-2-4 (0)` | Moderate (`10⁻³–10⁻⁵ cm/s`, `5–12%` fines) | Low swell; **NSCP 303.4 liquefaction check**; **Vibratory** | **GOOD** *(AASHTO Sec. 7.1.1; DPWH 104.2 if `PI≤6`)* | **GOOD** *(Starts with `SP` + **NSCP 303.4** check)* | **GOOD** if `PI≤6`, else **FAIR** *(Install weep/filter)* | **POOR** *(`< 15%` fines; too porous)* |
| **`SM`** *(Silty Sand)* | `A-2-4` / `A-4` | Moderate–Poor (`10⁻³–10⁻⁷ cm/s`) | Erosion/piping; **NSCP 303.4 liquefaction check**; **Vibratory** (`PI≤15`) | **GOOD** (`A-2-4`) or **FAIR** (`A-4`) | **FAIR** *(Table 304-1: `75 kPa` class + **NSCP 303.4** check)* | **FAIR** (`fines≤25, PI≤15`) or **POOR** | **FAIR** (`fines≥15%`; needs blending/compaction) |
| **`GC`** *(Clayey Gravel)* | `A-2-6` / `A-2-7` | Poor (`10⁻⁵–10⁻⁷ cm/s`) | Plastic fines (`PI > 7`); **Vibratory** (`PI≤15`) or **Sheepsfoot** (`PI>15`) | **FAIR** *(AASHTO Sec. 7.1.2; drainage & moisture control)* | **FAIR** (`PI≤20`) or **POOR** (`PI>20`) *(Table 304-1: `75 kPa` class)* | **FAIR** (`fines≤25, PI≤15`) or **POOR** | **GOOD** (`fines≥25%`; confirm lab `k ≤ 10⁻⁷ cm/s`) |
| **`SC`** *(Clayey Sand)* | `A-2-6` / `A-2-7` | Poor (`10⁻⁵–10⁻⁷ cm/s`) | Plastic clay binder; **Vibratory** (`PI≤15`) or **Sheepsfoot** (`PI>15`) | **FAIR** *(AASHTO Sec. 7.1.2; drainage required)* | **FAIR** (`PI≤20`) or **POOR** (`PI>20`) *(Table 304-1: `75 kPa` class)* | **FAIR** (`fines≤25, PI≤15`) or **POOR** | **GOOD** (`fines≥25%`; confirm lab `k ≤ 10⁻⁷ cm/s`) |
| **`ML`** *(Low-Plasticity Silt)* | `A-4` | Poor (`10⁻⁷–10⁻⁹ cm/s` at `≥50%` fines) | Moisture-sensitive, frost/erosion prone; **Sheepsfoot**; strict OMC | **FAIR** *(AASHTO Sec. 7.1.2; moisture control)* | **POOR** *(Compressible / loose silt; Table 304-1: `50 kPa` class)* | **POOR** *(`fines > 25%`; poor drainage)* | **FAIR** *(Seepage/piping risk; blend w/ clay)* |
| **`CL-ML`** *(Silty Clay)* | `A-4` | Poor (`10⁻⁷–10⁻⁹ cm/s`) | Hatched Casagrande zone (`4≤PI≤7`); **Sheepsfoot**; strict OMC | **FAIR** *(AASHTO Sec. 7.1.2)* | **FAIR** *(`PI ≤ 20`; verify SPT & settlement)* | **POOR** *(`fines > 25%`)* | **FAIR** *(Moderate seepage; heavy kneading)* |
| **`CL`** *(Lean Clay)* | `A-6` / `A-7-6` | Impervious (`10⁻⁷–10⁻⁹ cm/s`) | Moderate–High swell (`PI≥15`: **NSCP 303.5**); **Sheepsfoot**; lime if `PI>20` | **POOR** *(AASHTO Sec. 7.1.2; pumping/swell)* | **FAIR** (`PI≤20`) or **POOR** (`PI>20`) *(Table 304-1: `50 kPa` class)* | **POOR** *(Hydrostatic + lateral swell risk)* | **GOOD** *(Excellent liner/core; knead wet of OMC)* |
| **`MH`** *(Elastic Silt)* | `A-7-5` / `A-5` | Impervious (`10⁻⁷–10⁻⁹ cm/s`) | High `LL ≥ 50`, elastic rebound, high compressibility; **Sheepsfoot**; lime/cement | **POOR** *(DPWH 104.2 if `LL>80` or `PI>55`)* | **POOR** *(High consolidation settlement; Table 304-1: `50 kPa` class)* | **POOR** *(High lateral pressure & poor drainage)* | **POOR** *(Elastic/hard to compact uniformly)* |
| **`CH`** *(Fat Clay)* | `A-7-6` | Very Impervious (`10⁻⁷–10⁻⁹ cm/s`) | **High Expansive (`PI>25`, NSCP 303.5)**; **Sheepsfoot**; lime stabilization | **POOR** *(DPWH 104.2 if `LL>80` or `PI>55`; undercut per Item 102)* | **POOR** *(High swell & consolidation; deep foundation/replacement)* | **POOR** *(Severe lateral swell pressure)* | **GOOD** *(Pond liner `k ≤ 10⁻⁷`; dam core needs crack/shear check)* |
| **`OL`, `OH`, `Pt`** *(Organic / Peat)* | Organic *(AASHTO Sec. 5.3)* | Variable / spongy | Extreme compressibility & decay; requires oven-dry LL ratio `< 0.75` (`[R3]` Sec. 11.3) | **PROHIBITED** (`[R8]` Item 104.2(2)(b), p. 18; `[R1]` p. M 145-4) | **EXCLUDED** (`[R2]` Table 304-1 footnote, p. 3-13) | **PROHIBITED** | **UNSUITABLE** *(App scope excludes organic soils)* |

---

## 6. Rapid-Fire Q&A Defense Prompts (10 Most Likely Panel Questions)

1. **"Where did you get the `LL > 80` and `PI > 55` Unsuitable Material cutoff?"**  
   → **DPWH Blue Book Vol. II (`[R8]`), Part C, Item 104.2(2)(c), p. 18.** Any soil exceeding `LL > 80` or `PI > 55` is prohibited in embankments and must be undercut/replaced under **Item 102.2.9 (p. 13)**.
2. **"Where did `100% passing 75 mm`, `≤ 15% fines`, `LL ≤ 30`, `PI ≤ 6` come from?"**  
   → **DPWH Blue Book Vol. II (`[R8]`), Part C, Item 104.2(1) *Selected Borrow for Topping*, p. 18** (also mandated for the top `150 mm` of subgrade under **Item 105.2, p. 22**).
3. **"Why is `A-2-4` rated GOOD for highways while `A-2-6` is FAIR?"**  
   → **AASHTO M 145 (`[R1]`), Sec. 7.1.1 & 7.1.2 (p. M 145-7)** explicitly groups `A-1-a, A-1-b, A-3, A-2-4, A-2-5` as *"satisfactory"* subgrades, whereas clayey granular `A-2-6` and `A-2-7` (`PI ≥ 11`) are grouped with silt-clay soils as *"fair to poor"* requiring drainage or thicker subbase.
4. **"Why don't you calculate allowable bearing capacity $q_{\text{all}}$ from NSCP Table 304-1?"**  
   → **NSCP 2015 (`[R2]`), Ch. 3, Sec. 303.1 (p. 3-8) & Sec. 304.1–304.2 (pp. 3-12–3-14):** Table 304-1 presumptive values (`100 / 75 / 50 kPa`) exclude mud, organics, and unprepared fill and assume site verification; index tests alone cannot measure in-situ density (`SPT N`) or groundwater, so final $q_{\text{all}}$ requires a full geotechnical investigation.
5. **"Why does the app flag liquefaction on clean sand (`SP`, `SW`, `SM`)?"**  
   → **NSCP 2015 (`[R2]`), Ch. 3, Sec. 303.4 (p. 3-9):** A liquefaction study is triggered when **shallow groundwater (`≤ 2 m`)** coincides with **unconsolidated saturated sandy alluvium (`SPT N < 15`)**. Since sieve analysis does not measure GWT or SPT $N$, our app raises a mandatory field-verification caution.
6. **"You flag `PI ≥ 15` as expansive—is `PI ≥ 15` alone enough under NSCP?"**  
   → **No**—and our advisory explicitly says so. **NSCP 2015 (`[R2]`), Ch. 3, Sec. 303.5 (p. 3-9)** requires `PI ≥ 15`, `> 10%` passing No. 200, **`> 10%` smaller than `5 μm` (hydrometer)**, and **`Expansion Index > 20` (ASTM D4829)**. Because our app has no hydrometer/EI module, it flags the index trigger and directs the engineer to confirm via `< 5 μm` hydrometer or ASTM D4829.
7. **"Why didn't you include hydrometer testing for USCS classification?"**  
   → **ASTM D2487-06 (`[R3]`), Sec. 9.4 (p. 7)** explicitly states that **hydrometer analysis is NOT necessary for USCS soil classification** (only No. 200 sieve + Atterberg limits are needed). Hydrometer is only needed upstream/downstream for `< 5 μm` expansive verification (`[R2]` Sec. 303.5) or full PSD (`[R9]` Sec. 4.2.2, p. 4-5).
8. **"Why did you restrict Hazen's permeability formula to `fines < 5%` and `Cu ≤ 5`?"**  
   → **Das & Sobhan (`[R7]`), Ch. 7 (Permeability):** Hazen's empirical formula ($k = c D_{10}^2$) applies only to **clean, uniform sands** (`fines < 5%`, `Cu ≤ 5`). Applying it to well-graded sands (`Cu > 5`) or silty/clayey soils grossly overestimates $k$ because fine particles clog pores; when invalid, our app falls back to **Table 7.1** USCS $k$ ranges.
9. **"Why is `CH` rated SUITABLE for Earth Dam / Pond Liner when `CH` is expansive?"**  
   → For a **pond liner**, `CH` achieves very low permeability ($k \le 10^{-7}\text{ cm/s}$, **`[R7]` Ch. 7 Table 7.1** & **`[SUPP]` US EPA / USBR**) when knead-compacted wet of OMC (**`[R7]` Ch. 6**). For a **zoned earth dam core**, `CL`/`SC`/`GC` are often preferred over `CH` due to desiccation cracking and lower shear strength—which is why our output still warns `High Expansive Risk (PI > 25)` and mandates lab hydraulic conductivity and shear testing.
10. **"What makes your classification math verifiably accurate?"**  
    → Clause-by-clause audit in [STANDARDS_TRACEABILITY.md](STANDARDS_TRACEABILITY.md) against local copies of **`[R1]`–`[R5]`**, **`[R8]`**, **`[R9]`**, plus **10 automated verification suites** in `tests/testVerification.m`—including ASTM D2487 Sec. 12.5 Note 10 (`CL-ML` dual symbols → `SP-SC`), exact A-Line precision, AASHTO Sec. 7.1.6 NP `GI = 0`, and 8 solved BSCE problems from **`[R6]` Besavilla** and `SC-Numericals`.
