# App Designer Wiring & Testing Guide (For Paul)

## Why `SoilClassifierApp.m` Exists Instead of a Text-Edited `.mlapp`

MATLAB App Designer `.mlapp` files are **proprietary binary OPC/ZIP archives** (`matlab.apps.AppBase` XML + metadata + code packaged inside a ZIP container). Writing plain MATLAB code directly to a `.mlapp` filename produces a corrupted archive that App Designer refuses to open.

To give the team an immediately runnable GUI without corrupting `.mlapp`, [`SoilClassifierApp.m`](../SoilClassifierApp.m) implements the entire 3-tier interface as a standalone programmatic `matlab.apps.AppBase` class paired with modular UI helpers in [`+ui/`](../+ui/).

* You can **run, demo, and submit `SoilClassifierApp.m` directly** as-is (`app = SoilClassifierApp;`).
* If your grading rubric specifically requires a native `.mlapp` file created inside the MATLAB App Designer canvas, follow the component names and thin callbacks below inside App Designer (`appdesigner`).

---

## Quick-Start Testing Commands

Run from the `SoilClassifierApp` project root in MATLAB:

```matlab
% 1. Launch interactive 3-Tier GUI window (starts in Tier 2: Lab Classifier)
app = SoilClassifierApp;

% 2. Run headless backend + GUI instantiation verification
run('tests/testVerification.m'); app = SoilClassifierApp; drawnow; delete(app); disp('GUI OK');
```

From PowerShell / Windows Terminal:

```powershell
matlab -batch "run('tests/testVerification.m'); app = SoilClassifierApp; drawnow; delete(app); disp('GUI OK');"
```

### 7-Step Manual Smoke Test Checklist

1. **Header 3-Tier Mode Switcher & 7 Presets:** Launch `SoilClassifierApp` (defaults to `2. Lab Classifier`). Confirm `TargetProjectDropDown` is hidden in Tiers 1–2 and visible only in `3. Site Pro`. Confirm header `PresetDropDown` and `RunButton` are hidden cleanly in `1. Soil Explorer` (which has its own synced preset picker and live recalculation) and visible in `2. Lab Classifier` and `3. Site Pro`. Confirm `PresetDropDown` lists all 7 presets from `io.getPresetCatalog()` plus `'Custom / Borehole Sample'`.
2. **Tier 1 — Soil Explorer:** Click **1. Soil Explorer**. Select `'Silty Clay (CL-ML)'`, verify `Field Feel`, `Typical Source`, `Typical Role`, `Grain-Size Composition` stacked bar, and `USCS / AASHTO Decision Trace`. Drag `LL` and `PL` sliders (`LL=62, PL=24`) and confirm the red star moves live into `CH` (`Custom / Borehole Sample` activates), `StatusTextLabel` displays `'Warning'`, and `GlobalStatusLabel` states the active override. Click **Reset to Preset Plasticity** to restore `CL-ML`.
3. **Tier 1 -> Tier 2 Direct-Override Handoff:** Drag a slider in Tier 1, then click **2. Lab Classifier**. Confirm the amber `StatusLamp`, `'Warning'` `StatusTextLabel`, inline notice in `AtterbergMetricsPanel`, persistent reason in `GlobalStatusLabel`, and the **Use Blow-Count Trials** button (`UseTrialsButton`). Click **Use Blow-Count Trials** to revert cleanly to `core.computeAtterberg`.
4. **Tier 2 — Lab Classifier & Custom State Preservation:** Edit a sieve weight in `SieveTable`, verify `PresetDropDown.Value` switches to `'Custom / Borehole Sample'`, toggle `Hide/Show Decision Trace`, export a **Lab Sheet (PDF/PNG)** (`reportMode = 'lab'`), then click **3. Site Pro** and confirm your edited sieve weights stay intact.
5. **Tier 3 — Depth-Aware Single-Sample Suitability:** Select `'High-Plasticity Clay (CH)'` and `'Shallow Building Foundation'`, set `Sample Depth (m)` to `10`, and verify Tab 1 (`DepthZone`) and Tab 3 (`DepthEditField`, `Compaction / Ground Improvement` recommending deep foundations/ground improvement instead of a sheepsfoot roller, and `ScopeNoteLabel`).
6. **Tier 3 Tab 2 — Batch Borehole Profiler & Bridge:** Open **2. Batch Borehole Profiler**, import `data/sample_borehole_batch.csv`, verify the **Overall Borehole Profile Verdict** panel updates for `'Shallow Building Foundation'` (`BH-01_3.0m` `CH` warning referring to deeper `GW` bearing stratum) and updates live when switching to `'Earth Dam / Pond Liner'`. Select `BH-01_3.0m` and click **Load Selected Row into Analyzer** to verify `'Custom / Borehole Sample'` and `Depth = 3.0 m` sync back into Tab 1 & Tab 3.
7. **Tier 3 Tab 3 — Composite Site Report Export:** Add `Engineer Notes` and click **Export Lab Report (PDF/PNG)** (`reportMode = 'site'`) to confirm a single-page light-mode report with full USCS group name wrapping, unclipped plot titles, `Depth Zone`, `Compaction / Ground Impr.`, and `scopeNote` footer.

