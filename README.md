# SoilClassifierApp — Geotechnical Soil Classification & Decision Support System

**BSCE Computer Programming Final Project — Group 2**

| Role | Member | Module Ownership |
|---|---|---|
| **Algorithm & Classification Logic** | Earlsteen Noel | `+core/` (Gradation, Atterberg, USCS, AASHTO, Suitability) |
| **UI/UX & Data Visualization** | Paul Lanuza | `SoilClassifierApp.m`, `+ui/` (Interactive GUI, Charts, Composition Bar) |
| **File I/O, Batch Processing & QA** | Kael Chiong | `+io/`, `tests/`, `data/` (Presets, Batch CSV, PDF/PNG Reports, Verification) |

---

## Overview

`SoilClassifierApp` is a modular MATLAB desktop application for **preliminary laboratory index soil classification and construction suitability screening** of inorganic mineral soils. It automates mechanical sieve analysis and Atterberg limit calculations, performs deterministic dual classification under **USCS (ASTM D2487)** and **AASHTO (M 145)** (with Group Index), and translates classification results into project-specific construction advisories aligned with **NSCP 2015** and **DPWH Blue Book Vol. II** index criteria.

### Key Capabilities

1. **Mode 1 — Soil Explorer (Interactive Learning & Visual Playground)**
   - **12 Verified Soil Presets** spanning gravels, sands, dual-symbol coarse soils, and all 5 Casagrande fine-grained regions (`CL`, `CL-ML`, `ML`, `CH`, `MH`), complete with field-feel notes, typical Philippine/engineering sources, and common construction roles.
   - **Live Grain-Size Composition Bar** (`% Gravel`, `% Sand`, `% Fines`) and real-time **Gradation Curve** & **Casagrande Plasticity Chart** plotting.
   - **Interactive Plasticity Sliders (`LL`, `PL`, `NP`)** that move the sample point across the Casagrande chart live while updating step-by-step USCS and AASHTO classification decision traces.

2. **Mode 2 — Lab & Site Workbench (3-Tab Engineering Workflow)**
   - **Tab 1 — Single-Sample Analyzer:** Enter sieve weights (`75 mm` down to `No. 200` plus bottom pan) and Casagrande blow-count/rolled-thread Atterberg trials. Computes `% Gravel / Sand / Fines`, $D_{10}$, $D_{30}$, $D_{60}$, $C_u$, $C_c$, semi-log Liquid Limit ($N = 25$) regression with $R^2$ flow-curve quality checks, non-plastic (`NP`) handling, input error trapping, and toggleable USCS/AASHTO decision traces.
   - **Tab 2 — Batch CSV Processor:** Import multi-sample CSV datasets (template provided in [`soil_batch_template.csv`](soil_batch_template.csv) and sample dataset in [`data/sample_soil_batch.csv`](data/sample_soil_batch.csv)), classify all rows simultaneously, dynamically switch target construction projects to re-evaluate suitability counts, preview any row, export classified results to CSV, or load any sample directly into the Single-Sample Analyzer.
   - **Tab 3 — Construction Advisory & Report Export:** Generates project-specific screening verdicts (`SUITABLE`, `CAUTION`, `UNSUITABLE`) for **Highway Subgrade**, **Shallow Building Foundation**, **Retaining Wall Backfill**, and **Earth Dam / Pond Liner** — including drainage/permeability estimates (Hazen validity-guarded), shrink-swell hazard screening, compaction equipment & stabilization recommendations, and clean single-page light-mode **PDF / PNG** exports (`Lab Sheet` and `Site Report`).

---

## Quick Start

### Requirements
- **MATLAB R2020b or later** (developed and verified on **MATLAB R2026b**).
- Uses only built-in MATLAB functions and `matlab.apps.AppBase` UI components — **no additional toolboxes required**.

### Launch Instructions
1. **Download or clone this repository** (`main` branch):
   ```powershell
   git clone https://github.com/Lithopilot/SoilClassifierApp.git
   ```
   *(Or click **`<> Code` -> `Download ZIP`** on GitHub and extract the archive before opening in MATLAB.)*
2. Open **MATLAB** and set the **Current Folder** to the extracted `SoilClassifierApp` directory (where `SoilClassifierApp.m` is located).
3. In the MATLAB **Command Window**, run:
   ```matlab
   app = SoilClassifierApp
   ```
   The interactive desktop application will launch directly into **Mode 2: Lab & Site Workbench** preloaded with a benchmark sample (`Sand with Silt (SP-SM)`), with one-click switching to **Mode 1: Soil Explorer**.

> **Architecture Note (`AppBase` `.m` Source):** `SoilClassifierApp.m` is implemented as a standalone programmatic `matlab.apps.AppBase` class — the exact underlying class architecture used by MATLAB App Designer — paired with modular packages (`+core/`, `+io/`, `+ui/`). Authoring the interface as plain-text `.m` source ensures clean Git version control, static code analysis (`checkcode`), and zero binary `.mlapp` corruption while delivering the full interactive GUI directly via `app = SoilClassifierApp`.

---

## Automated Verification & Quality Assurance

To verify all engineering calculations, standard compliance rules, preset flow curves, and batch CSV routines, run the automated test suite from the MATLAB Command Window:

```matlab
run('tests/testVerification.m')
```

