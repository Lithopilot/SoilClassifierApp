# App Designer Wiring & Testing Guide (For Paul)

## Why `SoilClassifierApp.m` Exists Instead of a Text-Edited `.mlapp`

MATLAB App Designer `.mlapp` files are **proprietary binary OPC/ZIP archives** (`matlab.apps.AppBase` XML + metadata + code packaged inside a ZIP container). Writing plain MATLAB code directly to a `.mlapp` filename produces a corrupted archive that App Designer refuses to open.

To give the team an immediately runnable GUI without corrupting `.mlapp`, [`SoilClassifierApp.m`](../SoilClassifierApp.m) implements the entire interface as a standalone programmatic `matlab.apps.AppBase` class using `uigridlayout`, `uifigure`, `uitabgroup`, `uitable`, and `uiaxes`.

* You can **run, demo, and submit `SoilClassifierApp.m` directly** as-is (`app = SoilClassifierApp;`).
* If your grading rubric specifically requires a native `.mlapp` file created inside the MATLAB App Designer canvas, follow the component names and thin callbacks below inside App Designer (`appdesigner`).

---

## Quick-Start Testing Commands

Run from the `SoilClassifierApp` project root in MATLAB:

```matlab
% 1. Launch interactive GUI window
app = SoilClassifierApp;

% 2. Run headless backend + GUI instantiation verification
run('tests/testVerification.m'); app = SoilClassifierApp; delete(app); disp('GUI OK');
```

From PowerShell / Windows Terminal:

```powershell
matlab -batch "run('tests/testVerification.m'); app = SoilClassifierApp; delete(app); disp('GUI OK');"
```

### 6-Step Manual Smoke Test Checklist

1. **Startup Preset & Badge Contrast:** Launch `SoilClassifierApp`. Confirm `'Sand with Silt (SP-SM)'` loads with **Green** `StatusLamp`, USCS `SP-SM`, AASHTO `A-2-4 (0)`, green `SuitabilityLabel` pill `SUITABLE (GOOD)`, and both plots rendered.
2. **Preset, Project Switching & Amber Badge:** Switch **Target Construction Project** to `'Retaining Wall Backfill'` and confirm `SuitabilityLabel` turns Amber with dark charcoal text (`CAUTION (FAIR)`). Switch **Demo Preset** to `'High-Plasticity Clay (CH)'` (`D10`/`Cu`/`Cc` show `N/A`, badge turns Red for `Highway Subgrade`), then switch project to `'Earth Dam / Pond Liner'` (badge turns Green).
3. **Non-Plastic Checkbox, Clear Inputs & Flow-Curve Warning:** Switch to `'Well-Graded Gravel (GW)'` (checkbox `Non-Plastic (NP) Soil` checks automatically, LL/PL tables disable, and Casagrande shows the centered `Non-Plastic (NP)` annotation). Test `Clear Inputs`, then enter an inverted LL flow curve (water content increasing with blow count) and verify `StatusLamp` turns **Amber** with an inline warning in the Atterberg panel. Test negative sieve weight to verify **Red** `StatusLamp` and `uialert`.
4. **Tab 2 Batch CSV & Template/Help:** Open **2. Batch CSV Processor**, click **Download CSV Template** and **CSV Format Help**, then click **Import CSV...** and load `data/sample_borehole_batch.csv`. Verify `BH-01_1.5m` classifies as `A-2-4 (0)`, `BH-01_4.5m` shows `"NP"` in `LL (%)` / `PI (%)`, and the summary strip shows live `Suitable | Caution | Unsuitable` counts.
5. **Borehole-to-Tab-1 Bridge:** Click row 2 (`BH-01_3.0m`) in `BatchTable`, confirm the **Selected Borehole Preview** panel updates, then click **Load Selected Row into Analyzer**. Confirm focus switches to Tab 1 with `Active Sample: BH-01_3.0m` (`CH` / `A-7-6 (16)`), and Tab 3 auto-populates `Sample / Borehole ID` (`BH-01_3.0m`) and `Depth (m)` (`3.0`).
6. **Tab 3 Composite Report Export:** Open **3. Construction Advisory & Report Export**, edit `Project Name`, `Tested By`, and `Engineer Notes`, then click **Export Lab Report (PDF/PNG)** to generate a single-page light-mode report via `io.exportLabReport`.

