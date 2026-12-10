# Philippine Geotechnical Procedures, Standards & Engineering Scope Reference

**Project:** `SoilClassifierApp` (BSCE Computer Programming — Group 2)  
**Target Engineering Scope:** **Preliminary Laboratory Index Classification & Construction Suitability Screening** (inorganic mineral soils per ASTM D2487 / AASHTO M 145, aligned with NSCP 2015 & DPWH Blue Book Vol. II index criteria).

---

## 1. Where `SoilClassifierApp` Sits in a Real Philippine Geotechnical Workflow

This section explains the field-to-office workflow practiced in the Philippines under **NSCP 2015 (7th Ed., Vol. 1, Chapter 3)** and **DPWH standards** — and highlights **exactly where `SoilClassifierApp` sits** in that pipeline.

```mermaid
flowchart TD
    A["1. Field Exploration & Sampling (Test Pits, Auger, or Boreholes + SPT)"] --> B["2. Field Measurements (SPT N-values, Groundwater Table, Visual Soil Log)"]
    A --> C["3. Disturbed Soil Samples Sent to Laboratory"]
    C --> D["4. Lab Index Tests: Sieve Analysis (ASTM D6913) & Atterberg Limits (ASTM D4318)"]
    D --> E["5. SoilClassifierApp Scope: USCS (ASTM D2487) + AASHTO (M 145) + Preliminary Construction Suitability"]
    B --> F["6. Strength, Density, Liquefaction, Settlement & Multi-Layer Design (Outside App Scope)"]
    E --> F
    F --> G["7. Signed & Sealed Geotechnical Report by Licensed CE/Geotech Engineer (for OBO / DPWH)"]
```

### Step-by-Step Scope Summary
1. **Laboratory Index Testing (Where This App Operates):**
   - **Mechanical Sieve Analysis** (`ASTM D6913` / `AASHTO T 11 & T 27`): Computes `% Gravel`, `% Sand`, `% Fines (< 0.075 mm)`, $D_{10}$, $D_{30}$, $D_{60}$, $C_u$, and $C_c$.
   - **Atterberg Limits** (`ASTM D4318` / `AASHTO T 89 & T 90`): Casagrande cup blow-count trials (`LL` interpolated at $N = 25$ blows on a semi-log flow curve) and rolled thread trials (`PL`), giving `PI = LL - PL`.
   - **Dual Soil Classification:** **USCS (`ASTM D2487`)** (mandated by **NSCP 2015 Sec. 303.2**) and **AASHTO (`M 145`)** (standard highway subgrade classification with Group Index).
   - **Preliminary Suitability Screening:** Evaluates each soil sample against 4 target construction uses (`Highway Subgrade`, `Shallow Building Foundation`, `Retaining Wall Backfill`, `Earth Dam / Pond Liner`), compaction equipment, drainage estimate, shrink-swell hazard, and stabilization strategy — for both single samples and multi-sample Batch CSVs.
2. **Specialized Field & Lab Tests Required for Final Design (Outside This App):**
   - **In-situ / Stratigraphic / Strength:** Multi-layer borehole profiling, SPT $N_{60}$, CPT, Groundwater Table (GWT), Undisturbed Shelby tube sampling (`ASTM D1587`), UCS, Triaxial / Direct Shear, 1-D Consolidation, Swell / Expansion Index (`ASTM D4829`).
   - **Roadway / Earthwork:** Laboratory Compaction (`AASHTO T 99 / T 180` for OMC & MDD), California Bearing Ratio (`CBR`, `AASHTO T 193`), Field Density Test (`FDT`).
   - **Seepage / Containment:** Falling-head or constant-head hydraulic conductivity (`ASTM D5084`), Terzaghi filter verification.

---

## 2. Philippine Reference Thresholds Applied in `SoilClassifierApp`

| Reference Standard | Rule / Threshold | How `SoilClassifierApp` Applies It |
|---|---|---|
| **NSCP 2015 Sec. 303.2** | Soil classification for Table 304-1 per **ASTM D2487 (USCS)** | Primary classification engine (`+core/classifyUSCS.m`). |
| **NSCP 2015 Sec. 303.4 & 303.9** | **Liquefaction Study** warranted when **both** (1) **shallow groundwater `≤ 2 m`** AND (2) **unconsolidated saturated sandy alluvium (`SPT N < 15`)** occur | Whenever sandy soils (`SW`, `SP`, `SM`, `SP-SM`, `SW-SM`, `SC-SM`) are evaluated under `Shallow Building Foundation`, the advisory appends an explicit NSCP 303.4 liquefaction verification caution (requires GWT & SPT $N$-value). |
| **NSCP 2015 Sec. 303.5** | **Expansive Soils:** `PI ≥ 15` (ASTM D4318), `> 10%` passing No. 200, `> 10%` finer than `5 μm` (hydrometer), and **Expansion Index `> 20`** (ASTM D4829) | Matches `PI ≥ 15` swell risk threshold; clarifies that formal NSCP 303.5 expansive confirmation requires hydrometer `< 5 μm` or ASTM D4829 Expansion Index. |
| **NSCP 2015 Table 304-1** | Presumptive $q_{\text{all}}$ (excluded for mud/organic/peat/unprepared fill): **`100 kPa`** (`GW`/`GP`), **`75 kPa`** (`SW`/`SP`/`SM`/`SC`/`GM`/`GC`), **`50 kPa`** (`CL`/`ML`/`MH`/`CH`) | Referenced for context only; app never outputs design $q_{\text{all}}$ without site inspection & SPT/signed geotechnical report. |
| **DPWH Blue Book Vol. II (Items 104, 200, 201)** | **Item 104.2 Selected Borrow for Topping:** 100% passing `75 mm`, `≤ 15%` passing No. 200, `LL ≤ 30`, `PI ≤ 6`. **Item 104.2 Unsuitable Material:** `LL > 80` and/or `PI > 55` (plus organic/peat, `w > 100%`, `ρ ≤ 800 kg/m³`). **Item 104.3:** `≤ 200 mm` loose lifts. | Evaluated explicitly in `Highway Subgrade` and `Retaining Wall Backfill` advisories (`+core/evaluateSuitability.m`). |
| **ASTM D2487-06 / AASHTO M 145** | Standard USCS symbols (incl. Sec. 12.5 Note 10 `CL-ML` dual symbols; Sec. 9.4 notes hydrometer is NOT needed for USCS classification), Casagrande A-Line, AASHTO groups & Group Index (GI) | Core deterministic classification + step-by-step `decisionTrace`. Full clause mapping in [STANDARDS_TRACEABILITY.md](STANDARDS_TRACEABILITY.md). |

