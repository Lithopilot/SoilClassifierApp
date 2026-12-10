# AppBase Architecture, Wiring & Verification Guide

## Programmatic `matlab.apps.AppBase` Architecture

MATLAB App Designer `.mlapp` files are binary OPC/ZIP archives (`matlab.apps.AppBase` XML + metadata + code packaged inside a ZIP container), which makes line-by-line Git diffing and multi-file code review difficult.

[`SoilClassifierApp.m`](../SoilClassifierApp.m) therefore implements the entire 2-mode interface as a standalone programmatic `matlab.apps.AppBase` class paired with modular UI helpers in [`+ui/`](../+ui/).

* Launch and run the application directly via `app = SoilClassifierApp;` in MATLAB.
* If rebuilding an equivalent `.mlapp` canvas wrapper inside MATLAB `appdesigner`, use the component property names and thin callback pattern documented below.

---

## Quick-Start Testing Commands

Run from the `SoilClassifierApp` project root in MATLAB:

```matlab
% 1. Launch interactive 2-Mode GUI window (starts in 2. Lab & Site Workbench)
app = SoilClassifierApp;

% 2. Run headless backend + GUI instantiation verification
run('tests/testVerification.m'); app = SoilClassifierApp; drawnow; delete(app); disp('GUI OK');
```

From PowerShell / Windows Terminal:

```powershell
matlab -batch "run('tests/testVerification.m'); app = SoilClassifierApp; drawnow; delete(app); disp('GUI OK');"
```

### 6-Step Manual Smoke Test Checklist

1. **Header 2-Mode Switcher & 12 Presets:** Launch `SoilClassifierApp` (defaults to `2. Lab & Site Workbench` with all 3 tabs visible). Confirm `PresetDropDown`, `TargetProjectDropDown`, and `RunButton` are visible in Workbench mode and hidden cleanly in `1. Soil Explorer` (which has its own synced preset picker and live recalculation). Confirm `PresetDropDown` lists all 12 presets from `io.getPresetCatalog()` plus `'Custom / Batch Sample'`.
2. **Mode 1 — Soil Explorer:** Click **1. Soil Explorer**. Select `'Elastic Silt (MH)'` and `'Poorly-Graded Sand (SP)'`, verify `Field Feel`, `Typical Source`, `Typical Role`, `Grain-Size Composition` stacked bar, and `USCS / AASHTO Decision Trace`. Drag `LL` and `PL` sliders (`LL=62, PL=24`) and confirm the red star moves live into `CH` (`Custom / Batch Sample` activates), `StatusTextLabel` displays `'Warning'`, and `GlobalStatusLabel` states the active override. Click **Reset to Preset Plasticity** to restore the preset.
3. **Explorer -> Workbench Direct-Override Handoff:** Drag a slider in `1. Soil Explorer`, then click **2. Lab & Site Workbench**. Confirm the amber `StatusLamp`, `'Warning'` `StatusTextLabel`, inline notice in `AtterbergMetricsPanel`, persistent reason in `GlobalStatusLabel`, and the **Use Blow-Count Trials** button (`UseTrialsButton`). Click **Use Blow-Count Trials** to revert cleanly to `core.computeAtterberg`.
4. **Tab 1 — Single-Sample Analyzer & Trace Toggle:** Edit a sieve weight in `SieveTable`, verify `PresetDropDown.Value` switches to `'Custom / Batch Sample'`, click **Show Decision Trace** / **Hide Decision Trace** inside `SuitabilityPanel`, and switch `Target Construction Project` to confirm live verdict updates.
5. **Tab 2 — Batch CSV Processor & Bridge:** Open **2. Batch CSV Processor**, import `data/sample_soil_batch.csv`, verify the 3 rows (`Sample-01..03`) classify cleanly and summary counts update live when switching `Target Construction Project`. Select `Sample-02` (`CH`) and click **Load Selected Row into Analyzer** to verify `'Custom / Batch Sample'` syncs cleanly back into Tab 1 & Tab 3.
6. **Tab 3 — Unified Report Export Hub:** Add `Engineer Notes` and test both **Export Lab Sheet (PDF/PNG)** (`reportMode = 'lab'`) and **Export Site Report (PDF/PNG)** (`reportMode = 'site'`) to confirm clean single-page light-mode reports with full USCS group name wrapping, unclipped plot titles, and `scopeNote` footer.