---

## Component Naming Reference

Keep these exact App Designer component `Name` properties so callbacks stay aligned with [`README.md`](../README.md) and [`SoilClassifierApp.m`](../SoilClassifierApp.m):

### Header Bar
| Component Type | Property Name | Purpose / Initial Values |
|---|---|---|
| `uifigure` | `UIFigure` | Root window (`AutoResizeChildren = 'off'`) |
| `uidropdown` | `PresetDropDown` | `'Sand with Silt (SP-SM)'`, `'High-Plasticity Clay (CH)'`, `'Well-Graded Gravel (GW)'` |
| `uidropdown` | `TargetProjectDropDown` | `'Highway Subgrade'`, `'Shallow Building Foundation'`, `'Retaining Wall Backfill'`, `'Earth Dam / Pond Liner'` |
| `uibutton` | `RunButton` | Primary trigger (`Run Classification & Advice`) |
| `uilamp` | `StatusLamp` | Green `[0.09, 0.64, 0.29]` valid, Amber `[0.95, 0.70, 0.15]` flow-curve warning, Red `[0.86, 0.15, 0.15]` validation error |

### Tab 1 — Single-Sample Analyzer (`SingleSampleTab`)
| Component Type | Property Name | Purpose / Table Schema |
|---|---|---|
| `uilabel` / `uibutton` | `ActiveSampleLabel`, `ClearInputsButton` | Displays active sample/borehole label and resets manual lab inputs |
| `uitable` | `SieveTable` | Cell-backed (`table2cell`) columns `Sieve`, `Opening_mm`, `Retained_g`; `ColumnFormat = {'char', 'shortg', 'shortg'}`, `ColumnEditable = [false, true, true]` |
| `uieditfield` (numeric) | `PanEditField` | Pan mass in grams (`Pan (g)`) |
| `uicheckbox` | `NonPlasticCheckBox` | `'Non-Plastic (NP) Soil'` — clears & disables `LLTable`, `PLTable`, and row buttons |
| `uitable` | `LLTable` | Cell-backed (`table2cell`) columns `Blows`, `WaterContent`; `ColumnFormat = {'shortg', 'bank'}`, `ColumnEditable = [true, true]` |
| `uitable` | `PLTable` | Cell-backed (`table2cell`) column `WaterContent`; `ColumnFormat = {'bank'}`, `ColumnEditable = true` |
| `uibutton` | `AddLLRowButton` / `RemoveLLRowButton` | Add/remove Liquid Limit trial rows |
| `uibutton` | `AddPLRowButton` / `RemovePLRowButton` | Add/remove Plastic Limit trial rows |
| `uilabel` | `USCSSymbolLabel`, `USCSNameLabel` | Displays `uscs.symbol` and `uscs.name` (`uscs.soilType`) |
| `uilabel` | `AASHTOLabel`, `AASHTODescLabel` | Displays `aash.fullCode` and `aash.desc` |
| `uipanel` / `uilabel` | `SuitabilityPanel`, `SuitabilityProjectLabel`, `SuitabilityLabel` | `SuitabilityLabel` is an explicit color-coded `uilabel` pill (`BackgroundColor = adv.badgeColor`, white on green/red, dark charcoal on amber) |
| `uilabel` | `GravelMetricLabel`, `SandMetricLabel`, `FinesMetricLabel`, `D10MetricLabel`, `D30MetricLabel`, `D60MetricLabel`, `CuMetricLabel`, `CcMetricLabel` | Gradation KPI readout (`grad.gravelPct`, `sandPct`, `finesPct`, `D10`, `D30`, `D60`, `Cu`, `Cc`) |
| `uilabel` | `LLMetricLabel`, `PLMetricLabel`, `PIMetricLabel`, `R2MetricLabel`, `AtterbergWarningLabel` | Atterberg KPI readout (`NP` when non-plastic) + inline amber flow-curve reliability warning |
| `uiaxes` | `GradationAxes`, `CasagrandeAxes` | Passed directly to `ui.updatePlots(app.GradationAxes, app.CasagrandeAxes, grad, att, uscs)` |