---

## Architecture & Module Map

| File | Responsibility |
|---|---|
| [`SoilClassifierApp.m`](../SoilClassifierApp.m) | 3-tier segmented header, shared sample state, Lab & SitePro tabs, thin callbacks, defensive error trapping |
| [`+ui/buildExplorerPanel.m`](../+ui/buildExplorerPanel.m) | Builds Tier 1 `Soil Explorer` layout (Field Guide, Composition Bar, Plasticity Playground, Identity Banner, Live Traces, Charts) |
| [`+ui/updateCompositionBar.m`](../+ui/updateCompositionBar.m) | Renders horizontal stacked `% Gravel` / `% Sand` / `% Fines` bar inside `CompositionAxes` |
| [`+ui/updatePlots.m`](../+ui/updatePlots.m) | Renders theme-adaptive (`'dark'` / `'light'`) Semi-Log Gradation Curve & Casagrande Plasticity Chart (with centered NP annotation) |
| [`+io/getPresetCatalog.m`](../+io/getPresetCatalog.m) | Returns the ordered 7-preset cell list and field-guide metadata table |
| [`+io/loadPreset.m`](../+io/loadPreset.m) | Returns sieve/pan/LL/PL trial tables + `fieldFeel`, `commonUse`, `typicalSource` for all 7 presets |
| [`+io/exportLabReport.m`](../+io/exportLabReport.m) | Exports light-mode composite PDF/PNG in `'lab'` mode or `'site'` mode (or legacy container handle) |

---

## Component Naming Reference

### Header Bar
| Component Type | Property Name | Purpose / Behavior |
|---|---|---|
| `uifigure` | `UIFigure` | Root window (`AutoResizeChildren = 'off'`) |
| `uibutton` | `ExplorerModeButton`, `LabModeButton`, `SiteProModeButton` | Segmented 3-tier mode switcher (`switchMode('Explorer' | 'Lab' | 'SitePro')`) |
| `uidropdown` | `PresetDropDown` | 7 presets from `io.getPresetCatalog()` + `'Custom / Borehole Sample'`; hidden in `1. Soil Explorer` (synced panel picker replaces it) |
| `uidropdown` | `TargetProjectDropDown` | Visible & enabled only in `3. Site Pro` (`Highway Subgrade`, `Shallow Building Foundation`, `Retaining Wall Backfill`, `Earth Dam / Pond Liner`) |
| `uibutton` | `RunButton` | Triggers `runAnalysis` across the shared active sample state; hidden in `1. Soil Explorer` (live recalculation) |
| `uilabel` / `uilamp` | `StatusTextLabel`, `StatusLamp` | Dynamic text (`'Valid'`, `'Warning'`, `'Input Error'`) + Green/Amber/Red lamp, both carrying a multi-line tooltip with active detail and Status Legend via `setAppStatus` |
| `uipanel` / `uilabel` | `GlobalStatusPanel`, `GlobalStatusLabel` | Persistent bottom status strip in `MainGrid` Row 3 showing the exact 1-line status reason across all 3 tiers (`setAppStatus`) |

### Tier 1 — Soil Explorer (`app.ExplorerUI.*`, built by `+ui/buildExplorerPanel.m`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uipanel` | `ExplorerUI.RootPanel` | Visible only in `'Explorer'` mode |
| `uidropdown` | `ExplorerUI.PresetDropDown` | Synced two-way with header `PresetDropDown` |
| `uilabel` | `ExplorerUI.SourceValueLabel`, `FieldFeelValueLabel`, `CommonUseValueLabel` | Plain-English preset field guide |
| `uiaxes` | `ExplorerUI.CompositionAxes` | Stacked grain-size composition bar (`ui.updateCompositionBar`) |
| `uicheckbox`, `uislider`, `uibutton` | `ExplorerUI.NonPlasticCheckBox`, `LLSlider`, `PLSlider`, `ResetPlasticityButton` | Live direct LL/PL override (`core.buildDirectAtterberg`) with `PL <= LL` auto-clamping |
| `uilabel`, `uitextarea`, `uiaxes` | `USCSSymbolLabel`, `AASHTOLabel`, `USCSTraceTextArea`, `AASHTOTraceTextArea`, `GradationAxes`, `CasagrandeAxes` | Live identity, step-by-step `decisionTrace`, and dual charts |