---

## Architecture & Module Map

| File | Responsibility |
|---|---|
| [`SoilClassifierApp.m`](../SoilClassifierApp.m) | 2-mode segmented header, shared sample state, 3-tab workbench, thin callbacks, defensive error trapping |
| [`+ui/buildExplorerPanel.m`](../+ui/buildExplorerPanel.m) | Builds Mode 1 `Soil Explorer` layout (Field Guide, Composition Bar, Plasticity Playground, Identity Banner, Live Traces, Charts) |
| [`+ui/updateCompositionBar.m`](../+ui/updateCompositionBar.m) | Renders horizontal stacked `% Gravel` / `% Sand` / `% Fines` bar inside `CompositionAxes` |
| [`+ui/updatePlots.m`](../+ui/updatePlots.m) | Renders theme-adaptive (`'dark'` / `'light'`) Semi-Log Gradation Curve & Casagrande Plasticity Chart (with centered NP annotation) |
| [`+io/getPresetCatalog.m`](../+io/getPresetCatalog.m) | Returns the ordered 12-preset cell list and field-guide metadata table |
| [`+io/loadPreset.m`](../+io/loadPreset.m) | Returns sieve/pan/LL/PL trial tables + `fieldFeel`, `commonUse`, `typicalSource` for all 12 presets |
| [`+io/exportLabReport.m`](../+io/exportLabReport.m) | Exports light-mode composite PDF/PNG in `'lab'` mode or `'site'` mode (or legacy container handle) |

---

## Component Naming Reference

### Header Bar
| Component Type | Property Name | Purpose / Behavior |
|---|---|---|
| `uifigure` | `UIFigure` | Root window (`AutoResizeChildren = 'off'`) |
| `uibutton` | `ExplorerModeButton`, `WorkbenchModeButton` | Segmented 2-mode switcher (`switchMode('Explorer' | 'Workbench')`) |
| `uidropdown` | `PresetDropDown` | 12 presets from `io.getPresetCatalog()` + `'Custom / Batch Sample'`; hidden in `1. Soil Explorer` (synced panel picker replaces it) |
| `uidropdown` | `TargetProjectDropDown` | Visible & enabled in `2. Lab & Site Workbench` (`Highway Subgrade`, `Shallow Building Foundation`, `Retaining Wall Backfill`, `Earth Dam / Pond Liner`) |
| `uibutton` | `RunButton` | Triggers `runAnalysis` across the shared active sample state; hidden in `1. Soil Explorer` (live recalculation) |
| `uilabel` / `uilamp` | `StatusTextLabel`, `StatusLamp` | Dynamic text (`'Valid'`, `'Warning'`, `'Input Error'`) + Green/Amber/Red lamp, both carrying a multi-line tooltip with active detail and Status Legend via `setAppStatus` |
| `uipanel` / `uilabel` | `GlobalStatusPanel`, `GlobalStatusLabel` | Persistent bottom status strip in `MainGrid` Row 3 showing the exact 1-line status reason across both modes and all tabs (`setAppStatus`) |