### Tab 2 — Batch CSV Processor (`BatchCSVTab`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uibutton` | `ImportCSVButton` | Opens `uigetfile('*.csv')` defaulting to `data/sample_borehole_batch.csv` |
| `uibutton` | `DownloadTemplateButton`, `CSVHelpButton` | Generates `soil_batch_template.csv` and opens the CSV schema/units help alert |
| `uibutton` | `LoadToAnalyzerButton`, `ExportBatchButton` | Loads the selected borehole row into Tab 1 (`loadBoreholeIntoAnalyzer`) or exports `BatchDisplayTable` via `writetable` |
| `uilabel` | `BatchFileLabel` | Loaded CSV filename, sample count, and active project |
| `uitable` | `BatchTable` | Displays `SampleID`, `USCS`, `SoilName`, `AASHTO`, `LL_pct` (`"NP"` if non-plastic), `PI_pct` (`"NP"` if non-plastic), `Suitability`, `Roller`; `CellSelectionCallback` tracks active borehole |
| `uilabel` | `BatchStatusLabel`, `BatchSuitableCountLabel`, `BatchCautionCountLabel`, `BatchUnsuitableCountLabel` | Live batch summary strip (`X Suitable`, `Y Caution`, `Z Unsuitable`) |
| `uipanel` / `uilabel` | `BatchPreviewPanel`, `PreviewSampleValueLabel`, `PreviewReasonValueLabel`, `PreviewStabValueLabel` | Live engineering rationale & stabilization preview for the selected borehole |

### Tab 3 — Construction Advisory & Report Export (`AdvisoryTab`)
| Component Type | Property Name | Purpose |
|---|---|---|
| `uipanel` / `uilabel` | `AdvisoryBannerPanel`, `AdvisoryHeaderLabel`, `AdvisoryContextLabel` | `AdvisoryHeaderLabel` is an explicit color-coded `uilabel` banner (`BackgroundColor = adv.badgeColor`) |
| `uilabel` | `AdvVerdictValueLabel`, `AdvReasonValueLabel`, `AdvDrainageValueLabel`, `AdvSwellValueLabel`, `AdvRollerValueLabel`, `AdvStabilizationValueLabel`, `AdvStrengthValueLabel` | Structured engineering advisory fields |
| `uieditfield` / `uitextarea` | `ProjectNameEditField`, `SampleIDEditField`, `DepthEditField`, `TestedByEditField`, `EngineerNotesTextArea` | Editable sample metadata & engineer notes included in composite PDF/PNG export |
| `uibutton` | `ExportReportButton` | Calls `io.exportLabReport(app.buildReportData(), outPath)` for single-page light-mode PDF/PNG export |

---

## Thin Callbacks for Native `.mlapp` Mirroring

If building a native `.mlapp` in App Designer, keep all math, plotting, and file I/O inside `+core`, `+io`, and `+ui`. Add private properties (`ProjectRoot`, `LastBatchFilePath`, `BatchResultsTable`, `BatchDisplayTable`, `BatchRawSamples`, `SelectedBatchRow`, `LastGrad`, `LastAtt`, `LastUSCS`, `LastAASHTO`, `LastAdvice`) and paste these thin methods:

### 1. Helper Methods (`Access = private`)