### Tier 2 & Tier 3 — Single-Sample Workbench (`SingleSampleTab`)
| Component Type | Property Name | Purpose / Table Schema |
|---|---|---|
| `uilabel` / `uibutton` | `ActiveSampleLabel`, `ClearInputsButton` | Displays active sample/borehole label and resets manual lab inputs |
| `uieditfield` (text) | `Tab1DepthEditField` | Visible in `3. Site Pro` only; synced two-way with Tab 3 `DepthEditField` and `SampleDepth_m` |
| `uitable` | `SieveTable` | Cell-backed (`table2cell`) columns `Sieve`, `Opening_mm`, `Retained_g`; `ColumnFormat = {'char', 'shortg', 'shortg'}` |
| `uieditfield` (numeric) | `PanEditField` | Pan mass in grams (`Pan (g)`) |
| `uicheckbox` | `NonPlasticCheckBox` | Synced with `ExplorerUI.NonPlasticCheckBox`; clears & disables LL/PL trial tables |
| `uitable` | `LLTable`, `PLTable` | Cell-backed (`table2cell`) trial tables (`ColumnFormat = {'shortg', 'bank'}` and `{'bank'}`) |
| `uipanel` / `uilabel` | `SuitabilityPanel`, `SuitabilityLabel`, `SuitabilityDepthZoneLabel` | Visible in `3. Site Pro` only; displays color-coded verdict pill and `adv.depthZone` |
| `uipanel` / `uibutton` | `LabActionsPanel`, `ToggleLabTraceButton`, `ExportLabSheetButton` | Visible in `2. Lab Classifier` only; collapses trace or exports `'lab'` PDF/PNG |
| `uilabel` / `uibutton` | `AtterbergWarningLabel`, `UseTrialsButton` | Shows amber flow-curve warning or Tier 1 direct-override notice + button to revert to `core.computeAtterberg` |
| `uipanel` / `uitextarea` | `LabTracePanel`, `LabUSCSTraceTextArea`, `LabAASHTOTraceTextArea` | Compact toggleable step-by-step `decisionTrace` in `2. Lab Classifier` |

### Tier 3 — Tab 2 (`BatchCSVTab`) & Tab 3 (`AdvisoryTab`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uipanel` / `uilabel` / `uitextarea` | `BoreholeProfilePanel`, `ProfileRatingLabel`, `ProfileHeadlineLabel`, `ProfileGoverningLabel`, `ProfileRationaleLabel`, `ProfileRecsTextArea` | Displays `core.evaluateBoreholeProfile(rawSamples, targetProject)` stratigraphic verdict & recommendations |
| `uibutton` / `uitable` | `ImportCSVButton`, `DownloadTemplateButton`, `CSVHelpButton`, `LoadToAnalyzerButton`, `ExportBatchButton`, `BatchTable` | Batch CSV import, template/help, borehole preview, borehole-to-Tab-1 bridge, and explicit `BatchTable.ColumnWidth` giving flexible `'1x'` width to `Compaction / Improvement` |
| `uilabel` | `AdvRollerValueLabel`, `ScopeNoteLabel` | Displays `adv.groundImprovement` (`Compaction / Ground Improvement:`) and `adv.scopeNote` disclaimer footer |
| `uieditfield` / `uitextarea` | `ProjectNameEditField`, `SampleIDEditField`, `DepthEditField`, `TestedByEditField`, `EngineerNotesTextArea` | Editable metadata (`Sample / BH ID:` widened to avoid truncation) included in `'site'` and `'lab'` PDF exports |

---

## Key Thin Callbacks for Native `.mlapp` Mirroring

```matlab
function runAnalysis(app)
    openings = app.extractNumericCol(app.SieveTable.Data, 2, 'Opening_mm');
    retained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
    grad = core.computeGradation(openings, retained, app.PanEditField.Value);

    if app.IsDirectAtterbergOverride
        att = core.buildDirectAtterberg(app.DirectLL, app.DirectPL, app.DirectIsNP);
    else
        llBlows = app.extractNumericCol(app.LLTable.Data, 1, 'Blows');
        llWater = app.extractNumericCol(app.LLTable.Data, 2, 'WaterContent');
        plWater = app.extractNumericCol(app.PLTable.Data, 1, 'WaterContent');
        att = core.computeAtterberg(llBlows, llWater, plWater);
    end

    uscs = core.classifyUSCS(grad, att);
    aash = core.classifyAASHTO(grad, att);
    adv  = core.evaluateSuitability(uscs, aash, grad, att, app.TargetProjectDropDown.Value, app.SampleDepth_m);
    % Update KPIs, decisionTrace areas, depth-aware advisory, ui.updatePlots, and ui.updateCompositionBar
end
```