The test suite executes **10 automated verification tests** (`Test 1` through `Test 10`), covering:
- **Benchmark Soils (`Tests 1–3`):** Verified `SP-SM / A-2-4 (0)`, `CH / A-7-6 (16)`, and `GW / A-1-a (0)` classifications and suitability ratings.
- **Defensive Error Trapping (`Tests 4 & 7`):** Negative sieve weights, invalid `PL > LL`, and non-plastic (`NP`) boundary handling.
- **Batch CSV Processing (`Test 5`):** Multi-row import and live project switching on [`data/sample_soil_batch.csv`](data/sample_soil_batch.csv).
- **12-Preset Catalog & Flow Curves (`Test 6`):** Verifies all 12 soil presets, semi-log flow-curve goodness of fit ($R^2 \ge 0.95$), Hazen/NSCP triggers, field-guide metadata, and USCS/AASHTO decision traces.
- **Suitability Engine & Philippine Standards (`Tests 8–9`):** Evaluates all 4 construction project types, ASTM D2487 Sec. 12.5 Note 10 (`CL-ML` dual-symbol fines -> `SP-SC`), A-line boundary precision, AASHTO M 145 Sec. 7.1.6 NP Group Index guard, DPWH Blue Book Vol. II Item 104.2 *Selected Borrow* and *Unsuitable Material* (`LL > 80` or `PI > 55`), NSCP 2015 Sec. 303.4 liquefaction caution for sandy foundations, and Hazen permeability validity guards ($C_u \le 5$, fines $< 5\%$).
- **BSCE Textbook & Problem-Set Cross-Checks (`Test 10`):** Validates `+core/` outputs against published soil classification problems (exact traceability documented in [`docs/STANDARDS_TRACEABILITY.md`](docs/STANDARDS_TRACEABILITY.md)).

---

## Engineering Standards & Documentation

Detailed technical references included in [`docs/`](docs/):

- [**Philippine Geotechnical Scope & Standards Reference**](docs/PH_ENGINEERING_SCOPE_AND_STANDARDS.md) — Maps where `SoilClassifierApp` fits within Philippine geotechnical workflows (NSCP 2015 Chapter 3 & DPWH Blue Book Vol. II) and provides a transparent capability vs. limitation matrix.
- [**Standards Traceability Matrix**](docs/STANDARDS_TRACEABILITY.md) — Clause-by-clause mapping to ASTM D2487, AASHTO M 145, ASTM D4318, ASTM D6913, NSCP 2015, DPWH DGCS Vol. 2C, and DPWH Blue Book Vol. II, plus problem-set verification results.
- [**Interactive Decision Tree Explorer**](docs/decision_tree_explorer.html) — Open in any web browser to explore the complete 4-tree, 71-leaf classification and suitability decision logic implemented in `+core/`.
- [**AppBase Architecture & Wiring Guide**](docs/APP_DESIGNER_WIRING.md) — Complete component reference, smoke-test checklist, and callback architecture.

---

## Project Structure

```text
SoilClassifierApp/
├── SoilClassifierApp.m                    # Complete runnable 2-mode AppBase GUI (app = SoilClassifierApp)
├── soil_batch_template.csv                # Ready-to-edit 28-column Batch CSV input template
├── +core/                                 # Deterministic math, classification & suitability engine
│   ├── buildDirectAtterberg.m             # Direct LL/PL/NP struct builder for Soil Explorer sliders
│   ├── classifyAASHTO.m                   # AASHTO M 145 classification, Group Index & decision trace
│   ├── classifyUSCS.m                     # ASTM D2487 USCS classification & decision trace
│   ├── computeAtterberg.m                 # Semi-log LL fit (N = 25), PL, PI & R^2 flow-curve QA
│   ├── computeGradation.m                 # Sieve % passing, D10/D30/D60, Cu & Cc
│   └── evaluateSuitability.m              # Project suitability, drainage, swell & compaction advisory
├── +io/                                   # Presets, batch CSV I/O & report generation
│   ├── exportLabReport.m                  # Single-page light-mode 'lab' & 'site' PDF/PNG exporter
│   ├── getPresetCatalog.m                 # Ordered 12-preset catalog & field-guide metadata
│   ├── importBatchCSV.m                   # Multi-row CSV processor & sample struct builder
│   └── loadPreset.m                       # 12 verified soil presets across USCS & Casagrande zones
├── +ui/                                   # Modular UI layout & visualization helpers
│   ├── buildExplorerPanel.m               # Mode 1 Soil Explorer layout & interactive slider controls
│   ├── updateCompositionBar.m             # Stacked % Gravel / % Sand / % Fines composition bar
│   └── updatePlots.m                      # Theme-adaptive Gradation Curve & Casagrande Chart
├── data/
│   └── sample_soil_batch.csv              # Sample 3-soil batch dataset (SP-SM, CH, GW)
├── docs/
│   ├── APP_DESIGNER_WIRING.md             # AppBase component reference & manual smoke-test checklist
│   ├── PH_ENGINEERING_SCOPE_AND_STANDARDS.md  # Philippine geotechnical scope & limitations matrix
│   ├── STANDARDS_TRACEABILITY.md          # Clause-by-clause standards & probset traceability
│   └── decision_tree_explorer.html        # Interactive browser-based 71-leaf decision tree viewer
└── tests/
    └── testVerification.m                 # Automated 10-test verification & regression suite
```

---

## Engineering Scope Disclaimer

`SoilClassifierApp` is developed for **academic coursework and preliminary laboratory index screening** of inorganic mineral soils (`ASTM D2487` / `AASHTO M 145`). It does **not** perform organic soil classification (`OL`, `OH`, `Pt`), hydrometer analysis (`< 5 μm`), Standard Penetration Test (`SPT`) / Cone Penetration Test (`CPT`) interpretation, groundwater/liquefaction factor-of-safety calculation, 1-D consolidation settlement, Proctor compaction (`OMC`/`MDD`), or `CBR` pavement design. Final foundation and earthwork designs, as well as OBO/DPWH permitting submissions, require a full geotechnical investigation signed and sealed by a licensed Civil/Geotechnical Engineer in accordance with **NSCP 2015** and applicable **DPWH** standards.