```matlab
function fg = getBadgeFontColor(~, rating)
    if contains(upper(char(rating)), 'CAUTION')
        fg = [0.12, 0.14, 0.18]; % Dark charcoal on amber
    else
        fg = [1.00, 1.00, 1.00]; % White on green/red
    end
end

function vec = extractNumericCol(~, data, colIdx, colName)
    if isempty(data)
        vec = zeros(0, 1);
    elseif istable(data)
        vec = double(data.(colName)(:));
    elseif iscell(data)
        vec = nan(size(data, 1), 1);
        for k = 1:size(data, 1)
            val = data{k, colIdx};
            if isnumeric(val) && ~isempty(val)
                vec(k) = double(val(1));
            elseif (ischar(val) || isstring(val)) && ~isempty(strtrim(char(val)))
                vec(k) = str2double(strtrim(char(val)));
            end
        end
    else
        vec = double(data(:, colIdx));
    end
end

function runAnalysis(app)
    openings = app.extractNumericCol(app.SieveTable.Data, 2, 'Opening_mm');
    retained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
    llBlows  = app.extractNumericCol(app.LLTable.Data,    1, 'Blows');
    llWater  = app.extractNumericCol(app.LLTable.Data,    2, 'WaterContent');
    plWater  = app.extractNumericCol(app.PLTable.Data,    1, 'WaterContent');
    project  = app.TargetProjectDropDown.Value;

    grad = core.computeGradation(openings, retained, app.PanEditField.Value);
    att  = core.computeAtterberg(llBlows, llWater, plWater);
    uscs = core.classifyUSCS(grad, att);
    aash = core.classifyAASHTO(grad, att);
    adv  = core.evaluateSuitability(uscs, aash, grad, att, project);

    app.LastGrad = grad; app.LastAtt = att;
    app.LastUSCS = uscs; app.LastAASHTO = aash; app.LastAdvice = adv;

    badgeFg = app.getBadgeFontColor(adv.rating);
    app.USCSSymbolLabel.Text             = char(uscs.symbol);
    app.USCSNameLabel.Text               = sprintf('%s (%s)', char(uscs.name), char(uscs.soilType));
    app.AASHTOLabel.Text                 = aash.fullCode;
    app.AASHTODescLabel.Text             = char(aash.desc);
    app.SuitabilityProjectLabel.Text     = upper(char(adv.targetProject));
    app.SuitabilityLabel.Text            = char(adv.rating);
    app.SuitabilityLabel.BackgroundColor = adv.badgeColor;
    app.SuitabilityLabel.FontColor       = badgeFg;

    app.AdvisoryHeaderLabel.Text            = sprintf('%s  -  %s', char(adv.rating), char(adv.targetProject));
    app.AdvisoryHeaderLabel.BackgroundColor = adv.badgeColor;
    app.AdvisoryHeaderLabel.FontColor       = badgeFg;

    ui.updatePlots(app.GradationAxes, app.CasagrandeAxes, grad, att, uscs);

    if ~isempty(att.llBlows) && (~isnan(att.slope) && att.slope >= 0 || ~isnan(att.R2) && att.R2 < 0.85)
        app.StatusLamp.Color = [0.95, 0.70, 0.15]; % Amber quality warning
        app.AtterbergWarningLabel.Text = 'Warning: Check LL flow-curve slope / R^2 reliability.';
    else
        app.StatusLamp.Color = [0.09, 0.64, 0.29]; % Green
        app.AtterbergWarningLabel.Text = '';
    end
end

function handleError(app, ME)
    app.StatusLamp.Color = [0.86, 0.15, 0.15]; % Red
    uialert(app.UIFigure, ME.message, 'Input Validation Error');
end
```

### 2. Batch CSV & Borehole-to-Tab-1 Bridge Callbacks