---

## 3. Program Capabilities vs. Engineering Limitations Matrix

Being transparent about engineering boundaries is essential for both **academic defense** and **safe engineering practice**.

| Aspect | What `SoilClassifierApp` **CAN** Do | Engineering Limitation (What It **CANNOT** Do) |
|---|---|---|
| **Soil Classification** | Exact deterministic **USCS (ASTM D2487)** and **AASHTO M 145** (+ Group Index) for **inorganic mineral soils** from sieve & Atterberg lab data. | Cannot detect **organic soils (`OL`, `OH`, `Pt`)** (requires oven-dried vs. air-dried LL ratio `< 0.75` or visual/loss-on-ignition testing). Omits minor secondary USCS group-name modifiers (`with sand`, `sandy`, etc.). |
| **Particle Size (`< 0.075 mm`)** | Computes `% Gravel`, `% Sand`, `% Fines`, $D_{10}/D_{30}/D_{60}$, $C_u$, $C_c$ down to No. 200 sieve (`0.075 mm`). *(Per ASTM D2487 Sec. 9.4, hydrometer is not required for USCS classification.)* | **No Hydrometer Analysis (`ASTM D7928`/`D422`).** Cannot verify **NSCP 2015 Sec. 303.5 Item 3** (`> 10%` smaller than `5 μm`) or separate clay vs. silt by grain size. |
| **Shear Strength & Bearing** | Provides qualitative preliminary drained $\phi'$ ranges and bearing screening from USCS/AASHTO class. | **No SPT $N$-value, CPT, triaxial, or UCS input.** Cannot distinguish loose vs. dense sand or soft vs. stiff clay, and **cannot compute allowable bearing capacity $q_{\text{all}}$** or pile capacity. |
| **Permeability / Drainage** | Applies **Hazen approximation** ($k \approx 1.0 \cdot D_{10}^2\text{ cm/s}$) **strictly when valid** (`0.05 ≤ D10 ≤ 3.0 mm`, `fines < 5%`, `Cu ≤ 5`); otherwise shows textbook USCS order-of-magnitude $k$ ranges. | Does not account for void ratio, fabric, anisotropy, or compaction degree. Cannot replace lab falling-head/constant-head permeability (`k ≤ 1e-7 cm/s`) for pond liners. |
| **Seismic / Liquefaction** | Flags sandy soils under `Shallow Building Foundation` with an **NSCP 2015 Sec. 303.4 liquefaction verification caution**. | **Cannot compute Factor of Safety against liquefaction ($FS_L$)** — requires SPT $N$-value (`N < 15` check), groundwater depth (`≤ 2 m` check), and PGA per NSCP Sec. 208.6.2 / 303.9. |
| **Settlement & Swell** | Flags high-plasticity/expansive risk (`PI ≥ 15`, `PI > 25`, `CH`/`MH`/`A-7-6`). | **Cannot calculate consolidation settlement ($S_c$)** or swell pressure — requires 1-D oedometer ($C_c$, $C_r$, $e_0$, $\sigma'_p$), stress distribution, and groundwater depth. |
| **Earthworks & Roads** | Screens AASHTO subgrade groups, DPWH Blue Book Item 104 *Selected Borrow for Topping* & *Unsuitable Material* (`LL > 80` / `PI > 55`), and suggests preliminary compaction equipment. | **No CBR, Proctor OMC/MDD, or FDT data.** Cannot design pavement layer thicknesses or verify field compaction density. |
| **Multi-Sample Batch CSV** | Classifies arbitrary multi-row soil CSV datasets simultaneously and previews/loads any sample into the Single-Sample Analyzer. | **No multi-layer borehole stratigraphy or depth modeling** — each CSV row is evaluated independently as a discrete lab soil sample. |
| **Legal / Permitting Use** | Excellent for **preliminary laboratory screening, BSCE coursework, and early feasibility checks**. | **NOT a substitute for a signed and sealed Geotechnical Investigation Report** by a licensed Civil/Geotechnical Engineer as required by NSCP 2015 and Philippine OBO/DPWH regulations. |
