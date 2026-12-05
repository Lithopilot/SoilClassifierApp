# SoilClassifierApp (MATLAB Geotechnical Soil Classifier & Decision Support)

**Group 2 — MATLAB Programming Project**  
* **Team Lead (Algorithm & Logic):** Earlsteen Noel (`+core/`)
* **Frontend Lead (UI/UX & Charts):** Paul Lanuza (`SoilClassifierApp.m`, `+ui/`)
* **Backend Lead (File I/O & QA):** Kael Chiong (`+io/`, `tests/`, `data/`)

---

> ### READ THIS FIRST — Why There Is No `.mlapp` File
>
> **Do NOT look for a `.mlapp` file, and do NOT rename `SoilClassifierApp.m` to `.mlapp`!**
>
> 1. **The app is ALREADY 100% built and runnable in [`SoilClassifierApp.m`](SoilClassifierApp.m).** Typing `app = SoilClassifierApp` in MATLAB opens the exact same interactive window, tabs, charts, sliders, buttons, and PDF exports as an App Designer `.mlapp` app.
> 2. **Why `.m` instead of `.mlapp`?** MATLAB `.mlapp` files are locked binary ZIP archives that only the App Designer drag-and-drop canvas can save. If you rename `SoilClassifierApp.m` to `SoilClassifierApp.mlapp` or paste text into a `.mlapp` file, **MATLAB will crash or say the file is corrupted**.
> 3. **Keep `SoilClassifierApp.m` as a `.m` file** to run, demo, and test the app. *(Only open [`docs/APP_DESIGNER_WIRING.md`](docs/APP_DESIGNER_WIRING.md) if our professor specifically requires an extra `.mlapp` file rebuilt inside `appdesigner`.)*

---

## How to Download & Run the App (For Both Paul & Kael)