### Mode 1 — Soil Explorer (`app.ExplorerUI.*`, built by `+ui/buildExplorerPanel.m`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uipanel` | `ExplorerUI.RootPanel` | Visible only in `'Explorer'` mode |
| `uidropdown` | `ExplorerUI.PresetDropDown` | Synced two-way with header `PresetDropDown` |
| `uilabel` | `ExplorerUI.SourceValueLabel`, `FieldFeelValueLabel`, `CommonUseValueLabel` | Plain-English preset field guide |
| `uiaxes` | `ExplorerUI.CompositionAxes` | Stacked grain-size composition bar (`ui.updateCompositionBar`) |
| `uicheckbox`, `uislider`, `uibutton` | `ExplorerUI.NonPlasticCheckBox`, `LLSlider`, `PLSlider`, `ResetPlasticityButton` | Live direct LL/PL override (`core.buildDirectAtterberg`) with `PL <= LL` auto-clamping |
| `uilabel`, `uitextarea`, `uiaxes` | `USCSSymbolLabel`, `AASHTOLabel`, `USCSTraceTextArea`, `AASHTOTraceTextArea`, `GradationAxes`, `CasagrandeAxes` | Live identity, step-by-step `decisionTrace`, and dual charts |

### Mode 2 — Tab 1 (`SingleSampleTab`)
| Component Type | Property Name | Purpose / Table Schema |
|---|---|---|
| `uilabel` / `uibutton` | `ActiveSampleLabel`, `ClearInputsButton` | Displays active sample label and resets manual lab inputs |
| `uitable` | `SieveTable` | Cell-backed (`table2cell`) columns `Sieve`, `Opening_mm`, `Retained_g`; `ColumnFormat = {'char', 'shortg', 'shortg'}` |
| `uieditfield` (numeric) | `PanEditField` | Pan mass in grams (`Pan (g)`) |
| `uicheckbox` | `NonPlasticCheckBox` | Synced with `ExplorerUI.NonPlasticCheckBox`; clears & disables LL/PL trial tables |
| `uitable` | `LLTable`, `PLTable` | Cell-backed (`table2cell`) trial tables (`ColumnFormat = {'shortg', 'bank'}` and `{'bank'}`) |
| `uipanel` / `uilabel` / `uibutton` | `SuitabilityPanel`, `SuitabilityLabel`, `ToggleLabTraceButton` | Displays color-coded suitability verdict pill + on-demand Decision Trace toggle |
| `uilabel` / `uibutton` | `AtterbergWarningLabel`, `UseTrialsButton` | Shows amber flow-curve warning or Explorer direct-override notice + button to revert to `core.computeAtterberg` |
| `uipanel` / `uitextarea` | `LabTracePanel`, `LabUSCSTraceTextArea`, `LabAASHTOTraceTextArea` | Compact toggleable step-by-step `decisionTrace` right below KPI cards |

### Mode 2 — Tab 2 (`BatchCSVTab`) & Tab 3 (`AdvisoryTab`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uibutton` / `uitable` / `uipanel` | `ImportCSVButton`, `DownloadTemplateButton`, `CSVHelpButton`, `LoadToAnalyzerButton`, `ExportBatchButton`, `BatchTable`, `BatchPreviewPanel` | Batch CSV import, template/help, batch summary counts, full-width selected-sample preview, sample-to-Tab-1 bridge (`loadSampleIntoAnalyzer`), and explicit `BatchTable.ColumnWidth` giving flexible `'1x'` width to `Compaction Equipment` |
| `uilabel` | `AdvRollerValueLabel`, `ScopeNoteLabel` | Displays `adv.compactionAdvice` (`Compaction Equipment:`) and `adv.scopeNote` disclaimer footer |
| `uieditfield` / `uitextarea` / `uibutton` | `ProjectNameEditField`, `SampleIDEditField`, `TestedByEditField`, `EngineerNotesTextArea`, `ExportLabSheetButton`, `ExportReportButton` | Editable metadata + unified `'lab'` and `'site'` PDF/PNG export buttons |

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
    adv  = core.evaluateSuitability(uscs, aash, grad, att, app.TargetProjectDropDown.Value);
    % Update KPIs, decisionTrace areas, project-specific advisory, ui.updatePlots, and ui.updateCompositionBar
end
```