```matlab
function ImportCSVButtonPushed(app, event)
    try
        defaultCsv = fullfile(app.ProjectRoot, 'data', 'sample_borehole_batch.csv');
        if ~isfile(defaultCsv), defaultCsv = fullfile(app.ProjectRoot, '*.csv'); end
        [fileName, folderPath] = uigetfile({'*.csv', 'CSV Files (*.csv)'}, 'Select Batch Soil CSV File', defaultCsv);
        if isequal(fileName, 0), return; end

        filePath = fullfile(folderPath, fileName);
        [summaryTbl, rawSamples] = io.importBatchCSV(filePath, app.TargetProjectDropDown.Value);
        app.LastBatchFilePath        = filePath;
        app.BatchResultsTable        = summaryTbl;
        app.BatchRawSamples          = rawSamples;
        app.BatchTable.Data          = summaryTbl; % Or formatted display table with "NP"
        app.SelectedBatchRow         = 1;
        app.LoadToAnalyzerButton.Enable = 'on';
        app.ExportBatchButton.Enable    = 'on';
        app.StatusLamp.Color            = [0.09, 0.64, 0.29];
    catch ME
        app.handleError(ME);
    end
end

function BatchTableCellSelection(app, event)
    try
        if isempty(event) || isempty(event.Indices) || isempty(app.BatchRawSamples), return; end
        dispRow = event.Indices(1, 1);
        tblData = app.BatchTable.DisplayData;
        if isempty(tblData), tblData = app.BatchTable.Data; end
        selectedID = string(tblData.SampleID(dispRow));
        matchIdx = find(string({app.BatchRawSamples.SampleID}) == selectedID, 1, 'first');
        if ~isempty(matchIdx)
            app.SelectedBatchRow = matchIdx;
        end
    catch ME
        app.handleError(ME);
    end
end

function LoadToAnalyzerButtonPushed(app, event)
    try
        s = app.BatchRawSamples(app.SelectedBatchRow);
        app.SieveTable.Data  = table2cell(s.sieveTable);
        app.PanEditField.Value = s.pan_g;
        app.LLTable.Data     = table2cell(s.llTable); % Use cell(0, 2) if empty
        app.PLTable.Data     = table2cell(s.plTable); % Use cell(0, 1) if empty
        app.NonPlasticCheckBox.Value = isempty(s.llTable);
        app.SampleIDEditField.Value  = char(s.SampleID);
        app.runAnalysis();
        app.TabGroup.SelectedTab = app.SingleSampleTab;
    catch ME
        app.handleError(ME);
    end
end
```

### 3. Composite Light-Mode Report Export Callback

```matlab
function ExportReportButtonPushed(app, event)
    try
        [fileName, folderPath] = uiputfile({'*.pdf', 'PDF Report (*.pdf)'; '*.png', 'PNG Image (*.png)'}, ...
            'Export Lab Report', fullfile(app.ProjectRoot, 'SoilClassificationReport.pdf'));
        if isequal(fileName, 0), return; end

        reportData = struct( ...
            'grad', app.LastGrad, 'att', app.LastAtt, ...
            'uscs', app.LastUSCS, 'aash', app.LastAASHTO, 'adv', app.LastAdvice, ...
            'meta', struct( ...
                'projectName', app.ProjectNameEditField.Value, ...
                'sampleID',    app.SampleIDEditField.Value, ...
                'depth',       app.DepthEditField.Value, ...
                'testedBy',    app.TestedByEditField.Value, ...
                'notes',       strjoin(string(app.EngineerNotesTextArea.Value), ' ')));

        io.exportLabReport(reportData, fullfile(folderPath, fileName));
        app.StatusLamp.Color = [0.09, 0.64, 0.29];
    catch ME
        app.handleError(ME);
    end
end
```

---

## Dark-Theme & Composite Export Notes

* **Dark-Theme Badges:** MATLAB Dark Theme overrides `uipanel.BackgroundColor`. Always apply `adv.badgeColor` to an explicit `uilabel` pill/banner (`SuitabilityLabel`, `AdvisoryHeaderLabel`) rather than relying solely on the parent `uipanel`, and pair Amber (`CAUTION`) backgrounds with dark charcoal `[0.12, 0.14, 0.18]` text.
* **Theme-Adaptive Plots (`+ui/updatePlots.m`):** `ui.updatePlots(axGrad, axCasa, grad, att, uscs, themeMode)` defaults to `'dark'` on dark UI axes (gold `D10`/`D30`/`D60` labels, light-slate `CL-ML` bounds, centered `Non-Plastic (NP)` annotation) and switches cleanly to `'light'` when called by `io.exportLabReport` for white-background PDF/PNG reports.
* **Single-Page Composite Export (`+io/exportLabReport.m`):** Passing a `reportData` struct generates a clean, letter-portrait light-mode report figure (metadata, KPIs, both plots in `'light'` mode, advisory, and engineer notes) and exports vector PDF or 200-DPI PNG via `exportgraphics` inside an `onCleanup` guard. Legacy `io.exportLabReport(figHandle, outPath)` calls remain supported.