### Option A — Download ZIP from GitHub (No Git Commands Needed)
1. Open the GitHub repository page and click the **Branch dropdown** (top-left, usually says `main`) -> select **`build-12-06-3tier-ui`**.
2. Click the green **`<> Code`** button -> click **`Download ZIP`**.
3. Right-click the downloaded ZIP file on your computer -> click **`Extract All...`** (extract it somewhere easy like Desktop or Documents; **never run directly inside the ZIP**).
4. Open **MATLAB**, and in the top **Current Folder** path bar, open the extracted `SoilClassifierApp` folder (make sure you see `SoilClassifierApp.m` inside MATLAB's **Current Folder** panel on the left).
5. Click inside the MATLAB **Command Window** and type:
   ```matlab
   app = SoilClassifierApp
   ```
   Press **Enter**. The GUI window will launch in **2. Lab Classifier** mode.

### Option B — Using Git
```powershell
git fetch origin
git checkout build-12-06-3tier-ui
```
Then open that folder in MATLAB and run `app = SoilClassifierApp`.

---

## Step-by-Step Guide for Each Member

### For Paul (Frontend Lead — UI/UX & Charts)
Everything in the 3-tier UI is already wired and working in [`SoilClassifierApp.m`](SoilClassifierApp.m) and [`+ui/`](+ui/):
1. **Launch the app** (`app = SoilClassifierApp`). It starts in **2. Lab Classifier** with `'Sand with Silt (SP-SM)'` already plotted.
2. **Test the 3 top mode buttons:**
   * Click **`1. Soil Explorer`**: try the 7 soil presets, watch the grain-size bar (`% Gravel / Sand / Fines`), and drag the **`LL`** and **`PL`** sliders to watch the red star move live across the Casagrande Plasticity Chart (the bottom status bar and top status lamp will turn amber `'Warning'` to show slider override mode is active).
   * Click **`2. Lab Classifier`**: click **`Use Blow-Count Trials`** to go back to lab calculations (green `'Valid'`), toggle **`Hide/Show Decision Trace`**, and click **`Export Lab Sheet (PDF/PNG)`** to check the clean white printable lab sheet.
   * Click **`3. Site Pro`**: pick a **`Target Construction Project`** (`Highway Subgrade`, `Shallow Building Foundation`, etc.), type a **`Sample Depth (m)`** like `3.0` or `10.0`, and check all 3 tabs (**`1. Single-Sample Site Analyzer`**, **`2. Batch Borehole Profiler`**, and **`3. Construction Advisory & Report Export`**).
3. **Only if our instructor explicitly demands a `.mlapp` file:** Open MATLAB `appdesigner`, drag components with the exact names listed in [`docs/APP_DESIGNER_WIRING.md`](docs/APP_DESIGNER_WIRING.md), and copy the thin callback snippets from there. Otherwise, leave `SoilClassifierApp.m` untouched!

### For Kael (Backend Lead — File I/O, Batch CSV & QA)
1. **Run the automated verification suite first:** In MATLAB's Command Window (inside `SoilClassifierApp`), run:
   ```matlab
   run('tests/testVerification.m')
   ```
   Wait until you see **`=== ALL VERIFICATION TESTS PASSED! ===`** (`Test 1` through `Test 9` all `[PASS]`).
2. **Test Batch CSV & Stratigraphic Profile inside the GUI:**
   * Launch `app = SoilClassifierApp` and click **`3. Site Pro`** -> tab **`2. Batch Borehole Profiler`**.
   * Click **`Import Borehole CSV...`** and pick [`data/sample_borehole_batch.csv`](data/sample_borehole_batch.csv) (try [`data/complex_borehole_batch.csv`](data/complex_borehole_batch.csv) too).
   * Check the **`Overall Borehole Profile Verdict`** box and switch **`Target Construction Project`** between `Shallow Building Foundation` and `Earth Dam / Pond Liner` to watch the rating update.
   * Click row `BH-01_3.0m` (`CH`) in the table -> click **`Load Selected Row into Analyzer`** -> verify it syncs into Tab 1 (`Depth = 3.0 m`).
3. **Test Input Error & Report Exports:**
   * Try **`Download CSV Template`** on Tab 2 and **`Export Batch Results (.csv)`**.
   * Switch to **`3. Construction Advisory & Report Export`**, add notes, and click **`Export Report (PDF/PNG)`** to verify the clean light-mode site report (`'NP'` for gravels, full rationale & AASHTO GI trace without cutoffs).
   * In Tab 1, type `-5` into **`Pan (g)`** and click **`Run Classification & Advice`** — confirm the pop-up validation error, red **`Input Error`** status lamp, and red bottom status bar appear cleanly.

---

## Folder Structure

```text
SoilClassifierApp/
├── SoilClassifierApp.m             # Complete runnable 3-Tier GUI (launch via: app = SoilClassifierApp)
├── +core/                          # Math, classification & engineering decision engine (Earlsteen)
│   ├── buildDirectAtterberg.m      # Direct LL/PL/NP struct builder for Tier 1 Explorer sliders
│   ├── classifyAASHTO.m            # AASHTO M 145 classification + Group Index + decisionTrace
│   ├── classifyUSCS.m              # ASTM D2487 soil classification + decisionTrace
│   ├── computeAtterberg.m          # Semi-log LL fit (N=25), PL, PI, R^2 flow-curve quality
│   ├── computeGradation.m          # Sieve % passing, D10/D30/D60, Cu, Cc
│   ├── evaluateBoreholeProfile.m   # Multi-depth borehole stratigraphic verdict
│   └── evaluateSuitability.m       # Project + depth-aware suitability, compaction & improvement advice
├── +io/                            # Presets, batch CSV & PDF/PNG report export (Kael)
│   ├── exportLabReport.m           # Single-page light-mode 'lab' & 'site' PDF/PNG exporter
│   ├── getPresetCatalog.m          # Ordered 7-preset catalog & field-guide metadata
│   ├── importBatchCSV.m            # Multi-row CSV processor + rawSamples borehole structs
│   └── loadPreset.m                # 7 verified soil presets covering USCS & Casagrande zones
├── +ui/                            # Modular UI & chart helpers (Paul)
│   ├── buildExplorerPanel.m        # Tier 1 Soil Explorer layout & slider controls
│   ├── updateCompositionBar.m      # Stacked % Gravel / % Sand / % Fines composition bar
│   └── updatePlots.m               # Theme-adaptive Gradation Curve & Casagrande Plasticity Chart
├── data/
│   ├── complex_borehole_batch.csv  # Extended multi-layer borehole CSV dataset
│   └── sample_borehole_batch.csv   # Sample 3-depth borehole CSV for Tab 2 testing
├── docs/
│   └── APP_DESIGNER_WIRING.md      # Technical component map & smoke-test checklist
└── tests/
    └── testVerification.m          # Automated 9-test backend & QA verification suite
```
