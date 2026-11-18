# SoilClassifierApp (MATLAB App Designer)

**Group 2 — MATLAB Programming Project**  
* **Team Lead (Algorithm & Logic):** Earlsteen Noel (`+core/`)
* **Frontend Lead (UI/UX & Charts):** Paul Lanuza (`SoilClassifierApp.mlapp`, `+ui/`)
* **Backend Lead (File I/O & QA):** Kael Chiong (`+io/`, `tests/`, `data/`)

---

## Folder Structure & File Ownership

```text
SoilClassifierApp/
├── SoilClassifierApp.mlapp       # Visual GUI & thin callbacks (Paul ONLY)
├── +core/                        # Math, classification & decision engine (Earlsteen)
│   ├── computeGradation.m        # Sieve analysis % passing, D10/D30/D60, Cu, Cc
│   ├── computeAtterberg.m        # Semi-log LL fit (N=25), PL, PI
│   ├── classifyUSCS.m            # ASTM D2487 soil classification
│   ├── classifyAASHTO.m          # AASHTO M 145 classification + Group Index
│   └── evaluateSuitability.m     # Construction suitability, roller & drainage advice
├── +io/                          # Presets, batch CSV & report export (Kael)
│   ├── loadPreset.m              # Built-in Sand, Clay & Gravel demo presets
│   ├── importBatchCSV.m          # Multi-sample CSV/Excel batch processor
│   └── exportLabReport.m         # 1-click PDF/PNG report exporter
├── +ui/                          # Plotting helpers for UIAxes (Paul)
│   └── updatePlots.m             # Renders Gradation Curve & Casagrande Chart
├── data/
│   └── sample_borehole_batch.csv # Sample multi-row CSV for Tab 2 testing
└── tests/
    └── testVerification.m        # Automated verification & error-trapping tests
```

---

## How to Wire `SoilClassifierApp.mlapp` (For Paul)

Inside your **Run Classification & Advice** button callback in App Designer, paste:

```matlab
try
    % 1. Read inputs from GUI components
    sieveTbl = app.SieveTable.Data;
    llTbl    = app.LLTable.Data;
    plTbl    = app.PLTable.Data;
    project  = app.TargetProjectDropDown.Value;

    % 2. Run +core backend calculations
    grad = core.computeGradation(sieveTbl.Opening_mm, sieveTbl.Retained_g, app.PanEditField.Value);
    att  = core.computeAtterberg(llTbl.Blows, llTbl.WaterContent, plTbl.WaterContent);
    uscs = core.classifyUSCS(grad, att);
    aash = core.classifyAASHTO(grad, att);
    adv  = core.evaluateSuitability(uscs, aash, grad, att, project);

    % 3. Update GUI labels, badges & UIAxes charts
    app.USCSSymbolLabel.Text   = uscs.symbol;
    app.USCSNameLabel.Text     = uscs.name;
    app.AASHTOLabel.Text       = aash.fullCode;
    app.SuitabilityLabel.Text  = adv.rating;
    app.SuitabilityPanel.BackgroundColor = adv.badgeColor;
    app.AdvisoryTextArea.Value = adv.summaryLines;

    ui.updatePlots(app.GradationAxes, app.CasagrandeAxes, grad, att, uscs);
    app.StatusLamp.Color = [0.09, 0.64, 0.29]; % Green
catch ME
    uialert(app.UIFigure, ME.message, 'Input Validation Error');
    app.StatusLamp.Color = [0.86, 0.15, 0.15]; % Red
end
```

---

## How to Run Automated Tests (For Kael & Earlsteen)

In MATLAB, navigate to the `SoilClassifierApp` folder and run:
```matlab
run('tests/testVerification.m')
```
