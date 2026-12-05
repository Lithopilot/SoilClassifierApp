classdef SoilClassifierApp < matlab.apps.AppBase
    % SOILCLASSIFIERAPP Geotechnical Soil Classification & Decision Support System.
    %   3-Tier Progressive Disclosure AppBase GUI:
    %     1. Soil Explorer  - Interactive plasticity playground & decision traces
    %     2. Lab Classifier - Standard ASTM D2487 / AASHTO M 145 lab workbench
    %     3. Site Pro       - Depth-aware suitability, borehole profiler & advisory
    %
    %   Launch via:
    %       app = SoilClassifierApp;

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                   matlab.ui.Figure
        MainGrid                   matlab.ui.container.GridLayout
        HeaderPanel                matlab.ui.container.Panel
        HeaderGrid                 matlab.ui.container.GridLayout
        TitleLabel                 matlab.ui.control.Label
        SubtitleLabel              matlab.ui.control.Label
        ModeSwitcherGrid           matlab.ui.container.GridLayout
        ExplorerModeButton         matlab.ui.control.Button
        LabModeButton              matlab.ui.control.Button
        SiteProModeButton          matlab.ui.control.Button
        PresetControlGrid          matlab.ui.container.GridLayout
        PresetDropDownLabel        matlab.ui.control.Label
        PresetDropDown             matlab.ui.control.DropDown
        ProjectControlGrid         matlab.ui.container.GridLayout
        TargetProjectDropDownLabel matlab.ui.control.Label
        TargetProjectDropDown      matlab.ui.control.DropDown
        RunButton                  matlab.ui.control.Button
        StatusGrid                 matlab.ui.container.GridLayout
        StatusTextLabel            matlab.ui.control.Label
        StatusLamp                 matlab.ui.control.Lamp
        GlobalStatusPanel          matlab.ui.container.Panel
        GlobalStatusGrid           matlab.ui.container.GridLayout
        GlobalStatusLabel          matlab.ui.control.Label

        ExplorerUI                 struct = struct()
        TabGroup                   matlab.ui.container.TabGroup

        % Tab 1: Single-Sample Analyzer (shared across Tier 2 & Tier 3)
        SingleSampleTab            matlab.ui.container.Tab
        SingleTabGrid              matlab.ui.container.GridLayout
        InputPanel                 matlab.ui.container.Panel
        InputGrid                  matlab.ui.container.GridLayout
        SampleActionGrid           matlab.ui.container.GridLayout
        ActiveSampleLabel          matlab.ui.control.Label
        ClearInputsButton          matlab.ui.control.Button
        Tab1DepthGrid              matlab.ui.container.GridLayout
        Tab1DepthLabel             matlab.ui.control.Label
        Tab1DepthEditField         matlab.ui.control.EditField
        SieveTableLabel            matlab.ui.control.Label
        SieveTable                 matlab.ui.control.Table
        PanGrid                    matlab.ui.container.GridLayout
        PanEditFieldLabel          matlab.ui.control.Label
        PanEditField               matlab.ui.control.NumericEditField
        NonPlasticCheckBox         matlab.ui.control.CheckBox
        LLHeaderGrid               matlab.ui.container.GridLayout
        LLTableLabel               matlab.ui.control.Label
        AddLLRowButton             matlab.ui.control.Button
        RemoveLLRowButton          matlab.ui.control.Button
        LLTable                    matlab.ui.control.Table
        PLHeaderGrid               matlab.ui.container.GridLayout
        PLTableLabel               matlab.ui.control.Label
        AddPLRowButton             matlab.ui.control.Button
        RemovePLRowButton          matlab.ui.control.Button
        PLTable                    matlab.ui.control.Table

        RightGrid                  matlab.ui.container.GridLayout
        KPIGrid                    matlab.ui.container.GridLayout
        USCSPanel                  matlab.ui.container.Panel
        USCSGrid                   matlab.ui.container.GridLayout
        USCSSymbolLabel            matlab.ui.control.Label
        USCSNameLabel              matlab.ui.control.Label
        AASHTOPanel                matlab.ui.container.Panel
        AASHTOGrid                 matlab.ui.container.GridLayout
        AASHTOLabel                matlab.ui.control.Label
        AASHTODescLabel            matlab.ui.control.Label
        SuitabilityPanel           matlab.ui.container.Panel
        SuitabilityGrid            matlab.ui.container.GridLayout
        SuitabilityProjectLabel    matlab.ui.control.Label
        SuitabilityLabel           matlab.ui.control.Label
        SuitabilityDepthZoneLabel  matlab.ui.control.Label
        LabActionsPanel            matlab.ui.container.Panel
        LabActionsGrid             matlab.ui.container.GridLayout
        ToggleLabTraceButton       matlab.ui.control.Button
        ExportLabSheetButton       matlab.ui.control.Button
        GradationMetricsPanel      matlab.ui.container.Panel
        GradationMetricsGrid       matlab.ui.container.GridLayout
        GravelMetricLabel          matlab.ui.control.Label
        SandMetricLabel            matlab.ui.control.Label
        FinesMetricLabel           matlab.ui.control.Label
        D10MetricLabel             matlab.ui.control.Label
        D30MetricLabel             matlab.ui.control.Label
        D60MetricLabel             matlab.ui.control.Label
        CuMetricLabel              matlab.ui.control.Label
        CcMetricLabel              matlab.ui.control.Label
        AtterbergMetricsPanel      matlab.ui.container.Panel
        AtterbergMetricsGrid       matlab.ui.container.GridLayout
        LLMetricLabel              matlab.ui.control.Label
        PLMetricLabel              matlab.ui.control.Label
        PIMetricLabel              matlab.ui.control.Label
        R2MetricLabel              matlab.ui.control.Label
        AtterbergWarningLabel      matlab.ui.control.Label
        UseTrialsButton            matlab.ui.control.Button

        LabTracePanel              matlab.ui.container.Panel
        LabTraceGrid               matlab.ui.container.GridLayout
        LabUSCSTraceTextArea       matlab.ui.control.TextArea
        LabAASHTOTraceTextArea     matlab.ui.control.TextArea

        PlotsPanel                 matlab.ui.container.Panel
        PlotsGrid                  matlab.ui.container.GridLayout
        GradationAxes              matlab.ui.control.UIAxes
        CasagrandeAxes             matlab.ui.control.UIAxes

        % Tab 2: Batch Borehole Profiler (Tier 3)
        BatchCSVTab                matlab.ui.container.Tab
        BatchTabGrid               matlab.ui.container.GridLayout
        BatchToolbarGrid           matlab.ui.container.GridLayout
        ImportCSVButton            matlab.ui.control.Button
        DownloadTemplateButton     matlab.ui.control.Button
        CSVHelpButton              matlab.ui.control.Button
        BatchFileLabel             matlab.ui.control.Label
        LoadToAnalyzerButton       matlab.ui.control.Button
        ExportBatchButton          matlab.ui.control.Button
        BatchTable                 matlab.ui.control.Table
        BatchSummaryPanel          matlab.ui.container.Panel
        BatchSummaryGrid           matlab.ui.container.GridLayout
        BatchStatusLabel           matlab.ui.control.Label
        BatchSuitableCountLabel    matlab.ui.control.Label
        BatchCautionCountLabel     matlab.ui.control.Label
        BatchUnsuitableCountLabel  matlab.ui.control.Label
        BatchBottomGrid            matlab.ui.container.GridLayout
        BoreholeProfilePanel       matlab.ui.container.Panel
        BoreholeProfileGrid        matlab.ui.container.GridLayout
        ProfileHeaderGrid          matlab.ui.container.GridLayout
        ProfileRatingLabel         matlab.ui.control.Label
        ProfileHeadlineLabel       matlab.ui.control.Label
        ProfileGoverningKeyLabel   matlab.ui.control.Label
        ProfileGoverningLabel      matlab.ui.control.Label
        ProfileRationaleKeyLabel   matlab.ui.control.Label
        ProfileRationaleLabel      matlab.ui.control.Label
        ProfileRecsKeyLabel        matlab.ui.control.Label
        ProfileRecsTextArea        matlab.ui.control.TextArea
        BatchPreviewPanel          matlab.ui.container.Panel
        BatchPreviewGrid           matlab.ui.container.GridLayout
        PreviewSampleKeyLabel      matlab.ui.control.Label
        PreviewSampleValueLabel    matlab.ui.control.Label
        PreviewReasonKeyLabel      matlab.ui.control.Label
        PreviewReasonValueLabel    matlab.ui.control.Label
        PreviewStabKeyLabel        matlab.ui.control.Label
        PreviewStabValueLabel      matlab.ui.control.Label

        % Tab 3: Construction Advisory & Report Export (Tier 3)
        AdvisoryTab                matlab.ui.container.Tab
        AdvisoryTabGrid            matlab.ui.container.GridLayout
        AdvisoryBannerPanel        matlab.ui.container.Panel
        AdvisoryBannerGrid         matlab.ui.container.GridLayout
        AdvisoryHeaderLabel        matlab.ui.control.Label
        AdvisoryContextLabel       matlab.ui.control.Label
        AdvisoryDetailsPanel       matlab.ui.container.Panel
        AdvisoryDetailsGrid        matlab.ui.container.GridLayout
        AdvVerdictKeyLabel         matlab.ui.control.Label
        AdvVerdictValueLabel       matlab.ui.control.Label
        AdvReasonKeyLabel          matlab.ui.control.Label
        AdvReasonValueLabel        matlab.ui.control.Label
        AdvDrainageKeyLabel        matlab.ui.control.Label
        AdvDrainageValueLabel      matlab.ui.control.Label
        AdvSwellKeyLabel           matlab.ui.control.Label
        AdvSwellValueLabel         matlab.ui.control.Label
        AdvRollerKeyLabel          matlab.ui.control.Label
        AdvRollerValueLabel        matlab.ui.control.Label
        AdvStabilizationKeyLabel   matlab.ui.control.Label
        AdvStabilizationValueLabel matlab.ui.control.Label
        AdvStrengthKeyLabel        matlab.ui.control.Label
        AdvStrengthValueLabel      matlab.ui.control.Label
        MetadataNotesPanel         matlab.ui.container.Panel
        MetadataNotesGrid          matlab.ui.container.GridLayout
        ProjectNameLabel           matlab.ui.control.Label
        ProjectNameEditField       matlab.ui.control.EditField
        SampleIDLabel              matlab.ui.control.Label
        SampleIDEditField          matlab.ui.control.EditField
        DepthLabel                 matlab.ui.control.Label
        DepthEditField             matlab.ui.control.EditField
        TestedByLabel              matlab.ui.control.Label
        TestedByEditField          matlab.ui.control.EditField
        EngineerNotesLabel         matlab.ui.control.Label
        EngineerNotesTextArea      matlab.ui.control.TextArea
        ExportBarGrid              matlab.ui.container.GridLayout
        ExportStatusLabel          matlab.ui.control.Label
        ExportReportButton         matlab.ui.control.Button
        ScopeNoteLabel             matlab.ui.control.Label
    end

    properties (Access = private)
        ProjectRoot               char   = ''
        ActiveMode                char   = 'Lab'
        CurrentPresetName         char   = 'Sand with Silt (SP-SM)'
        CurrentPresetMeta         struct = struct()
        IsDirectAtterbergOverride logical = false
        DirectLL                  double = 34.0
        DirectPL                  double = 25.0
        DirectIsNP                logical = false
        SampleDepth_m             double = NaN
        ShowLabTrace              logical = true

        LastBatchFilePath         char   = ''
        BatchResultsTable         table  = table()
        BatchDisplayTable         table  = table()
        BatchRawSamples           struct = struct([])
        SelectedBatchRow          double = 0
        LastBoreholeProfile       struct = struct()

        LastGrad                  struct = struct()
        LastAtt                   struct = struct()
        LastUSCS                  struct = struct()
        LastAASHTO                struct = struct()
        LastAdvice                struct = struct()
        DefaultLabelColor         double = [0.88, 0.91, 0.95]
    end

    properties (Constant, Access = private)
        CUSTOM_SAMPLE_ITEM = 'Custom / Borehole Sample'
        ACCENT_BLUE        = [0.00, 0.46, 0.66]
        ACCENT_CYAN        = [0.00, 0.58, 0.78]
        SLATE_INACTIVE     = [0.22, 0.26, 0.32]
        SLATE_TEXT         = [0.88, 0.91, 0.95]
        STATUS_GREEN       = [0.09, 0.64, 0.29]
        LAMP_GREEN         = [0.18, 0.72, 0.35]
        STATUS_AMBER       = [0.95, 0.70, 0.15]
        STATUS_RED         = [0.86, 0.15, 0.15]
        LABEL_RED          = [0.95, 0.36, 0.36]
        TEXT_WHITE         = [1.00, 1.00, 1.00]
        TEXT_CHARCOAL      = [0.12, 0.14, 0.18]
    end

    % =====================================================================
    %                 PUBLIC PROGRAMMATIC API (MODES, BRIDGE & EXPORT)
    % =====================================================================
    methods (Access = public)

        function switchMode(app, modeName)
            % SWITCHMODE Switch among 'Explorer', 'Lab', and 'SitePro' tiers
            %   while preserving the single shared active sample state.
            modeStr = strtrim(char(modeName));
            switch lower(modeStr)
                case {'explorer', '1. soil explorer', 'soil explorer'}
                    app.ActiveMode = 'Explorer';
                case {'lab', '2. lab classifier', 'lab classifier'}
                    app.ActiveMode = 'Lab';
                case {'sitepro', 'site pro', '3. site pro'}
                    app.ActiveMode = 'SitePro';
                otherwise
                    error('Mode:Unknown', 'Unknown UI mode: %s', modeStr);
            end

            % Style segmented mode buttons
            app.styleModeButton(app.ExplorerModeButton, strcmp(app.ActiveMode, 'Explorer'));
            app.styleModeButton(app.LabModeButton,      strcmp(app.ActiveMode, 'Lab'));
            app.styleModeButton(app.SiteProModeButton,  strcmp(app.ActiveMode, 'SitePro'));

            isExp  = strcmp(app.ActiveMode, 'Explorer');
            isLab  = strcmp(app.ActiveMode, 'Lab');
            isSite = strcmp(app.ActiveMode, 'SitePro');

            % Hide duplicate Preset dropdown and manual Run button in Soil Explorer (recalculates live)
            app.PresetDropDownLabel.Visible = onOff(~isExp);
            app.PresetDropDown.Visible      = onOff(~isExp);
            app.PresetDropDown.Enable       = onOff(~isExp);
            app.RunButton.Visible           = onOff(~isExp);
            app.RunButton.Enable            = onOff(~isExp);

            % Header Target Project dropdown only visible/enabled in Site Pro
            if isSite
                app.TargetProjectDropDownLabel.Visible = 'on';
                app.TargetProjectDropDown.Visible      = 'on';
                app.TargetProjectDropDown.Enable       = 'on';
            else
                app.TargetProjectDropDownLabel.Visible = 'off';
                app.TargetProjectDropDown.Visible      = 'off';
                app.TargetProjectDropDown.Enable       = 'off';
            end

            % Top-level workspace toggle
            if isExp
                app.TabGroup.Visible           = 'off';
                app.ExplorerUI.RootPanel.Visible = 'on';
            else
                app.ExplorerUI.RootPanel.Visible = 'off';
                app.TabGroup.Visible           = 'on';

                if isLab
                    app.BatchCSVTab.Parent = [];
                    app.AdvisoryTab.Parent = [];
                    app.SingleSampleTab.Title = 'Lab Classifier Workbench';
                    app.TabGroup.SelectedTab  = app.SingleSampleTab;
                else
                    if isempty(app.BatchCSVTab.Parent)
                        app.BatchCSVTab.Parent = app.TabGroup;
                    end
                    if isempty(app.AdvisoryTab.Parent)
                        app.AdvisoryTab.Parent = app.TabGroup;
                    end
                    app.SingleSampleTab.Title = '1. Single-Sample Site Analyzer';
                    app.BatchCSVTab.Title     = '2. Batch Borehole Profiler';
                    app.AdvisoryTab.Title     = '3. Construction Advisory & Report Export';
                end

                % Toggle Lab vs SitePro widgets on Tab 1
                app.SuitabilityPanel.Visible  = onOff(isSite);
                app.LabActionsPanel.Visible   = onOff(isLab);
                app.Tab1DepthGrid.Visible     = onOff(isSite);
                if isSite
                    app.InputGrid.RowHeight{2} = 28;
                else
                    app.InputGrid.RowHeight{2} = 0;
                end

                app.applyLabTraceVisibility();
            end
        end

        function loadBatchCSV(app, filePath)
            % LOADBATCHCSV Process a CSV file via +io/importBatchCSV and evaluate
            %   both per-row classifications and overall stratigraphic profile.
            project = app.TargetProjectDropDown.Value;
            [summaryTbl, rawSamples] = io.importBatchCSV(filePath, project);
            displayTbl = app.buildBatchDisplayTable(summaryTbl);

            app.LastBatchFilePath        = char(filePath);
            app.BatchResultsTable        = summaryTbl;
            app.BatchDisplayTable        = displayTbl;
            app.BatchRawSamples          = rawSamples;
            app.BatchTable.Data          = displayTbl;
            app.ExportBatchButton.Enable = 'on';

            [~, fileName, fileExt] = fileparts(filePath);
            app.BatchFileLabel.Text = sprintf('Loaded: %s%s (%d samples | %s)', ...
                fileName, fileExt, height(summaryTbl), project);

            app.updateBatchSummaryStrip(summaryTbl);

            if numel(rawSamples) >= 1
                profile = core.evaluateBoreholeProfile(rawSamples, project);
                app.LastBoreholeProfile = profile;
                app.updateBoreholeProfilePanel(profile);

                if app.SelectedBatchRow < 1 || app.SelectedBatchRow > numel(rawSamples)
                    app.SelectedBatchRow = 1;
                end
                app.LoadToAnalyzerButton.Enable = 'on';
                app.updateBatchPreview(app.SelectedBatchRow);
            else
                app.SelectedBatchRow            = 0;
                app.LoadToAnalyzerButton.Enable = 'off';
                app.clearBatchPreview();
                app.clearBoreholeProfilePanel();
            end

            app.setAppStatus('ok', sprintf('Loaded %d borehole samples from %s%s (%s).', ...
                height(summaryTbl), fileName, fileExt, project));
        end

        function loadBoreholeIntoAnalyzer(app, rowIdx)
            % LOADBOREHOLEINTOANALYZER Populate shared sample state from a Batch CSV row.
            if isempty(app.BatchRawSamples) || rowIdx < 1 || rowIdx > numel(app.BatchRawSamples)
                error('BatchBridge:NoSelection', 'Select a borehole row in the batch table first.');
            end

            s = app.BatchRawSamples(rowIdx);
            app.SieveTable.Data  = app.toCellData(s.sieveTable, 3);
            app.PanEditField.Value = s.pan_g;
            app.LLTable.Data     = app.toCellData(s.llTable, 2);
            app.PLTable.Data     = app.toCellData(s.plTable, 1);

            app.IsDirectAtterbergOverride = false;
            isNP = isempty(s.llTable) || (isfield(s.att, 'isNonPlastic') && s.att.isNonPlastic && isempty(s.att.llBlows));
            app.setAtterbergControlsEnabled(~isNP);

            sampleStr = char(s.SampleID);
            app.markCustomSample(sprintf('Active Sample: %s', sampleStr), sampleStr);

            if isfield(s, 'depth_m') && isnumeric(s.depth_m) && isfinite(s.depth_m)
                app.setDepthValue(s.depth_m);
            else
                parsedD = app.parseDepthFromSampleID(sampleStr);
                if isempty(parsedD)
                    app.setDepthValue(NaN);
                else
                    app.setDepthValue(str2double(parsedD));
                end
            end

            app.runAnalysis();
            if ~strcmp(app.ActiveMode, 'Explorer')
                app.TabGroup.SelectedTab = app.SingleSampleTab;
            end
        end

        function reportData = buildReportData(app, reportMode)
            % BUILDREPORTDATA Package current results, metadata & mode ('lab' or 'site').
            if nargin < 2 || isempty(reportMode)
                if strcmp(app.ActiveMode, 'SitePro')
                    reportMode = 'site';
                else
                    reportMode = 'lab';
                end
            end
            if isempty(fieldnames(app.LastAdvice))
                app.runAnalysis();
            end

            reportData.reportMode = char(reportMode);
            reportData.grad       = app.LastGrad;
            reportData.att        = app.LastAtt;
            reportData.uscs       = app.LastUSCS;
            reportData.aash       = app.LastAASHTO;
            reportData.adv        = app.LastAdvice;

            notesVal = app.EngineerNotesTextArea.Value;
            if iscell(notesVal) || isstring(notesVal)
                notesStr = strjoin(string(notesVal), ' ');
            else
                notesStr = string(notesVal);
            end

            depthTxt = strtrim(app.DepthEditField.Value);
            if isempty(depthTxt)
                depthTxt = 'Unspecified (Shallow / Fill)';
            end

            reportData.meta = struct( ...
                'projectName', app.ProjectNameEditField.Value, ...
                'sampleID',    app.SampleIDEditField.Value, ...
                'depth',       depthTxt, ...
                'testedBy',    app.TestedByEditField.Value, ...
                'notes',       char(notesStr), ...
                'dateStr',     char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
        end

    end

    % =====================================================================
    %                      HELPER & DOMAIN LOGIC METHODS
    % =====================================================================
    methods (Access = private)

        function loadPresetData(app, presetName)
            % LOADPRESETDATA Populate shared sample state from one of the 7 presets.
            preset = io.loadPreset(presetName);
            app.CurrentPresetName = char(presetName);
            app.CurrentPresetMeta = preset;

            app.SieveTable.Data  = app.toCellData(preset.sieveTable, 3);
            app.PanEditField.Value = preset.pan_g;
            app.LLTable.Data     = app.toCellData(preset.llTable, 2);
            app.PLTable.Data     = app.toCellData(preset.plTable, 1);

            app.IsDirectAtterbergOverride = false;
            isNP = isempty(preset.llTable) && isempty(preset.plTable);
            app.setAtterbergControlsEnabled(~isNP);

            presetStr = char(presetName);
            app.PresetDropDown.Value            = presetStr;
            app.ExplorerUI.PresetDropDown.Value = presetStr;
            app.ActiveSampleLabel.Text          = sprintf('Active Sample: %s', presetStr);
            app.SampleIDEditField.Value         = presetStr;
            app.setDepthValue(NaN);
        end

        function markCustomSample(app, activeLabel, sampleIDText)
            % MARKCUSTOMSAMPLE Set both preset dropdowns to 'Custom / Borehole Sample'
            %   so UI never displays a stale preset name after user edits.
            app.PresetDropDown.Value            = app.CUSTOM_SAMPLE_ITEM;
            app.ExplorerUI.PresetDropDown.Value = app.CUSTOM_SAMPLE_ITEM;
            if nargin >= 2 && ~isempty(activeLabel)
                app.ActiveSampleLabel.Text = char(activeLabel);
            else
                app.ActiveSampleLabel.Text = 'Active Sample: Custom Modified Sample';
            end
            if nargin >= 3 && ~isempty(sampleIDText)
                app.SampleIDEditField.Value = char(sampleIDText);
            else
                app.SampleIDEditField.Value = 'Custom Sample';
            end
        end

        function setDepthValue(app, depthVal)
            % SETDEPTHVALUE Sync numeric SampleDepth_m and both Depth edit fields.
            if isempty(depthVal) || ~isnumeric(depthVal) || isnan(depthVal)
                app.SampleDepth_m = NaN;
                txt = '';
            else
                app.SampleDepth_m = double(depthVal);
                txt = sprintf('%g', app.SampleDepth_m);
            end
            app.Tab1DepthEditField.Value = txt;
            app.DepthEditField.Value     = txt;
        end

        function handleDepthEdit(app, rawTxt)
            txt = strtrim(char(rawTxt));
            if isempty(txt)
                app.setDepthValue(NaN);
            else
                val = str2double(txt);
                if isnan(val) || ~isfinite(val) || val < 0
                    error('Depth:InvalidValue', 'Sample depth (m) must be a non-negative number or blank.');
                end
                app.setDepthValue(val);
            end
            if app.hasPositiveSieveMass()
                app.runAnalysis();
            end
        end

        function tf = hasPositiveSieveMass(app)
            retained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
            tf = sum(max(0, retained), 'omitnan') + max(0, double(app.PanEditField.Value)) > 0;
        end

        function setAtterbergControlsEnabled(app, isEnabled)
            app.NonPlasticCheckBox.Value            = ~isEnabled;
            app.ExplorerUI.NonPlasticCheckBox.Value = ~isEnabled;
            state = onOff(isEnabled);
            app.LLTable.Enable           = state;
            app.PLTable.Enable           = state;
            app.AddLLRowButton.Enable    = state;
            app.RemoveLLRowButton.Enable = state;
            app.AddPLRowButton.Enable    = state;
            app.RemovePLRowButton.Enable = state;
            app.ExplorerUI.LLSlider.Enable = state;
            app.ExplorerUI.PLSlider.Enable = state;
        end

        function runAnalysis(app)
            % RUNANALYSIS Run +core solvers on shared active sample and refresh all views.
            openings = app.extractNumericCol(app.SieveTable.Data, 2, 'Opening_mm');
            retained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
            project  = app.TargetProjectDropDown.Value;

            grad = core.computeGradation(openings, retained, app.PanEditField.Value);

            if app.IsDirectAtterbergOverride
                att = core.buildDirectAtterberg(app.DirectLL, app.DirectPL, app.DirectIsNP);
            else
                llBlows = app.extractNumericCol(app.LLTable.Data, 1, 'Blows');
                llWater = app.extractNumericCol(app.LLTable.Data, 2, 'WaterContent');
                plWater = app.extractNumericCol(app.PLTable.Data, 1, 'WaterContent');
                att = core.computeAtterberg(llBlows, llWater, plWater);

                app.DirectIsNP = att.isNonPlastic && isempty(att.llBlows);
                if app.DirectIsNP
                    app.DirectLL = 0;
                    app.DirectPL = 0;
                else
                    app.DirectLL = max(0, min(100, att.LL));
                    app.DirectPL = max(0, min(60,  att.PL));
                end
            end

            uscs = core.classifyUSCS(grad, att);
            aash = core.classifyAASHTO(grad, att);
            adv  = core.evaluateSuitability(uscs, aash, grad, att, project, app.SampleDepth_m);

            app.LastGrad   = grad;
            app.LastAtt    = att;
            app.LastUSCS   = uscs;
            app.LastAASHTO = aash;
            app.LastAdvice = adv;

            app.updateKPIPanels(grad, att, uscs, aash, adv);
            app.updateLabTracePanel(uscs, aash);
            app.updateAdvisoryTab(uscs, aash, adv);
            ui.updatePlots(app.GradationAxes, app.CasagrandeAxes, grad, att, uscs);
            app.updateExplorerView(grad, att, uscs, aash);

            app.updateAtterbergBannerAndLamp(att);
        end

        function updateAtterbergBannerAndLamp(app, att)
            r2Sym = ['R' char(178)];
            if isfield(att, 'isDirectOverride') && att.isDirectOverride
                if att.isNonPlastic
                    app.AtterbergWarningLabel.Text = ...
                        'Direct Non-Plastic (NP) override active from Soil Explorer — edit trials or click "Use Blow-Count Trials".';
                    detailMsg = 'Warning: Direct Non-Plastic (NP) override active from Soil Explorer (click "Use Blow-Count Trials" to revert).';
                else
                    app.AtterbergWarningLabel.Text = sprintf( ...
                        'Direct LL/PL override active from Soil Explorer (LL=%.1f%%, PL=%.1f%%) — edit trials or click "Use Blow-Count Trials" to recalculate from lab blows.', ...
                        att.LL, att.PL);
                    detailMsg = sprintf('Warning: Direct Soil Explorer override active (LL = %.1f%%, PL = %.1f%%).', ...
                        att.LL, att.PL);
                end
                app.UseTrialsButton.Visible = 'on';
                app.AtterbergMetricsGrid.RowHeight = {20, 20, '1x', 24};
                app.setAppStatus('warning', detailMsg);
                return;
            end

            app.UseTrialsButton.Visible = 'off';
            app.AtterbergMetricsGrid.RowHeight = {20, 20, '1x', 0};

            hasLL      = ~isempty(att.llBlows);
            isInverted = hasLL && ~isnan(att.slope) && (att.slope >= 0);
            isPoorFit  = hasLL && ~isnan(att.R2)    && (att.R2 < 0.85);

            if isInverted
                warnTxt = sprintf( ...
                    'Warning: Inverted LL flow curve (slope %.2f >= 0, %s = %.2f). Water content should decrease with blows.', ...
                    att.slope, r2Sym, att.R2);
                app.AtterbergWarningLabel.Text = warnTxt;
                app.setAppStatus('warning', warnTxt);
            elseif isPoorFit
                warnTxt = sprintf( ...
                    'Warning: Low flow-curve reliability (%s = %.3f < 0.85). Verify LL trial data.', ...
                    r2Sym, att.R2);
                app.AtterbergWarningLabel.Text = warnTxt;
                app.setAppStatus('warning', warnTxt);
            else
                app.AtterbergWarningLabel.Text = '';
                uscsSym = char(app.LastUSCS.symbol);
                aashStr = char(app.LastAASHTO.fullCode);
                if att.isNonPlastic && isempty(att.llBlows)
                    okMsg = sprintf('Valid classification: %s / %s (Non-Plastic).', uscsSym, aashStr);
                elseif att.isNonPlastic
                    okMsg = sprintf('Valid classification: %s / %s (Non-Plastic, %s = %.3f).', ...
                        uscsSym, aashStr, r2Sym, att.R2);
                else
                    okMsg = sprintf('Valid classification: %s / %s (LL = %.1f%%, PI = %.1f%%, %s = %.3f).', ...
                        uscsSym, aashStr, att.LL, att.PI, r2Sym, att.R2);
                end
                app.setAppStatus('ok', okMsg);
            end
        end

        function updateKPIPanels(app, grad, att, uscs, aash, adv)
            app.USCSSymbolLabel.Text = char(uscs.symbol);
            app.USCSNameLabel.Text   = sprintf('%s (%s)', char(uscs.name), char(uscs.soilType));

            app.AASHTOLabel.Text     = aash.fullCode;
            app.AASHTODescLabel.Text = char(aash.desc);

            badgeFg = app.getBadgeFontColor(adv.rating);
            app.SuitabilityProjectLabel.Text     = upper(char(adv.targetProject));
            app.SuitabilityLabel.Text            = char(adv.rating);
            app.SuitabilityLabel.BackgroundColor = adv.badgeColor;
            app.SuitabilityLabel.FontColor       = badgeFg;
            app.SuitabilityDepthZoneLabel.Text   = char(adv.depthZone);

            app.GravelMetricLabel.Text = sprintf('%% Gravel: %.1f%%', grad.gravelPct);
            app.SandMetricLabel.Text   = sprintf('%% Sand: %.1f%%', grad.sandPct);
            app.FinesMetricLabel.Text  = sprintf('%% Fines: %.1f%%', grad.finesPct);
            app.D10MetricLabel.Text    = ['D10: ' app.formatMetric(grad.D10, ' mm', '%.2f')];
            app.D30MetricLabel.Text    = ['D30: ' app.formatMetric(grad.D30, ' mm', '%.2f')];
            app.D60MetricLabel.Text    = ['D60: ' app.formatMetric(grad.D60, ' mm', '%.2f')];
            app.CuMetricLabel.Text     = ['Cu: '  app.formatMetric(grad.Cu,  '',    '%.2f')];
            app.CcMetricLabel.Text     = ['Cc: '  app.formatMetric(grad.Cc,  '',    '%.2f')];

            r2Label  = ['R' char(178) ': '];
            isDirect = isfield(att, 'isDirectOverride') && att.isDirectOverride;
            if att.isNonPlastic && (isempty(att.llBlows) || isDirect)
                app.LLMetricLabel.Text = 'LL: NP';
                app.PLMetricLabel.Text = 'PL: NP';
                app.PIMetricLabel.Text = 'PI: NP';
                app.R2MetricLabel.Text = [r2Label 'N/A'];
            else
                app.LLMetricLabel.Text = sprintf('LL: %.1f%%', att.LL);
                app.PLMetricLabel.Text = sprintf('PL: %.1f%%', att.PL);
                app.PIMetricLabel.Text = sprintf('PI: %.1f%%', att.PI);
                if isDirect
                    app.R2MetricLabel.Text = [r2Label 'Override'];
                else
                    app.R2MetricLabel.Text = [r2Label app.formatMetric(att.R2, '', '%.4f')];
                end
            end
        end

        function updateLabTracePanel(app, uscs, aash)
            app.LabUSCSTraceTextArea.Value   = cellstr(uscs.decisionTrace);
            app.LabAASHTOTraceTextArea.Value = cellstr(aash.decisionTrace);
        end

        function applyLabTraceVisibility(app)
            isLabAndShown = strcmp(app.ActiveMode, 'Lab') && app.ShowLabTrace;
            app.LabTracePanel.Visible = onOff(isLabAndShown);
            if isLabAndShown
                app.RightGrid.RowHeight{2} = 98;
                app.ToggleLabTraceButton.Text = 'Hide Decision Trace';
            else
                app.RightGrid.RowHeight{2} = 0;
                app.ToggleLabTraceButton.Text = 'Show Decision Trace';
            end
        end

        function updateExplorerView(app, grad, att, uscs, aash)
            ex = app.ExplorerUI;
            if strcmp(ex.PresetDropDown.Value, app.CUSTOM_SAMPLE_ITEM) || isempty(fieldnames(app.CurrentPresetMeta))
                ex.SourceValueLabel.Text    = 'Custom modified soil / imported borehole sample';
                ex.FieldFeelValueLabel.Text = 'Grain-size curve or plasticity parameters were customized directly in the Explorer or Lab tables.';
                ex.CommonUseValueLabel.Text = 'Switch to "Lab Classifier" for full tables or "Site Pro" for depth-aware project engineering advice.';
            else
                m = app.CurrentPresetMeta;
                ex.SourceValueLabel.Text    = char(m.typicalSource);
                ex.FieldFeelValueLabel.Text = char(m.fieldFeel);
                ex.CommonUseValueLabel.Text = char(m.commonUse);
            end

            ui.updateCompositionBar(ex.CompositionAxes, grad);
            ex.GradSummaryLabel.Text = sprintf('D10: %s | D30: %s | D60: %s | Cu: %s | Cc: %s', ...
                app.formatMetric(grad.D10, 'mm', '%.2f'), ...
                app.formatMetric(grad.D30, 'mm', '%.2f'), ...
                app.formatMetric(grad.D60, 'mm', '%.2f'), ...
                app.formatMetric(grad.Cu,  '',   '%.2f'), ...
                app.formatMetric(grad.Cc,  '',   '%.2f'));

            ex.NonPlasticCheckBox.Value = app.DirectIsNP;
            ex.LLSlider.Value           = max(0, min(100, app.DirectLL));
            ex.PLSlider.Value           = max(0, min(60,  app.DirectPL));
            if app.DirectIsNP
                ex.LLValueLabel.Text   = 'Liquid Limit (LL): NP';
                ex.PLValueLabel.Text   = 'Plastic Limit (PL): NP';
                ex.PIReadoutLabel.Text = 'Non-Plastic (NP) — Atterberg Limits Not Applicable';
            else
                ex.LLValueLabel.Text   = sprintf('Liquid Limit (LL): %.1f%%', att.LL);
                ex.PLValueLabel.Text   = sprintf('Plastic Limit (PL): %.1f%%', att.PL);
                aLine = 0.73 * (att.LL - 20.0);
                if att.PI >= aLine
                    posTxt = sprintf('Above A-Line (PI_A = %.1f%%)', aLine);
                else
                    posTxt = sprintf('Below A-Line (PI_A = %.1f%%)', aLine);
                end
                ex.PIReadoutLabel.Text = sprintf('Plasticity Index (PI = LL - PL): %.1f%%  |  %s', att.PI, posTxt);
            end

            ex.USCSSymbolLabel.Text     = char(uscs.symbol);
            ex.USCSNameLabel.Text       = sprintf('%s (%s)', char(uscs.name), char(uscs.soilType));
            ex.AASHTOLabel.Text         = aash.fullCode;
            ex.AASHTODescLabel.Text     = char(aash.desc);
            ex.USCSTraceTextArea.Value  = cellstr(uscs.decisionTrace);
            ex.AASHTOTraceTextArea.Value = cellstr(aash.decisionTrace);

            ui.updatePlots(ex.GradationAxes, ex.CasagrandeAxes, grad, att, uscs);
        end

        function updateAdvisoryTab(app, uscs, aash, adv)
            badgeFg = app.getBadgeFontColor(adv.rating);
            app.AdvisoryHeaderLabel.Text            = sprintf('%s  -  %s', char(adv.rating), char(adv.targetProject));
            app.AdvisoryHeaderLabel.BackgroundColor = adv.badgeColor;
            app.AdvisoryHeaderLabel.FontColor       = badgeFg;

            sampleID = strtrim(app.SampleIDEditField.Value);
            if isempty(sampleID)
                sampleID = 'Unspecified Sample';
            end
            app.AdvisoryContextLabel.Text = sprintf('Sample: %s   |   USCS: %s (%s)   |   AASHTO: %s   |   %s', ...
                sampleID, char(uscs.symbol), char(uscs.name), aash.fullCode, char(adv.depthZone));

            app.AdvVerdictValueLabel.Text       = char(adv.rating);
            app.AdvReasonValueLabel.Text        = char(adv.reason);
            app.AdvDrainageValueLabel.Text      = char(adv.drainage);
            app.AdvSwellValueLabel.Text         = char(adv.swellHazard);
            app.AdvRollerValueLabel.Text        = char(adv.groundImprovement);
            app.AdvStabilizationValueLabel.Text = char(adv.stabilization);
            app.AdvStrengthValueLabel.Text      = char(adv.strengthEst);
            app.ScopeNoteLabel.Text             = char(adv.scopeNote);
        end

        function updateBatchSummaryStrip(app, summaryTbl)
            ratings = string(summaryTbl.Suitability);
            nSuit   = sum(contains(ratings, 'SUITABLE') & ~contains(ratings, 'UNSUITABLE'));
            nCaut   = sum(contains(ratings, 'CAUTION'));
            nUnsuit = sum(contains(ratings, 'UNSUITABLE'));

            app.BatchStatusLabel.Text          = sprintf('Batch summary (%d samples):', height(summaryTbl));
            app.BatchSuitableCountLabel.Text   = sprintf('%d Suitable',   nSuit);
            app.BatchCautionCountLabel.Text    = sprintf('%d Caution',    nCaut);
            app.BatchUnsuitableCountLabel.Text = sprintf('%d Unsuitable', nUnsuit);
        end

        function updateBoreholeProfilePanel(app, profile)
            fg = app.getBadgeFontColor(profile.rating);
            app.ProfileRatingLabel.Text            = char(profile.rating);
            app.ProfileRatingLabel.BackgroundColor = profile.badgeColor;
            app.ProfileRatingLabel.FontColor       = fg;
            app.ProfileHeadlineLabel.Text          = char(profile.headline);
            app.ProfileGoverningLabel.Text         = char(profile.governingStratum);
            app.ProfileRationaleLabel.Text         = char(profile.rationale);
            app.ProfileRecsTextArea.Value          = cellstr(profile.recommendations);
        end

        function clearBoreholeProfilePanel(app)
            app.ProfileRatingLabel.Text            = '--';
            app.ProfileRatingLabel.BackgroundColor = app.SLATE_INACTIVE;
            app.ProfileRatingLabel.FontColor       = app.TEXT_WHITE;
            app.ProfileHeadlineLabel.Text          = 'Import a borehole CSV to evaluate full profile.';
            app.ProfileGoverningLabel.Text         = '--';
            app.ProfileRationaleLabel.Text         = '--';
            app.ProfileRecsTextArea.Value          = {''};
        end

        function updateBatchPreview(app, rowIdx)
            if isempty(app.BatchRawSamples) || rowIdx < 1 || rowIdx > numel(app.BatchRawSamples)
                app.clearBatchPreview();
                return;
            end
            s = app.BatchRawSamples(rowIdx);
            app.PreviewSampleValueLabel.Text = sprintf('%s   |   USCS: %s   |   AASHTO: %s   |   %s', ...
                char(s.SampleID), char(s.uscs.symbol), s.aash.fullCode, char(s.adv.rating));
            app.PreviewReasonValueLabel.Text = char(s.adv.reason);
            app.PreviewStabValueLabel.Text   = char(s.adv.stabilization);
        end

        function clearBatchPreview(app)
            app.PreviewSampleValueLabel.Text = '--';
            app.PreviewReasonValueLabel.Text = '--';
            app.PreviewStabValueLabel.Text   = '--';
        end

        function handleExplorerPlasticityChange(app, sourceType, newVal)
            if strcmp(sourceType, 'LL')
                app.DirectLL = max(0, min(100, double(newVal)));
                if app.DirectPL > app.DirectLL
                    app.DirectPL = min(60, app.DirectLL);
                end
            else
                app.DirectPL = max(0, min(60, double(newVal)));
                if app.DirectPL > app.DirectLL
                    app.DirectPL = min(60, app.DirectLL);
                    app.ExplorerUI.PLSlider.Value = app.DirectPL;
                end
            end

            app.DirectIsNP = false;
            app.IsDirectAtterbergOverride = true;
            app.setAtterbergControlsEnabled(true);
            app.markCustomSample('Active Sample: Custom Explorer Plasticity', 'Explorer Slider Override');
            app.runAnalysis();
        end

        function styleModeButton(app, btn, isActive)
            if isActive
                btn.BackgroundColor = app.ACCENT_BLUE;
                btn.FontColor       = app.TEXT_WHITE;
                btn.FontWeight      = 'bold';
            else
                btn.BackgroundColor = app.SLATE_INACTIVE;
                btn.FontColor       = app.SLATE_TEXT;
                btn.FontWeight      = 'normal';
            end
        end

        function setAppStatus(app, level, detailMsg)
            % SETAPPSTATUS Centralize status lamp color, text label, multi-line
            %   tooltip legend, and persistent global bottom status bar message.
            if nargin < 3
                detailMsg = '';
            end
            msgStr = regexprep(strtrim(char(detailMsg)), '\s+', ' ');

            switch lower(strtrim(char(level)))
                case {'ok', 'valid', 'green'}
                    lampColor  = app.LAMP_GREEN;
                    labelText  = 'Valid';
                    labelColor = app.LAMP_GREEN;
                    barColor   = app.DefaultLabelColor;
                    barWeight  = 'normal';
                    if isempty(msgStr)
                        msgStr = 'Ready. All lab inputs and flow-curve checks passed.';
                    end
                case {'warning', 'warn', 'amber'}
                    lampColor  = app.STATUS_AMBER;
                    labelText  = 'Warning';
                    labelColor = app.STATUS_AMBER;
                    barColor   = app.STATUS_AMBER;
                    barWeight  = 'bold';
                    if isempty(msgStr)
                        msgStr = 'Warning: Review active Soil Explorer override or LL flow-curve quality.';
                    end
                case {'error', 'err', 'red'}
                    lampColor  = app.STATUS_RED;
                    labelText  = 'Input Error';
                    labelColor = app.LABEL_RED;
                    barColor   = app.LABEL_RED;
                    barWeight  = 'bold';
                    if isempty(msgStr)
                        msgStr = 'Input Error: Verify input values and try again.';
                    end
                otherwise
                    lampColor  = app.LAMP_GREEN;
                    labelText  = 'Valid';
                    labelColor = app.LAMP_GREEN;
                    barColor   = app.DefaultLabelColor;
                    barWeight  = 'normal';
                    if isempty(msgStr)
                        msgStr = 'Ready.';
                    end
            end

            r2Sym = ['R' char(178)];
            tooltipText = sprintf([ ...
                '%s\n\n' ...
                'Green (Valid): All lab inputs and flow-curve checks passed.\n' ...
                'Amber (Warning / Override): Direct Soil Explorer override active or LL flow-curve slope/%s warning.\n' ...
                'Red (Input Error): Validation or file I/O error; inspect status message.'], ...
                msgStr, r2Sym);

            if ~isempty(app.StatusLamp) && isvalid(app.StatusLamp)
                app.StatusLamp.Color   = lampColor;
                app.StatusLamp.Tooltip = tooltipText;
            end
            if ~isempty(app.StatusTextLabel) && isvalid(app.StatusTextLabel)
                app.StatusTextLabel.Text      = labelText;
                app.StatusTextLabel.FontColor = labelColor;
                app.StatusTextLabel.Tooltip   = tooltipText;
            end
            if ~isempty(app.GlobalStatusLabel) && isvalid(app.GlobalStatusLabel)
                app.GlobalStatusLabel.Text       = msgStr;
                app.GlobalStatusLabel.FontColor  = barColor;
                app.GlobalStatusLabel.FontWeight = barWeight;
                app.GlobalStatusLabel.Tooltip    = msgStr;
            end
        end

        function handleError(app, ME)
            app.setAppStatus('error', sprintf('Input Error: %s', ME.message));
            uialert(app.UIFigure, ME.message, 'Input Validation Error');
        end

        function restoreFigureFocus(app)
            if isvalid(app.UIFigure) && strcmp(app.UIFigure.Visible, 'on')
                figure(app.UIFigure);
            end
        end

    end

    methods (Static, Access = private)

        function str = formatMetric(val, unitStr, fmt)
            if isempty(val) || isnan(val)
                str = 'N/A';
            else
                str = sprintf([fmt '%s'], val, unitStr);
            end
        end

        function fg = getBadgeFontColor(rating)
            if contains(upper(char(rating)), 'CAUTION')
                fg = [0.12, 0.14, 0.18];
            else
                fg = [1.00, 1.00, 1.00];
            end
        end

        function depthStr = parseDepthFromSampleID(sampleID)
            tok = regexp(char(sampleID), '(?:^|[_\-\s])(\d+(?:\.\d+)?)\s*m(?=$|[^A-Za-z0-9])', 'tokens', 'once');
            if isempty(tok)
                depthStr = '';
            else
                depthStr = tok{1};
            end
        end

        function dispTbl = buildBatchDisplayTable(summaryTbl)
            n = height(summaryTbl);
            LL_pct = strings(n, 1);
            PI_pct = strings(n, 1);
            for i = 1:n
                if isnan(summaryTbl.LL_pct(i))
                    LL_pct(i) = "NP";
                else
                    LL_pct(i) = string(sprintf('%.2f', summaryTbl.LL_pct(i)));
                end
                if isnan(summaryTbl.PI_pct(i))
                    PI_pct(i) = "NP";
                else
                    PI_pct(i) = string(sprintf('%.2f', summaryTbl.PI_pct(i)));
                end
            end

            dispTbl = table( ...
                summaryTbl.SampleID, summaryTbl.USCS, summaryTbl.SoilName, ...
                summaryTbl.AASHTO, LL_pct, PI_pct, ...
                summaryTbl.Suitability, summaryTbl.Roller, ...
                'VariableNames', summaryTbl.Properties.VariableNames);
        end

        function c = toCellData(tbl, nCols)
            if iscell(tbl)
                c = tbl;
            elseif isempty(tbl) || (istable(tbl) && height(tbl) == 0)
                c = cell(0, nCols);
            elseif istable(tbl)
                c = table2cell(tbl);
            else
                c = num2cell(tbl);
            end
        end

        function vec = extractNumericCol(data, colIdx, colName)
            if isempty(data)
                vec = zeros(0, 1);
            elseif istable(data)
                vec = double(data.(colName)(:));
            elseif iscell(data)
                nRows = size(data, 1);
                vec   = nan(nRows, 1);
                for k = 1:nRows
                    val = data{k, colIdx};
                    if isnumeric(val) && ~isempty(val)
                        vec(k) = double(val(1));
                    elseif (ischar(val) || isstring(val)) && ~isempty(strtrim(char(val)))
                        vec(k) = str2double(strtrim(char(val)));
                    end
                end
            elseif isnumeric(data)
                vec = double(data(:, colIdx));
            else
                vec = zeros(0, 1);
            end
        end

        function data = appendBlankRow(data, nCols)
            if istable(data)
                varNames = data.Properties.VariableNames;
                nanCols  = repmat({NaN}, 1, numel(varNames));
                newRow   = table(nanCols{:}, 'VariableNames', varNames);
                if isempty(data) || height(data) == 0
                    data = newRow;
                else
                    data = [data; newRow];
                end
            else
                newRow = cell(1, nCols);
                if isempty(data) || size(data, 1) == 0
                    data = newRow;
                else
                    data = [data; newRow];
                end
            end
        end

        function tf = hasEventField(evt, fieldName)
            tf = ~isempty(evt) && ((isstruct(evt) && isfield(evt, fieldName)) || (isobject(evt) && isprop(evt, fieldName)));
        end

        function data = trimLastRow(data)
            if istable(data)
                if ~isempty(data) && height(data) > 0
                    data(end, :) = [];
                end
            elseif ~isempty(data) && size(data, 1) > 0
                data(end, :) = [];
            end
        end

    end

    % =====================================================================
    %                       CALLBACKS (ALL ERROR-TRAPPED)
    % =====================================================================
    methods (Access = private)

        function startupFcn(app)
            try
                app.ProjectRoot = fileparts(mfilename('fullpath'));
                app.loadPresetData('Sand with Silt (SP-SM)');
                app.switchMode('Lab');
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function ExplorerModeButtonPushed(app, ~)
            try
                app.switchMode('Explorer');
            catch ME
                app.handleError(ME);
            end
        end

        function LabModeButtonPushed(app, ~)
            try
                app.switchMode('Lab');
            catch ME
                app.handleError(ME);
            end
        end

        function SiteProModeButtonPushed(app, ~)
            try
                app.switchMode('SitePro');
            catch ME
                app.handleError(ME);
            end
        end

        function PresetDropDownValueChanged(app, event)
            try
                selectedVal = app.PresetDropDown.Value;
                if nargin >= 2 && app.hasEventField(event, 'Source') && event.Source == app.ExplorerUI.PresetDropDown
                    selectedVal = app.ExplorerUI.PresetDropDown.Value;
                end

                if strcmp(selectedVal, app.CUSTOM_SAMPLE_ITEM)
                    app.PresetDropDown.Value            = app.CUSTOM_SAMPLE_ITEM;
                    app.ExplorerUI.PresetDropDown.Value = app.CUSTOM_SAMPLE_ITEM;
                    return;
                end

                app.loadPresetData(selectedVal);
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function TargetProjectDropDownValueChanged(app, ~)
            try
                if ~isempty(app.LastBatchFilePath) && isfile(app.LastBatchFilePath)
                    app.loadBatchCSV(app.LastBatchFilePath);
                end
                if app.hasPositiveSieveMass()
                    app.runAnalysis();
                end
            catch ME
                app.handleError(ME);
            end
        end

        function RunButtonPushed(app, ~)
            try
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function SieveTableCellEdit(app, ~)
            try
                app.markCustomSample();
            catch ME
                app.handleError(ME);
            end
        end

        function PanEditFieldValueChanged(app, ~)
            try
                app.markCustomSample();
            catch ME
                app.handleError(ME);
            end
        end

        function AtterbergTableCellEdit(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                app.markCustomSample();
            catch ME
                app.handleError(ME);
            end
        end

        function Tab1DepthEditFieldValueChanged(app, ~)
            try
                app.handleDepthEdit(app.Tab1DepthEditField.Value);
            catch ME
                app.handleError(ME);
            end
        end

        function DepthEditFieldValueChanged(app, ~)
            try
                app.handleDepthEdit(app.DepthEditField.Value);
            catch ME
                app.handleError(ME);
            end
        end

        function NonPlasticCheckBoxValueChanged(app, event)
            try
                isNP = app.NonPlasticCheckBox.Value;
                fromExplorer = (nargin >= 2 && app.hasEventField(event, 'Source') && event.Source == app.ExplorerUI.NonPlasticCheckBox);
                if fromExplorer
                    isNP = app.ExplorerUI.NonPlasticCheckBox.Value;
                end

                app.markCustomSample();

                if fromExplorer || app.IsDirectAtterbergOverride
                    app.DirectIsNP = isNP;
                    app.IsDirectAtterbergOverride = true;
                    app.setAtterbergControlsEnabled(~isNP);
                    if app.hasPositiveSieveMass()
                        app.runAnalysis();
                    end
                    return;
                end

                if isNP
                    app.LLTable.Data = cell(0, 2);
                    app.PLTable.Data = cell(0, 1);
                    app.setAtterbergControlsEnabled(false);

                    if app.hasPositiveSieveMass()
                        app.runAnalysis();
                    end
                else
                    app.setAtterbergControlsEnabled(true);
                    if size(app.LLTable.Data, 1) == 0
                        app.LLTable.Data = cell(3, 2);
                    end
                    if size(app.PLTable.Data, 1) == 0
                        app.PLTable.Data = cell(2, 1);
                    end
                end
            catch ME
                app.handleError(ME);
            end
        end

        function ExplorerLLSliderCallback(app, event)
            try
                if nargin >= 2 && app.hasEventField(event, 'Value')
                    val = event.Value;
                else
                    val = app.ExplorerUI.LLSlider.Value;
                end
                app.handleExplorerPlasticityChange('LL', val);
            catch ME
                app.handleError(ME);
            end
        end

        function ExplorerPLSliderCallback(app, event)
            try
                if nargin >= 2 && app.hasEventField(event, 'Value')
                    val = event.Value;
                else
                    val = app.ExplorerUI.PLSlider.Value;
                end
                app.handleExplorerPlasticityChange('PL', val);
            catch ME
                app.handleError(ME);
            end
        end

        function ExplorerResetPlasticityPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                if ~isempty(app.CurrentPresetName) && ~strcmp(app.CurrentPresetName, app.CUSTOM_SAMPLE_ITEM)
                    p = io.loadPreset(app.CurrentPresetName);
                    app.LLTable.Data = app.toCellData(p.llTable, 2);
                    app.PLTable.Data = app.toCellData(p.plTable, 1);
                    isNP = isempty(p.llTable) && isempty(p.plTable);
                    app.setAtterbergControlsEnabled(~isNP);

                    % Restore preset label if sieve data still matches the preset
                    curRetained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
                    if numel(curRetained) == height(p.sieveTable) && ...
                            max(abs(curRetained - p.sieveTable.Retained_g)) < 1e-6 && ...
                            abs(app.PanEditField.Value - p.pan_g) < 1e-6
                        app.PresetDropDown.Value            = app.CurrentPresetName;
                        app.ExplorerUI.PresetDropDown.Value = app.CurrentPresetName;
                        app.ActiveSampleLabel.Text          = sprintf('Active Sample: %s', app.CurrentPresetName);
                        app.SampleIDEditField.Value         = app.CurrentPresetName;
                    end
                end
                if app.hasPositiveSieveMass()
                    app.runAnalysis();
                end
            catch ME
                app.handleError(ME);
            end
        end

        function UseTrialsButtonPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                if isempty(app.LLTable.Data) || size(app.LLTable.Data, 1) == 0
                    app.setAtterbergControlsEnabled(false);
                else
                    app.setAtterbergControlsEnabled(true);
                end
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function ToggleLabTraceButtonPushed(app, ~)
            try
                app.ShowLabTrace = ~app.ShowLabTrace;
                app.applyLabTraceVisibility();
            catch ME
                app.handleError(ME);
            end
        end

        function ClearInputsButtonPushed(app, ~)
            try
                sieveData = app.SieveTable.Data;
                if istable(sieveData)
                    sieveData.Retained_g(:) = 0;
                elseif iscell(sieveData) && size(sieveData, 2) >= 3
                    sieveData(:, 3) = {0};
                end
                app.SieveTable.Data  = sieveData;
                app.PanEditField.Value = 0;

                app.IsDirectAtterbergOverride = false;
                app.setAtterbergControlsEnabled(true);
                app.LLTable.Data = cell(3, 2);
                app.PLTable.Data = cell(2, 1);

                app.markCustomSample('Active Sample: Custom Manual Entry', 'Custom Sample');
                app.setDepthValue(NaN);
                app.UseTrialsButton.Visible    = 'off';
                app.AtterbergWarningLabel.Text = '';
                app.setAppStatus('ok', 'Inputs cleared. Enter sieve weights and Atterberg trials, then click Run Classification.');
            catch ME
                app.handleError(ME);
            end
        end

        function AddLLRowButtonPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                app.markCustomSample();
                app.LLTable.Data = app.appendBlankRow(app.LLTable.Data, 2);
            catch ME
                app.handleError(ME);
            end
        end

        function RemoveLLRowButtonPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                app.markCustomSample();
                app.LLTable.Data = app.trimLastRow(app.LLTable.Data);
            catch ME
                app.handleError(ME);
            end
        end

        function AddPLRowButtonPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                app.markCustomSample();
                app.PLTable.Data = app.appendBlankRow(app.PLTable.Data, 1);
            catch ME
                app.handleError(ME);
            end
        end

        function RemovePLRowButtonPushed(app, ~)
            try
                app.IsDirectAtterbergOverride = false;
                app.markCustomSample();
                app.PLTable.Data = app.trimLastRow(app.PLTable.Data);
            catch ME
                app.handleError(ME);
            end
        end

        function ImportCSVButtonPushed(app, ~)
            try
                defaultCsv = fullfile(app.ProjectRoot, 'data', 'sample_borehole_batch.csv');
                if ~isfile(defaultCsv)
                    defaultCsv = fullfile(app.ProjectRoot, '*.csv');
                end

                [fileName, folderPath] = uigetfile( ...
                    {'*.csv', 'CSV Files (*.csv)'}, ...
                    'Select Batch Soil CSV File', ...
                    defaultCsv);
                app.restoreFigureFocus();

                if isequal(fileName, 0)
                    return;
                end

                app.loadBatchCSV(fullfile(folderPath, fileName));
            catch ME
                app.handleError(ME);
            end
        end

        function DownloadTemplateButtonPushed(app, ~)
            try
                defaultPath = fullfile(app.ProjectRoot, 'soil_batch_template.csv');
                [fileName, folderPath] = uiputfile( ...
                    {'*.csv', 'CSV Template (*.csv)'}, ...
                    'Save Soil Batch CSV Template', ...
                    defaultPath);
                app.restoreFigureFocus();

                if isequal(fileName, 0)
                    return;
                end

                outPath = fullfile(folderPath, fileName);
                fid = fopen(outPath, 'w');
                if fid < 0
                    error('TemplateExport:FileOpenFailed', 'Unable to open template output file for writing.');
                end
                fileGuard = onCleanup(@() fclose(fid)); %#ok<NASGU>

                fprintf(fid, 'SampleID,S_75,S_63,S_50,S_37_5,S_25,S_19,S_12_5,S_9_5,S_4_75,S_2_36,S_2_0,S_1_18,S_0_6,S_0_425,S_0_355,S_0_25,S_0_15,S_0_075,Pan_g,LL_N1,LL_W1,LL_N2,LL_W2,LL_N3,LL_W3,PL_W1,PL_W2\n');
                fprintf(fid, 'BH-01_1.5m,0,0,0,5,15,30,40,80,100,0,120,220,0,20,10,0,0,81,79,13,36.80,19,34.90,26,33.60,25.21,24.87\n');

                app.BatchStatusLabel.Text = sprintf('CSV template saved to: %s', outPath);
                app.setAppStatus('ok', sprintf('Batch CSV template saved to %s.', outPath));
                uialert(app.UIFigure, sprintf('Batch CSV template saved to:\n%s', outPath), ...
                    'Template Saved', 'Icon', 'success');
            catch ME
                app.handleError(ME);
            end
        end

        function CSVHelpButtonPushed(app, ~)
            try
                msg = sprintf([ ...
                    'Required CSV Column Order (28 columns + optional Depth_m):\n' ...
                    '1. SampleID  (e.g., BH-01_1.5m; depth parsed automatically)\n' ...
                    '2-19. Sieve weights retained in grams (g):\n' ...
                    '   S_75, S_63, S_50, S_37_5, S_25, S_19, S_12_5, S_9_5,\n' ...
                    '   S_4_75, S_2_36, S_2_0, S_1_18, S_0_6, S_0_425, S_0_355,\n' ...
                    '   S_0_25, S_0_15, S_0_075\n' ...
                    '20. Pan_g  (bottom pan weight in grams)\n' ...
                    '21-26. Liquid Limit trials (blow count N and water content %%):\n' ...
                    '   LL_N1, LL_W1, LL_N2, LL_W2, LL_N3, LL_W3\n' ...
                    '27-28. Plastic Limit trials (water content %%):\n' ...
                    '   PL_W1, PL_W2\n\n' ...
                    'Non-Plastic (NP) Soils:\n' ...
                    'Leave LL_N1..PL_W2 cells blank or enter 0 for all Atterberg columns.\n\n' ...
                    'Use "Download CSV Template" to generate a ready-to-edit sample file.']);
                uialert(app.UIFigure, msg, 'Batch CSV Format Guide', 'Icon', 'info');
            catch ME
                app.handleError(ME);
            end
        end

        function BatchTableCellSelection(app, event)
            try
                if isempty(event) || isempty(event.Indices) || isempty(app.BatchRawSamples)
                    return;
                end

                dispRow = event.Indices(1, 1);
                tblData = app.BatchTable.DisplayData;
                if isempty(tblData) || dispRow > height(tblData)
                    tblData = app.BatchTable.Data;
                end
                if isempty(tblData) || dispRow < 1 || dispRow > height(tblData)
                    return;
                end

                selectedID = string(tblData.SampleID(dispRow));
                allIDs     = string({app.BatchRawSamples.SampleID});
                matchIdx   = find(allIDs == selectedID, 1, 'first');
                if isempty(matchIdx)
                    matchIdx = min(dispRow, numel(app.BatchRawSamples));
                end

                app.SelectedBatchRow            = matchIdx;
                app.LoadToAnalyzerButton.Enable = 'on';
                app.updateBatchPreview(matchIdx);
            catch ME
                app.handleError(ME);
            end
        end

        function LoadToAnalyzerButtonPushed(app, ~)
            try
                app.loadBoreholeIntoAnalyzer(app.SelectedBatchRow);
            catch ME
                app.handleError(ME);
            end
        end

        function ExportBatchButtonPushed(app, ~)
            try
                if isempty(app.BatchDisplayTable) || height(app.BatchDisplayTable) == 0
                    error('BatchExport:NoData', 'Import a batch CSV file before exporting results.');
                end

                defaultOut = fullfile(app.ProjectRoot, 'BatchClassificationResults.csv');
                [fileName, folderPath] = uiputfile( ...
                    {'*.csv', 'CSV Files (*.csv)'}, ...
                    'Export Batch Classification Results', ...
                    defaultOut);
                app.restoreFigureFocus();

                if isequal(fileName, 0)
                    return;
                end

                outPath = fullfile(folderPath, fileName);
                writetable(app.BatchDisplayTable, outPath);
                app.BatchStatusLabel.Text = sprintf('Batch results exported to: %s', outPath);
                app.setAppStatus('ok', sprintf('Batch results exported to %s.', outPath));
                uialert(app.UIFigure, sprintf('Batch results saved to:\n%s', outPath), ...
                    'Batch Export Complete', 'Icon', 'success');
            catch ME
                app.handleError(ME);
            end
        end

        function ExportLabSheetButtonPushed(app, ~)
            try
                app.exportReportDialog('lab', 'SoilClassificationLabSheet.pdf');
            catch ME
                app.handleError(ME);
            end
        end

        function ExportReportButtonPushed(app, ~)
            try
                app.exportReportDialog('site', 'SoilClassificationReport.pdf');
            catch ME
                app.handleError(ME);
            end
        end

        function exportReportDialog(app, reportMode, defaultFileName)
            defaultOut = fullfile(app.ProjectRoot, defaultFileName);
            [fileName, folderPath] = uiputfile( ...
                {'*.pdf', 'PDF Report (*.pdf)'; '*.png', 'PNG Image (*.png)'}, ...
                'Export Classification Report', ...
                defaultOut);
            app.restoreFigureFocus();

            if isequal(fileName, 0)
                return;
            end

            outPath = fullfile(folderPath, fileName);
            reportData = app.buildReportData(reportMode);
            io.exportLabReport(reportData, outPath);
            app.ExportStatusLabel.Text = sprintf('Last exported report: %s', outPath);
            app.setAppStatus('ok', sprintf('Exported %s report to %s.', upper(char(reportMode)), outPath));
            uialert(app.UIFigure, sprintf('Report exported to:\n%s', outPath), ...
                'Report Export Complete', 'Icon', 'success');
        end

    end

    % =====================================================================
    %                  COMPONENT INITIALIZATION & LAYOUT
    % =====================================================================
    methods (Access = private)

        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [60, 50, 1400, 880];
            app.UIFigure.Name = 'SoilClassifierApp - Geotechnical Soil Classification & Decision Support';
            app.UIFigure.AutoResizeChildren = 'off';

            app.MainGrid = uigridlayout(app.UIFigure, [3, 1]);
            app.MainGrid.RowHeight   = {90, '1x', 26};
            app.MainGrid.ColumnWidth = {'1x'};
            app.MainGrid.Padding     = [10, 10, 10, 10];
            app.MainGrid.RowSpacing  = 6;

            presetItems = [io.getPresetCatalog(); {app.CUSTOM_SAMPLE_ITEM}];

            app.createHeaderBar(presetItems);

            % Tier 1: Soil Explorer Panel (stacked in Row 2, Col 1)
            explorerCb = struct( ...
                'PresetChanged',   createCallbackFcn(app, @PresetDropDownValueChanged, true), ...
                'NPChanged',       createCallbackFcn(app, @NonPlasticCheckBoxValueChanged, true), ...
                'LLChanging',      createCallbackFcn(app, @ExplorerLLSliderCallback, true), ...
                'LLChanged',       createCallbackFcn(app, @ExplorerLLSliderCallback, true), ...
                'PLChanging',      createCallbackFcn(app, @ExplorerPLSliderCallback, true), ...
                'PLChanged',       createCallbackFcn(app, @ExplorerPLSliderCallback, true), ...
                'ResetPlasticity', createCallbackFcn(app, @ExplorerResetPlasticityPushed, true));
            app.ExplorerUI = ui.buildExplorerPanel(app.MainGrid, presetItems, explorerCb);

            % Tiers 2 & 3: Workbench TabGroup (stacked in Row 2, Col 1)
            app.TabGroup = uitabgroup(app.MainGrid);
            app.TabGroup.Layout.Row    = 2;
            app.TabGroup.Layout.Column = 1;

            app.createSingleSampleTab();
            app.createBatchCSVTab();
            app.createAdvisoryTab();
            app.createGlobalStatusBar();
            app.setAppStatus('ok', 'Ready.');

            app.UIFigure.Visible = 'on';
        end

        function createHeaderBar(app, presetItems)
            app.HeaderPanel = uipanel(app.MainGrid);
            app.HeaderPanel.Layout.Row    = 1;
            app.HeaderPanel.Layout.Column = 1;

            app.HeaderGrid = uigridlayout(app.HeaderPanel, [2, 5]);
            app.HeaderGrid.RowHeight     = {30, 42};
            app.HeaderGrid.ColumnWidth   = {'1.35x', 220, 225, 200, 82};
            app.HeaderGrid.Padding       = [12, 6, 12, 6];
            app.HeaderGrid.ColumnSpacing = 10;
            app.HeaderGrid.RowSpacing    = 4;

            app.TitleLabel = uilabel(app.HeaderGrid);
            app.TitleLabel.Text          = 'Geotechnical Soil Classification & Decision Support System';
            app.TitleLabel.FontSize      = 15;
            app.TitleLabel.FontWeight    = 'bold';
            app.TitleLabel.Layout.Row    = 1;
            app.TitleLabel.Layout.Column = 1;

            app.SubtitleLabel = uilabel(app.HeaderGrid);
            app.SubtitleLabel.Text          = 'ASTM D2487 (USCS)  |  AASHTO M 145  |  3-Tier Progressive Workbench';
            app.SubtitleLabel.FontSize      = 11;
            app.SubtitleLabel.Layout.Row    = 2;
            app.SubtitleLabel.Layout.Column = 1;

            % Segmented 3-Tier Mode Switcher
            app.ModeSwitcherGrid = uigridlayout(app.HeaderGrid, [1, 3]);
            app.ModeSwitcherGrid.ColumnWidth   = {'1x', '1x', '1x'};
            app.ModeSwitcherGrid.RowHeight     = {'1x'};
            app.ModeSwitcherGrid.Padding       = [0, 0, 0, 0];
            app.ModeSwitcherGrid.ColumnSpacing = 6;
            app.ModeSwitcherGrid.Layout.Row    = 1;
            app.ModeSwitcherGrid.Layout.Column = [2, 4];

            app.ExplorerModeButton = uibutton(app.ModeSwitcherGrid, 'push');
            app.ExplorerModeButton.Text            = '1. Soil Explorer';
            app.ExplorerModeButton.FontSize        = 11;
            app.ExplorerModeButton.ButtonPushedFcn = createCallbackFcn(app, @ExplorerModeButtonPushed, true);
            app.ExplorerModeButton.Layout.Row      = 1;
            app.ExplorerModeButton.Layout.Column   = 1;

            app.LabModeButton = uibutton(app.ModeSwitcherGrid, 'push');
            app.LabModeButton.Text            = '2. Lab Classifier';
            app.LabModeButton.FontSize        = 11;
            app.LabModeButton.ButtonPushedFcn = createCallbackFcn(app, @LabModeButtonPushed, true);
            app.LabModeButton.Layout.Row      = 1;
            app.LabModeButton.Layout.Column   = 2;

            app.SiteProModeButton = uibutton(app.ModeSwitcherGrid, 'push');
            app.SiteProModeButton.Text            = '3. Site Pro';
            app.SiteProModeButton.FontSize        = 11;
            app.SiteProModeButton.ButtonPushedFcn = createCallbackFcn(app, @SiteProModeButtonPushed, true);
            app.SiteProModeButton.Layout.Row      = 1;
            app.SiteProModeButton.Layout.Column   = 3;

            % Preset Dropdown (7 presets + Custom / Borehole Sample)
            app.PresetControlGrid = uigridlayout(app.HeaderGrid, [2, 1]);
            app.PresetControlGrid.RowHeight   = {14, '1x'};
            app.PresetControlGrid.Padding     = [0, 0, 0, 0];
            app.PresetControlGrid.RowSpacing  = 2;
            app.PresetControlGrid.Layout.Row  = 2;
            app.PresetControlGrid.Layout.Column = 2;

            app.PresetDropDownLabel = uilabel(app.PresetControlGrid);
            app.PresetDropDownLabel.Text       = 'Soil Preset';
            app.PresetDropDownLabel.FontWeight = 'bold';
            app.PresetDropDownLabel.FontSize   = 10;
            app.PresetDropDownLabel.Layout.Row = 1;

            app.PresetDropDown = uidropdown(app.PresetControlGrid);
            app.PresetDropDown.Items           = presetItems;
            app.PresetDropDown.Value           = presetItems{1};
            app.PresetDropDown.ValueChangedFcn = createCallbackFcn(app, @PresetDropDownValueChanged, true);
            app.PresetDropDown.Layout.Row      = 2;

            % Target Construction Project Dropdown (Site Pro only)
            app.ProjectControlGrid = uigridlayout(app.HeaderGrid, [2, 1]);
            app.ProjectControlGrid.RowHeight   = {14, '1x'};
            app.ProjectControlGrid.Padding     = [0, 0, 0, 0];
            app.ProjectControlGrid.RowSpacing  = 2;
            app.ProjectControlGrid.Layout.Row  = 2;
            app.ProjectControlGrid.Layout.Column = 3;

            app.TargetProjectDropDownLabel = uilabel(app.ProjectControlGrid);
            app.TargetProjectDropDownLabel.Text       = 'Target Construction Project';
            app.TargetProjectDropDownLabel.FontWeight = 'bold';
            app.TargetProjectDropDownLabel.FontSize   = 10;
            app.TargetProjectDropDownLabel.Layout.Row = 1;

            app.TargetProjectDropDown = uidropdown(app.ProjectControlGrid);
            app.TargetProjectDropDown.Items           = { ...
                'Highway Subgrade', ...
                'Shallow Building Foundation', ...
                'Retaining Wall Backfill', ...
                'Earth Dam / Pond Liner'};
            app.TargetProjectDropDown.Value           = 'Highway Subgrade';
            app.TargetProjectDropDown.ValueChangedFcn = createCallbackFcn(app, @TargetProjectDropDownValueChanged, true);
            app.TargetProjectDropDown.Layout.Row      = 2;

            app.RunButton = uibutton(app.HeaderGrid, 'push');
            app.RunButton.Text            = 'Run Classification & Advice';
            app.RunButton.FontWeight      = 'bold';
            app.RunButton.FontSize        = 12;
            app.RunButton.BackgroundColor = app.ACCENT_BLUE;
            app.RunButton.FontColor       = app.TEXT_WHITE;
            app.RunButton.ButtonPushedFcn = createCallbackFcn(app, @RunButtonPushed, true);
            app.RunButton.Layout.Row      = 2;
            app.RunButton.Layout.Column   = 4;

            app.StatusGrid = uigridlayout(app.HeaderGrid, [2, 1]);
            app.StatusGrid.RowHeight     = {18, '1x'};
            app.StatusGrid.Padding       = [0, 0, 0, 0];
            app.StatusGrid.RowSpacing    = 2;
            app.StatusGrid.Layout.Row    = [1, 2];
            app.StatusGrid.Layout.Column = 5;

            app.StatusTextLabel = uilabel(app.StatusGrid);
            app.StatusTextLabel.Text                = 'Valid';
            app.StatusTextLabel.FontWeight          = 'bold';
            app.StatusTextLabel.FontSize            = 11;
            app.StatusTextLabel.FontColor           = app.LAMP_GREEN;
            app.StatusTextLabel.HorizontalAlignment = 'center';
            app.StatusTextLabel.Layout.Row          = 1;

            app.StatusLamp = uilamp(app.StatusGrid);
            app.StatusLamp.Color      = app.LAMP_GREEN;
            app.StatusLamp.Layout.Row = 2;
        end

        function createGlobalStatusBar(app)
            app.GlobalStatusPanel = uipanel(app.MainGrid);
            app.GlobalStatusPanel.Layout.Row    = 3;
            app.GlobalStatusPanel.Layout.Column = 1;

            app.GlobalStatusGrid = uigridlayout(app.GlobalStatusPanel, [1, 1]);
            app.GlobalStatusGrid.RowHeight     = {'1x'};
            app.GlobalStatusGrid.ColumnWidth   = {'1x'};
            app.GlobalStatusGrid.Padding       = [10, 2, 10, 2];

            app.GlobalStatusLabel = uilabel(app.GlobalStatusGrid);
            app.GlobalStatusLabel.FontSize          = 11;
            app.GlobalStatusLabel.VerticalAlignment = 'center';
            app.GlobalStatusLabel.WordWrap          = 'off';
            app.GlobalStatusLabel.Layout.Row        = 1;
            app.GlobalStatusLabel.Layout.Column     = 1;
            app.DefaultLabelColor                   = app.GlobalStatusLabel.FontColor;
            app.GlobalStatusLabel.Text              = 'Ready.';
        end

        function createSingleSampleTab(app)
            app.SingleSampleTab = uitab(app.TabGroup);
            app.SingleSampleTab.Title = '1. Single-Sample Site Analyzer';

            app.SingleTabGrid = uigridlayout(app.SingleSampleTab, [1, 2]);
            app.SingleTabGrid.ColumnWidth   = {415, '1x'};
            app.SingleTabGrid.RowHeight     = {'1x'};
            app.SingleTabGrid.Padding       = [10, 10, 10, 10];
            app.SingleTabGrid.ColumnSpacing = 10;

            % --- Left Panel: Laboratory Input Tables ---
            app.InputPanel = uipanel(app.SingleTabGrid);
            app.InputPanel.Title         = 'Laboratory Test Inputs';
            app.InputPanel.FontWeight    = 'bold';
            app.InputPanel.Layout.Row    = 1;
            app.InputPanel.Layout.Column = 1;

            app.InputGrid = uigridlayout(app.InputPanel, [10, 1]);
            app.InputGrid.RowHeight   = {26, 28, 18, '2.2x', 28, 22, 24, '1.0x', 24, '0.85x'};
            app.InputGrid.ColumnWidth = {'1x'};
            app.InputGrid.Padding     = [8, 8, 8, 8];
            app.InputGrid.RowSpacing  = 4;

            app.SampleActionGrid = uigridlayout(app.InputGrid, [1, 2]);
            app.SampleActionGrid.ColumnWidth   = {'1x', 96};
            app.SampleActionGrid.RowHeight     = {'1x'};
            app.SampleActionGrid.Padding       = [0, 0, 0, 0];
            app.SampleActionGrid.ColumnSpacing = 6;
            app.SampleActionGrid.Layout.Row    = 1;

            app.ActiveSampleLabel = uilabel(app.SampleActionGrid);
            app.ActiveSampleLabel.Text       = 'Active Sample: Sand with Silt (SP-SM)';
            app.ActiveSampleLabel.FontWeight = 'bold';
            app.ActiveSampleLabel.FontSize   = 11;
            app.ActiveSampleLabel.FontColor  = app.ACCENT_CYAN;
            app.ActiveSampleLabel.Layout.Row = 1;
            app.ActiveSampleLabel.Layout.Column = 1;

            app.ClearInputsButton = uibutton(app.SampleActionGrid, 'push');
            app.ClearInputsButton.Text            = 'Clear Inputs';
            app.ClearInputsButton.ButtonPushedFcn = createCallbackFcn(app, @ClearInputsButtonPushed, true);
            app.ClearInputsButton.Layout.Row      = 1;
            app.ClearInputsButton.Layout.Column   = 2;

            % Sample Depth (Site Pro only, synced with Tab 3 DepthEditField)
            app.Tab1DepthGrid = uigridlayout(app.InputGrid, [1, 2]);
            app.Tab1DepthGrid.ColumnWidth   = {130, '1x'};
            app.Tab1DepthGrid.RowHeight     = {'1x'};
            app.Tab1DepthGrid.Padding       = [0, 0, 0, 0];
            app.Tab1DepthGrid.ColumnSpacing = 6;
            app.Tab1DepthGrid.Layout.Row    = 2;

            app.Tab1DepthLabel = uilabel(app.Tab1DepthGrid);
            app.Tab1DepthLabel.Text       = 'Sample Depth (m):';
            app.Tab1DepthLabel.FontWeight = 'bold';
            app.Tab1DepthLabel.Layout.Row = 1;
            app.Tab1DepthLabel.Layout.Column = 1;

            app.Tab1DepthEditField = uieditfield(app.Tab1DepthGrid, 'text');
            app.Tab1DepthEditField.Value           = '';
            app.Tab1DepthEditField.Placeholder     = 'Blank = Shallow / Fill';
            app.Tab1DepthEditField.ValueChangedFcn = createCallbackFcn(app, @Tab1DepthEditFieldValueChanged, true);
            app.Tab1DepthEditField.Layout.Row      = 1;
            app.Tab1DepthEditField.Layout.Column   = 2;

            app.SieveTableLabel = uilabel(app.InputGrid);
            app.SieveTableLabel.Text       = 'Sieve Analysis (g retained)';
            app.SieveTableLabel.FontWeight = 'bold';
            app.SieveTableLabel.Layout.Row = 3;

            app.SieveTable = uitable(app.InputGrid);
            app.SieveTable.ColumnName       = {'Sieve', 'Opening (mm)', 'Retained (g)'};
            app.SieveTable.ColumnFormat     = {'char', 'shortg', 'shortg'};
            app.SieveTable.ColumnEditable   = [false, true, true];
            app.SieveTable.RowName          = {};
            app.SieveTable.ColumnWidth      = {'1x', '1x', '1x'};
            app.SieveTable.CellEditCallback = createCallbackFcn(app, @SieveTableCellEdit, true);
            app.SieveTable.Layout.Row       = 4;

            app.PanGrid = uigridlayout(app.InputGrid, [1, 2]);
            app.PanGrid.ColumnWidth = {90, '1x'};
            app.PanGrid.RowHeight   = {'1x'};
            app.PanGrid.Padding     = [0, 0, 0, 0];
            app.PanGrid.Layout.Row  = 5;

            app.PanEditFieldLabel = uilabel(app.PanGrid);
            app.PanEditFieldLabel.Text       = 'Pan (g):';
            app.PanEditFieldLabel.FontWeight = 'bold';
            app.PanEditFieldLabel.Layout.Row = 1;
            app.PanEditFieldLabel.Layout.Column = 1;

            app.PanEditField = uieditfield(app.PanGrid, 'numeric');
            app.PanEditField.ValueDisplayFormat = '%.2f';
            app.PanEditField.ValueChangedFcn    = createCallbackFcn(app, @PanEditFieldValueChanged, true);
            app.PanEditField.Layout.Row         = 1;
            app.PanEditField.Layout.Column      = 2;

            app.NonPlasticCheckBox = uicheckbox(app.InputGrid);
            app.NonPlasticCheckBox.Text            = 'Non-Plastic (NP) Soil';
            app.NonPlasticCheckBox.FontWeight      = 'bold';
            app.NonPlasticCheckBox.ValueChangedFcn = createCallbackFcn(app, @NonPlasticCheckBoxValueChanged, true);
            app.NonPlasticCheckBox.Layout.Row      = 6;

            app.LLHeaderGrid = uigridlayout(app.InputGrid, [1, 3]);
            app.LLHeaderGrid.ColumnWidth   = {'1x', 62, 62};
            app.LLHeaderGrid.RowHeight     = {'1x'};
            app.LLHeaderGrid.Padding       = [0, 0, 0, 0];
            app.LLHeaderGrid.ColumnSpacing = 6;
            app.LLHeaderGrid.Layout.Row    = 7;

            app.LLTableLabel = uilabel(app.LLHeaderGrid);
            app.LLTableLabel.Text       = 'Liquid Limit Trials';
            app.LLTableLabel.FontWeight = 'bold';
            app.LLTableLabel.Layout.Row = 1;
            app.LLTableLabel.Layout.Column = 1;

            app.AddLLRowButton = uibutton(app.LLHeaderGrid, 'push');
            app.AddLLRowButton.Text            = '+ Row';
            app.AddLLRowButton.ButtonPushedFcn = createCallbackFcn(app, @AddLLRowButtonPushed, true);
            app.AddLLRowButton.Layout.Row      = 1;
            app.AddLLRowButton.Layout.Column   = 2;

            app.RemoveLLRowButton = uibutton(app.LLHeaderGrid, 'push');
            app.RemoveLLRowButton.Text            = '- Row';
            app.RemoveLLRowButton.ButtonPushedFcn = createCallbackFcn(app, @RemoveLLRowButtonPushed, true);
            app.RemoveLLRowButton.Layout.Row      = 1;
            app.RemoveLLRowButton.Layout.Column   = 3;

            app.LLTable = uitable(app.InputGrid);
            app.LLTable.ColumnName       = {'Blows', 'WaterContent (%)'};
            app.LLTable.ColumnFormat     = {'shortg', 'bank'};
            app.LLTable.ColumnEditable   = [true, true];
            app.LLTable.RowName          = {};
            app.LLTable.ColumnWidth      = {'1x', '1x'};
            app.LLTable.CellEditCallback = createCallbackFcn(app, @AtterbergTableCellEdit, true);
            app.LLTable.Layout.Row       = 8;

            app.PLHeaderGrid = uigridlayout(app.InputGrid, [1, 3]);
            app.PLHeaderGrid.ColumnWidth   = {'1x', 62, 62};
            app.PLHeaderGrid.RowHeight     = {'1x'};
            app.PLHeaderGrid.Padding       = [0, 0, 0, 0];
            app.PLHeaderGrid.ColumnSpacing = 6;
            app.PLHeaderGrid.Layout.Row    = 9;

            app.PLTableLabel = uilabel(app.PLHeaderGrid);
            app.PLTableLabel.Text       = 'Plastic Limit Trials';
            app.PLTableLabel.FontWeight = 'bold';
            app.PLTableLabel.Layout.Row = 1;
            app.PLTableLabel.Layout.Column = 1;

            app.AddPLRowButton = uibutton(app.PLHeaderGrid, 'push');
            app.AddPLRowButton.Text            = '+ Row';
            app.AddPLRowButton.ButtonPushedFcn = createCallbackFcn(app, @AddPLRowButtonPushed, true);
            app.AddPLRowButton.Layout.Row      = 1;
            app.AddPLRowButton.Layout.Column   = 2;

            app.RemovePLRowButton = uibutton(app.PLHeaderGrid, 'push');
            app.RemovePLRowButton.Text            = '- Row';
            app.RemovePLRowButton.ButtonPushedFcn = createCallbackFcn(app, @RemovePLRowButtonPushed, true);
            app.RemovePLRowButton.Layout.Row      = 1;
            app.RemovePLRowButton.Layout.Column   = 3;

            app.PLTable = uitable(app.InputGrid);
            app.PLTable.ColumnName       = {'WaterContent (%)'};
            app.PLTable.ColumnFormat     = {'bank'};
            app.PLTable.ColumnEditable   = true;
            app.PLTable.RowName          = {};
            app.PLTable.ColumnWidth      = {'1x'};
            app.PLTable.CellEditCallback = createCallbackFcn(app, @AtterbergTableCellEdit, true);
            app.PLTable.Layout.Row       = 10;

            % --- Right Side: KPI Cards + Compact Lab Trace + Plots ---
            app.RightGrid = uigridlayout(app.SingleTabGrid, [3, 1]);
            app.RightGrid.RowHeight     = {238, 98, '1x'};
            app.RightGrid.ColumnWidth   = {'1x'};
            app.RightGrid.Padding       = [0, 0, 0, 0];
            app.RightGrid.RowSpacing    = 8;
            app.RightGrid.Layout.Row    = 1;
            app.RightGrid.Layout.Column = 2;

            app.createKPIPanels();
            app.createLabTracePanel();
            app.createPlotsPanel();
        end

        function createKPIPanels(app)
            app.KPIGrid = uigridlayout(app.RightGrid, [2, 3]);
            app.KPIGrid.RowHeight     = {'1x', '1.25x'};
            app.KPIGrid.ColumnWidth   = {'1x', '1x', '1x'};
            app.KPIGrid.Padding       = [0, 0, 0, 0];
            app.KPIGrid.RowSpacing    = 8;
            app.KPIGrid.ColumnSpacing = 8;
            app.KPIGrid.Layout.Row    = 1;

            % USCS Card
            app.USCSPanel = uipanel(app.KPIGrid);
            app.USCSPanel.Title         = 'USCS Classification';
            app.USCSPanel.FontWeight    = 'bold';
            app.USCSPanel.Layout.Row    = 1;
            app.USCSPanel.Layout.Column = 1;

            app.USCSGrid = uigridlayout(app.USCSPanel, [2, 1]);
            app.USCSGrid.RowHeight  = {30, '1x'};
            app.USCSGrid.Padding    = [10, 4, 10, 4];
            app.USCSGrid.RowSpacing = 2;

            app.USCSSymbolLabel = uilabel(app.USCSGrid);
            app.USCSSymbolLabel.Text       = '--';
            app.USCSSymbolLabel.FontSize   = 22;
            app.USCSSymbolLabel.FontWeight = 'bold';
            app.USCSSymbolLabel.FontColor  = app.ACCENT_CYAN;
            app.USCSSymbolLabel.Layout.Row = 1;

            app.USCSNameLabel = uilabel(app.USCSGrid);
            app.USCSNameLabel.Text              = 'Run classification to compute';
            app.USCSNameLabel.WordWrap          = 'on';
            app.USCSNameLabel.VerticalAlignment = 'top';
            app.USCSNameLabel.Layout.Row        = 2;

            % AASHTO Card
            app.AASHTOPanel = uipanel(app.KPIGrid);
            app.AASHTOPanel.Title         = 'AASHTO Classification';
            app.AASHTOPanel.FontWeight    = 'bold';
            app.AASHTOPanel.Layout.Row    = 1;
            app.AASHTOPanel.Layout.Column = 2;

            app.AASHTOGrid = uigridlayout(app.AASHTOPanel, [2, 1]);
            app.AASHTOGrid.RowHeight  = {30, '1x'};
            app.AASHTOGrid.Padding    = [10, 4, 10, 4];
            app.AASHTOGrid.RowSpacing = 2;

            app.AASHTOLabel = uilabel(app.AASHTOGrid);
            app.AASHTOLabel.Text       = '--';
            app.AASHTOLabel.FontSize   = 22;
            app.AASHTOLabel.FontWeight = 'bold';
            app.AASHTOLabel.FontColor  = app.ACCENT_CYAN;
            app.AASHTOLabel.Layout.Row = 1;

            app.AASHTODescLabel = uilabel(app.AASHTOGrid);
            app.AASHTODescLabel.Text              = 'Group & Group Index';
            app.AASHTODescLabel.WordWrap          = 'on';
            app.AASHTODescLabel.VerticalAlignment = 'top';
            app.AASHTODescLabel.Layout.Row        = 2;

            % Col 3 Row 1: Suitability Verdict Card (SitePro) stacked with Lab Actions Card (Lab)
            app.SuitabilityPanel = uipanel(app.KPIGrid);
            app.SuitabilityPanel.Title         = 'Suitability Verdict';
            app.SuitabilityPanel.FontWeight    = 'bold';
            app.SuitabilityPanel.Layout.Row    = 1;
            app.SuitabilityPanel.Layout.Column = 3;

            app.SuitabilityGrid = uigridlayout(app.SuitabilityPanel, [3, 1]);
            app.SuitabilityGrid.RowHeight  = {16, '1x', 18};
            app.SuitabilityGrid.Padding    = [8, 4, 8, 4];
            app.SuitabilityGrid.RowSpacing = 2;

            app.SuitabilityProjectLabel = uilabel(app.SuitabilityGrid);
            app.SuitabilityProjectLabel.Text                = 'HIGHWAY SUBGRADE';
            app.SuitabilityProjectLabel.FontSize            = 10;
            app.SuitabilityProjectLabel.FontWeight          = 'bold';
            app.SuitabilityProjectLabel.HorizontalAlignment = 'center';
            app.SuitabilityProjectLabel.Layout.Row          = 1;

            app.SuitabilityLabel = uilabel(app.SuitabilityGrid);
            app.SuitabilityLabel.Text                = '--';
            app.SuitabilityLabel.FontSize            = 13;
            app.SuitabilityLabel.FontWeight          = 'bold';
            app.SuitabilityLabel.BackgroundColor     = app.STATUS_GREEN;
            app.SuitabilityLabel.FontColor           = app.TEXT_WHITE;
            app.SuitabilityLabel.HorizontalAlignment = 'center';
            app.SuitabilityLabel.VerticalAlignment   = 'center';
            app.SuitabilityLabel.WordWrap            = 'on';
            app.SuitabilityLabel.Layout.Row          = 2;

            app.SuitabilityDepthZoneLabel = uilabel(app.SuitabilityGrid);
            app.SuitabilityDepthZoneLabel.Text                = 'Unspecified (Shallow / Fill)';
            app.SuitabilityDepthZoneLabel.FontSize            = 9.5;
            app.SuitabilityDepthZoneLabel.HorizontalAlignment = 'center';
            app.SuitabilityDepthZoneLabel.Layout.Row          = 3;

            app.LabActionsPanel = uipanel(app.KPIGrid);
            app.LabActionsPanel.Title         = 'Lab Workbench Actions';
            app.LabActionsPanel.FontWeight    = 'bold';
            app.LabActionsPanel.Layout.Row    = 1;
            app.LabActionsPanel.Layout.Column = 3;

            app.LabActionsGrid = uigridlayout(app.LabActionsPanel, [2, 1]);
            app.LabActionsGrid.RowHeight  = {'1x', '1x'};
            app.LabActionsGrid.Padding    = [10, 8, 10, 8];
            app.LabActionsGrid.RowSpacing = 6;

            app.ToggleLabTraceButton = uibutton(app.LabActionsGrid, 'push');
            app.ToggleLabTraceButton.Text            = 'Hide Decision Trace';
            app.ToggleLabTraceButton.FontWeight      = 'bold';
            app.ToggleLabTraceButton.ButtonPushedFcn = createCallbackFcn(app, @ToggleLabTraceButtonPushed, true);
            app.ToggleLabTraceButton.Layout.Row      = 1;

            app.ExportLabSheetButton = uibutton(app.LabActionsGrid, 'push');
            app.ExportLabSheetButton.Text            = 'Export Lab Sheet (PDF/PNG)';
            app.ExportLabSheetButton.FontWeight      = 'bold';
            app.ExportLabSheetButton.BackgroundColor = app.ACCENT_BLUE;
            app.ExportLabSheetButton.FontColor       = app.TEXT_WHITE;
            app.ExportLabSheetButton.ButtonPushedFcn = createCallbackFcn(app, @ExportLabSheetButtonPushed, true);
            app.ExportLabSheetButton.Layout.Row      = 2;

            % Gradation Metrics Card
            app.GradationMetricsPanel = uipanel(app.KPIGrid);
            app.GradationMetricsPanel.Title         = 'Gradation Metrics';
            app.GradationMetricsPanel.FontWeight    = 'bold';
            app.GradationMetricsPanel.Layout.Row    = 2;
            app.GradationMetricsPanel.Layout.Column = [1, 2];

            app.GradationMetricsGrid = uigridlayout(app.GradationMetricsPanel, [2, 4]);
            app.GradationMetricsGrid.Padding       = [10, 6, 10, 6];
            app.GradationMetricsGrid.ColumnSpacing = 8;
            app.GradationMetricsGrid.RowSpacing    = 4;

            app.GravelMetricLabel = app.makeMetricLabel(app.GradationMetricsGrid, 1, 1, '% Gravel: --');
            app.SandMetricLabel   = app.makeMetricLabel(app.GradationMetricsGrid, 1, 2, '% Sand: --');
            app.FinesMetricLabel  = app.makeMetricLabel(app.GradationMetricsGrid, 1, 3, '% Fines: --');
            app.D10MetricLabel    = app.makeMetricLabel(app.GradationMetricsGrid, 1, 4, 'D10: --');
            app.D30MetricLabel    = app.makeMetricLabel(app.GradationMetricsGrid, 2, 1, 'D30: --');
            app.D60MetricLabel    = app.makeMetricLabel(app.GradationMetricsGrid, 2, 2, 'D60: --');
            app.CuMetricLabel     = app.makeMetricLabel(app.GradationMetricsGrid, 2, 3, 'Cu: --');
            app.CcMetricLabel     = app.makeMetricLabel(app.GradationMetricsGrid, 2, 4, 'Cc: --');

            % Atterberg Limits Card + Direct Override Handoff
            app.AtterbergMetricsPanel = uipanel(app.KPIGrid);
            app.AtterbergMetricsPanel.Title         = 'Atterberg Limits';
            app.AtterbergMetricsPanel.FontWeight    = 'bold';
            app.AtterbergMetricsPanel.Layout.Row    = 2;
            app.AtterbergMetricsPanel.Layout.Column = 3;

            app.AtterbergMetricsGrid = uigridlayout(app.AtterbergMetricsPanel, [4, 2]);
            app.AtterbergMetricsGrid.RowHeight     = {20, 20, '1x', 0};
            app.AtterbergMetricsGrid.Padding       = [10, 4, 10, 4];
            app.AtterbergMetricsGrid.ColumnSpacing = 8;
            app.AtterbergMetricsGrid.RowSpacing    = 2;

            app.LLMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 1, 1, 'LL: --');
            app.PLMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 1, 2, 'PL: --');
            app.PIMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 2, 1, 'PI: --');
            app.R2MetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 2, 2, ['R' char(178) ': --']);

            app.AtterbergWarningLabel = uilabel(app.AtterbergMetricsGrid);
            app.AtterbergWarningLabel.Text          = '';
            app.AtterbergWarningLabel.FontSize      = 9.5;
            app.AtterbergWarningLabel.FontWeight    = 'bold';
            app.AtterbergWarningLabel.FontColor     = app.STATUS_AMBER;
            app.AtterbergWarningLabel.WordWrap      = 'on';
            app.AtterbergWarningLabel.Layout.Row    = 3;
            app.AtterbergWarningLabel.Layout.Column = [1, 2];

            app.UseTrialsButton = uibutton(app.AtterbergMetricsGrid, 'push');
            app.UseTrialsButton.Text            = 'Use Blow-Count Trials';
            app.UseTrialsButton.FontSize        = 10;
            app.UseTrialsButton.FontWeight      = 'bold';
            app.UseTrialsButton.Visible         = 'off';
            app.UseTrialsButton.ButtonPushedFcn = createCallbackFcn(app, @UseTrialsButtonPushed, true);
            app.UseTrialsButton.Layout.Row      = 4;
            app.UseTrialsButton.Layout.Column   = [1, 2];
        end

        function createLabTracePanel(app)
            app.LabTracePanel = uipanel(app.RightGrid);
            app.LabTracePanel.Title      = 'Classification Decision Trace (USCS & AASHTO)';
            app.LabTracePanel.FontWeight = 'bold';
            app.LabTracePanel.Layout.Row = 2;

            app.LabTraceGrid = uigridlayout(app.LabTracePanel, [1, 2]);
            app.LabTraceGrid.Padding       = [8, 4, 8, 4];
            app.LabTraceGrid.ColumnSpacing = 8;

            app.LabUSCSTraceTextArea = uitextarea(app.LabTraceGrid, 'Editable', 'off', 'FontSize', 10.5);
            app.LabUSCSTraceTextArea.Layout.Row    = 1;
            app.LabUSCSTraceTextArea.Layout.Column = 1;

            app.LabAASHTOTraceTextArea = uitextarea(app.LabTraceGrid, 'Editable', 'off', 'FontSize', 10.5);
            app.LabAASHTOTraceTextArea.Layout.Row    = 1;
            app.LabAASHTOTraceTextArea.Layout.Column = 2;
        end

        function createPlotsPanel(app)
            app.PlotsPanel = uipanel(app.RightGrid);
            app.PlotsPanel.Title      = 'Geotechnical Plots';
            app.PlotsPanel.FontWeight = 'bold';
            app.PlotsPanel.Layout.Row = 3;

            app.PlotsGrid = uigridlayout(app.PlotsPanel, [1, 2]);
            app.PlotsGrid.RowHeight     = {'1x'};
            app.PlotsGrid.ColumnWidth   = {'1x', '1x'};
            app.PlotsGrid.Padding       = [8, 8, 8, 8];
            app.PlotsGrid.ColumnSpacing = 10;

            app.GradationAxes = uiaxes(app.PlotsGrid);
            app.GradationAxes.Layout.Row    = 1;
            app.GradationAxes.Layout.Column = 1;

            app.CasagrandeAxes = uiaxes(app.PlotsGrid);
            app.CasagrandeAxes.Layout.Row    = 1;
            app.CasagrandeAxes.Layout.Column = 2;
        end

        function createBatchCSVTab(app)
            app.BatchCSVTab = uitab(app.TabGroup);
            app.BatchCSVTab.Title = '2. Batch Borehole Profiler';

            app.BatchTabGrid = uigridlayout(app.BatchCSVTab, [4, 1]);
            app.BatchTabGrid.RowHeight   = {38, '1.2x', 42, 195};
            app.BatchTabGrid.ColumnWidth = {'1x'};
            app.BatchTabGrid.Padding     = [12, 12, 12, 12];
            app.BatchTabGrid.RowSpacing  = 8;

            % Toolbar
            app.BatchToolbarGrid = uigridlayout(app.BatchTabGrid, [1, 6]);
            app.BatchToolbarGrid.ColumnWidth   = {120, 175, 125, '1x', 225, 190};
            app.BatchToolbarGrid.RowHeight     = {'1x'};
            app.BatchToolbarGrid.Padding       = [0, 0, 0, 0];
            app.BatchToolbarGrid.ColumnSpacing = 8;
            app.BatchToolbarGrid.Layout.Row    = 1;

            app.ImportCSVButton = uibutton(app.BatchToolbarGrid, 'push');
            app.ImportCSVButton.Text            = 'Import CSV...';
            app.ImportCSVButton.FontWeight      = 'bold';
            app.ImportCSVButton.BackgroundColor = app.ACCENT_BLUE;
            app.ImportCSVButton.FontColor       = app.TEXT_WHITE;
            app.ImportCSVButton.ButtonPushedFcn = createCallbackFcn(app, @ImportCSVButtonPushed, true);
            app.ImportCSVButton.Layout.Column   = 1;

            app.DownloadTemplateButton = uibutton(app.BatchToolbarGrid, 'push');
            app.DownloadTemplateButton.Text            = 'Download CSV Template';
            app.DownloadTemplateButton.ButtonPushedFcn = createCallbackFcn(app, @DownloadTemplateButtonPushed, true);
            app.DownloadTemplateButton.Layout.Column   = 2;

            app.CSVHelpButton = uibutton(app.BatchToolbarGrid, 'push');
            app.CSVHelpButton.Text            = 'CSV Format Help';
            app.CSVHelpButton.ButtonPushedFcn = createCallbackFcn(app, @CSVHelpButtonPushed, true);
            app.CSVHelpButton.Layout.Column   = 3;

            app.BatchFileLabel = uilabel(app.BatchToolbarGrid);
            app.BatchFileLabel.Text          = 'No CSV loaded (default: data/sample_borehole_batch.csv).';
            app.BatchFileLabel.Layout.Column = 4;

            app.LoadToAnalyzerButton = uibutton(app.BatchToolbarGrid, 'push');
            app.LoadToAnalyzerButton.Text            = 'Load Selected Row into Analyzer';
            app.LoadToAnalyzerButton.FontWeight      = 'bold';
            app.LoadToAnalyzerButton.BackgroundColor = app.ACCENT_BLUE;
            app.LoadToAnalyzerButton.FontColor       = app.TEXT_WHITE;
            app.LoadToAnalyzerButton.Enable          = 'off';
            app.LoadToAnalyzerButton.ButtonPushedFcn = createCallbackFcn(app, @LoadToAnalyzerButtonPushed, true);
            app.LoadToAnalyzerButton.Layout.Column   = 5;

            app.ExportBatchButton = uibutton(app.BatchToolbarGrid, 'push');
            app.ExportBatchButton.Text            = 'Export Batch Results (.csv)';
            app.ExportBatchButton.FontWeight      = 'bold';
            app.ExportBatchButton.Enable          = 'off';
            app.ExportBatchButton.ButtonPushedFcn = createCallbackFcn(app, @ExportBatchButtonPushed, true);
            app.ExportBatchButton.Layout.Column   = 6;

            % Results Table
            app.BatchTable = uitable(app.BatchTabGrid);
            app.BatchTable.ColumnName            = {'Sample ID', 'USCS', 'Soil Name', 'AASHTO', 'LL (%)', 'PI (%)', 'Suitability', 'Compaction / Improvement'};
            app.BatchTable.ColumnWidth           = {102, 58, 135, 84, 56, 56, 118, '1x'};
            app.BatchTable.ColumnSortable        = true;
            app.BatchTable.ColumnEditable        = false;
            app.BatchTable.RowName               = 'numbered';
            app.BatchTable.CellSelectionCallback = createCallbackFcn(app, @BatchTableCellSelection, true);
            app.BatchTable.Layout.Row            = 2;

            % Batch Summary Strip
            app.BatchSummaryPanel = uipanel(app.BatchTabGrid);
            app.BatchSummaryPanel.Layout.Row = 3;

            app.BatchSummaryGrid = uigridlayout(app.BatchSummaryPanel, [1, 4]);
            app.BatchSummaryGrid.ColumnWidth   = {'1x', 135, 135, 135};
            app.BatchSummaryGrid.RowHeight     = {'1x'};
            app.BatchSummaryGrid.Padding       = [10, 6, 10, 6];
            app.BatchSummaryGrid.ColumnSpacing = 10;

            app.BatchStatusLabel = uilabel(app.BatchSummaryGrid);
            app.BatchStatusLabel.Text          = 'Ready to import borehole batch CSV data.';
            app.BatchStatusLabel.FontWeight    = 'bold';
            app.BatchStatusLabel.Layout.Column = 1;

            app.BatchSuitableCountLabel   = app.makeCountPill(app.BatchSummaryGrid, 2, '0 Suitable',   app.STATUS_GREEN, app.TEXT_WHITE);
            app.BatchCautionCountLabel    = app.makeCountPill(app.BatchSummaryGrid, 3, '0 Caution',    app.STATUS_AMBER, app.TEXT_CHARCOAL);
            app.BatchUnsuitableCountLabel = app.makeCountPill(app.BatchSummaryGrid, 4, '0 Unsuitable', app.STATUS_RED,   app.TEXT_WHITE);

            % Bottom 2-Column Panel: Overall Borehole Profile + Selected Borehole Preview
            app.BatchBottomGrid = uigridlayout(app.BatchTabGrid, [1, 2]);
            app.BatchBottomGrid.ColumnWidth   = {'1.35x', '1x'};
            app.BatchBottomGrid.RowHeight     = {'1x'};
            app.BatchBottomGrid.Padding       = [0, 0, 0, 0];
            app.BatchBottomGrid.ColumnSpacing = 10;
            app.BatchBottomGrid.Layout.Row    = 4;

            app.BoreholeProfilePanel = uipanel(app.BatchBottomGrid);
            app.BoreholeProfilePanel.Title      = 'Overall Borehole Profile Verdict';
            app.BoreholeProfilePanel.FontWeight = 'bold';
            app.BoreholeProfilePanel.Layout.Column = 1;

            app.BoreholeProfileGrid = uigridlayout(app.BoreholeProfilePanel, [4, 2]);
            app.BoreholeProfileGrid.ColumnWidth   = {145, '1x'};
            app.BoreholeProfileGrid.RowHeight     = {26, 20, 40, '1x'};
            app.BoreholeProfileGrid.Padding       = [10, 6, 10, 6];
            app.BoreholeProfileGrid.RowSpacing    = 4;
            app.BoreholeProfileGrid.ColumnSpacing = 8;

            app.ProfileHeaderGrid = uigridlayout(app.BoreholeProfileGrid, [1, 2]);
            app.ProfileHeaderGrid.ColumnWidth   = {165, '1x'};
            app.ProfileHeaderGrid.Padding       = [0, 0, 0, 0];
            app.ProfileHeaderGrid.ColumnSpacing = 10;
            app.ProfileHeaderGrid.Layout.Row    = 1;
            app.ProfileHeaderGrid.Layout.Column = [1, 2];

            app.ProfileRatingLabel = uilabel(app.ProfileHeaderGrid);
            app.ProfileRatingLabel.Text                = '--';
            app.ProfileRatingLabel.FontWeight          = 'bold';
            app.ProfileRatingLabel.FontSize            = 11;
            app.ProfileRatingLabel.BackgroundColor     = app.SLATE_INACTIVE;
            app.ProfileRatingLabel.FontColor           = app.TEXT_WHITE;
            app.ProfileRatingLabel.HorizontalAlignment = 'center';
            app.ProfileRatingLabel.VerticalAlignment   = 'center';
            app.ProfileRatingLabel.Layout.Column       = 1;

            app.ProfileHeadlineLabel = uilabel(app.ProfileHeaderGrid);
            app.ProfileHeadlineLabel.Text          = 'Import a borehole CSV to evaluate full profile.';
            app.ProfileHeadlineLabel.FontWeight    = 'bold';
            app.ProfileHeadlineLabel.FontSize      = 11.5;
            app.ProfileHeadlineLabel.Layout.Column = 2;

            [app.ProfileGoverningKeyLabel, app.ProfileGoverningLabel] = app.makeAdvisoryRow(app.BoreholeProfileGrid, 2, 'Governing Stratum:');
            [app.ProfileRationaleKeyLabel, app.ProfileRationaleLabel] = app.makeAdvisoryRow(app.BoreholeProfileGrid, 3, 'Site Rationale:');
            app.ProfileGoverningKeyLabel.FontSize = 11; app.ProfileGoverningLabel.FontSize = 11;
            app.ProfileRationaleKeyLabel.FontSize = 11; app.ProfileRationaleLabel.FontSize = 10.5;

            app.ProfileRecsKeyLabel = uilabel(app.BoreholeProfileGrid, 'Text', 'Site Recommendations:', ...
                'FontWeight', 'bold', 'FontSize', 11, 'VerticalAlignment', 'top');
            app.ProfileRecsKeyLabel.Layout.Row = 4; app.ProfileRecsKeyLabel.Layout.Column = 1;

            app.ProfileRecsTextArea = uitextarea(app.BoreholeProfileGrid, 'Editable', 'off', 'FontSize', 10.5);
            app.ProfileRecsTextArea.Layout.Row = 4; app.ProfileRecsTextArea.Layout.Column = 2;

            app.BatchPreviewPanel = uipanel(app.BatchBottomGrid);
            app.BatchPreviewPanel.Title         = 'Selected Borehole Preview';
            app.BatchPreviewPanel.FontWeight    = 'bold';
            app.BatchPreviewPanel.Layout.Column = 2;

            app.BatchPreviewGrid = uigridlayout(app.BatchPreviewPanel, [3, 2]);
            app.BatchPreviewGrid.ColumnWidth   = {155, '1x'};
            app.BatchPreviewGrid.RowHeight     = {22, '1x', '1x'};
            app.BatchPreviewGrid.Padding       = [10, 6, 10, 6];
            app.BatchPreviewGrid.RowSpacing    = 4;
            app.BatchPreviewGrid.ColumnSpacing = 8;

            [app.PreviewSampleKeyLabel, app.PreviewSampleValueLabel] = app.makeAdvisoryRow(app.BatchPreviewGrid, 1, 'Selected Borehole:');
            [app.PreviewReasonKeyLabel, app.PreviewReasonValueLabel] = app.makeAdvisoryRow(app.BatchPreviewGrid, 2, 'Layer Rationale:');
            [app.PreviewStabKeyLabel,   app.PreviewStabValueLabel]   = app.makeAdvisoryRow(app.BatchPreviewGrid, 3, 'Stabilization:');
            app.PreviewSampleKeyLabel.FontSize = 11; app.PreviewSampleValueLabel.FontSize = 11;
            app.PreviewReasonKeyLabel.FontSize = 11; app.PreviewReasonValueLabel.FontSize = 10.5;
            app.PreviewStabKeyLabel.FontSize   = 11; app.PreviewStabValueLabel.FontSize   = 10.5;
        end

        function createAdvisoryTab(app)
            app.AdvisoryTab = uitab(app.TabGroup);
            app.AdvisoryTab.Title = '3. Construction Advisory & Report Export';

            app.AdvisoryTabGrid = uigridlayout(app.AdvisoryTab, [5, 1]);
            app.AdvisoryTabGrid.RowHeight   = {72, '1.2x', '1.0x', 38, 28};
            app.AdvisoryTabGrid.ColumnWidth = {'1x'};
            app.AdvisoryTabGrid.Padding     = [12, 10, 12, 8];
            app.AdvisoryTabGrid.RowSpacing  = 8;

            % Top Verdict Banner
            app.AdvisoryBannerPanel = uipanel(app.AdvisoryTabGrid);
            app.AdvisoryBannerPanel.Layout.Row = 1;

            app.AdvisoryBannerGrid = uigridlayout(app.AdvisoryBannerPanel, [2, 1]);
            app.AdvisoryBannerGrid.RowHeight  = {34, '1x'};
            app.AdvisoryBannerGrid.Padding    = [10, 6, 10, 6];
            app.AdvisoryBannerGrid.RowSpacing = 4;

            app.AdvisoryHeaderLabel = uilabel(app.AdvisoryBannerGrid);
            app.AdvisoryHeaderLabel.Text                = '--';
            app.AdvisoryHeaderLabel.FontSize            = 14;
            app.AdvisoryHeaderLabel.FontWeight          = 'bold';
            app.AdvisoryHeaderLabel.BackgroundColor     = app.STATUS_GREEN;
            app.AdvisoryHeaderLabel.FontColor           = app.TEXT_WHITE;
            app.AdvisoryHeaderLabel.HorizontalAlignment = 'center';
            app.AdvisoryHeaderLabel.VerticalAlignment   = 'center';
            app.AdvisoryHeaderLabel.Layout.Row          = 1;

            app.AdvisoryContextLabel = uilabel(app.AdvisoryBannerGrid);
            app.AdvisoryContextLabel.Text                = '--';
            app.AdvisoryContextLabel.FontSize            = 11;
            app.AdvisoryContextLabel.FontWeight          = 'bold';
            app.AdvisoryContextLabel.HorizontalAlignment = 'center';
            app.AdvisoryContextLabel.Layout.Row          = 2;

            % Structured Advisory Grid
            app.AdvisoryDetailsPanel = uipanel(app.AdvisoryTabGrid);
            app.AdvisoryDetailsPanel.Title      = 'Structured Engineering Advisory';
            app.AdvisoryDetailsPanel.FontWeight = 'bold';
            app.AdvisoryDetailsPanel.Layout.Row = 2;

            app.AdvisoryDetailsGrid = uigridlayout(app.AdvisoryDetailsPanel, [7, 2]);
            app.AdvisoryDetailsGrid.ColumnWidth   = {235, '1x'};
            app.AdvisoryDetailsGrid.RowHeight     = {'1x', '1.35x', '1x', '1x', '1.25x', '1.2x', '1x'};
            app.AdvisoryDetailsGrid.Padding       = [14, 8, 14, 8];
            app.AdvisoryDetailsGrid.RowSpacing    = 4;
            app.AdvisoryDetailsGrid.ColumnSpacing = 12;

            [app.AdvVerdictKeyLabel,       app.AdvVerdictValueLabel]       = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 1, 'Verdict:');
            [app.AdvReasonKeyLabel,        app.AdvReasonValueLabel]        = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 2, 'Engineering Rationale:');
            [app.AdvDrainageKeyLabel,      app.AdvDrainageValueLabel]      = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 3, 'Drainage / Permeability:');
            [app.AdvSwellKeyLabel,         app.AdvSwellValueLabel]         = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 4, 'Shrink-Swell Hazard:');
            [app.AdvRollerKeyLabel,        app.AdvRollerValueLabel]        = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 5, 'Compaction / Ground Improvement:');
            [app.AdvStabilizationKeyLabel, app.AdvStabilizationValueLabel] = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 6, 'Stabilization Strategy:');
            [app.AdvStrengthKeyLabel,      app.AdvStrengthValueLabel]      = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 7, 'Estimated Shear Strength:');

            % Sample Metadata & Engineer Notes
            app.MetadataNotesPanel = uipanel(app.AdvisoryTabGrid);
            app.MetadataNotesPanel.Title      = 'Sample Metadata & Engineer Notes';
            app.MetadataNotesPanel.FontWeight = 'bold';
            app.MetadataNotesPanel.Layout.Row = 3;

            app.MetadataNotesGrid = uigridlayout(app.MetadataNotesPanel, [3, 4]);
            app.MetadataNotesGrid.ColumnWidth   = {145, '1x', 130, '1x'};
            app.MetadataNotesGrid.RowHeight     = {28, 28, '1x'};
            app.MetadataNotesGrid.Padding       = [14, 8, 14, 8];
            app.MetadataNotesGrid.RowSpacing    = 6;
            app.MetadataNotesGrid.ColumnSpacing = 12;

            app.ProjectNameLabel = uilabel(app.MetadataNotesGrid);
            app.ProjectNameLabel.Text          = 'Project Name:';
            app.ProjectNameLabel.FontWeight    = 'bold';
            app.ProjectNameLabel.Layout.Row    = 1;
            app.ProjectNameLabel.Layout.Column = 1;

            app.ProjectNameEditField = uieditfield(app.MetadataNotesGrid, 'text');
            app.ProjectNameEditField.Value         = 'Geotechnical Site Investigation';
            app.ProjectNameEditField.Layout.Row    = 1;
            app.ProjectNameEditField.Layout.Column = 2;

            app.SampleIDLabel = uilabel(app.MetadataNotesGrid);
            app.SampleIDLabel.Text          = 'Sample / BH ID:';
            app.SampleIDLabel.FontWeight    = 'bold';
            app.SampleIDLabel.Layout.Row    = 1;
            app.SampleIDLabel.Layout.Column = 3;

            app.SampleIDEditField = uieditfield(app.MetadataNotesGrid, 'text');
            app.SampleIDEditField.Value         = 'Sand with Silt (SP-SM)';
            app.SampleIDEditField.Layout.Row    = 1;
            app.SampleIDEditField.Layout.Column = 4;

            app.DepthLabel = uilabel(app.MetadataNotesGrid);
            app.DepthLabel.Text          = 'Depth (m):';
            app.DepthLabel.FontWeight    = 'bold';
            app.DepthLabel.Layout.Row    = 2;
            app.DepthLabel.Layout.Column = 1;

            app.DepthEditField = uieditfield(app.MetadataNotesGrid, 'text');
            app.DepthEditField.Value           = '';
            app.DepthEditField.Placeholder     = 'e.g., 1.5 (blank = shallow)';
            app.DepthEditField.ValueChangedFcn = createCallbackFcn(app, @DepthEditFieldValueChanged, true);
            app.DepthEditField.Layout.Row      = 2;
            app.DepthEditField.Layout.Column   = 2;

            app.TestedByLabel = uilabel(app.MetadataNotesGrid);
            app.TestedByLabel.Text          = 'Tested By:';
            app.TestedByLabel.FontWeight    = 'bold';
            app.TestedByLabel.Layout.Row    = 2;
            app.TestedByLabel.Layout.Column = 3;

            app.TestedByEditField = uieditfield(app.MetadataNotesGrid, 'text');
            app.TestedByEditField.Value         = 'Geotechnical Lab';
            app.TestedByEditField.Layout.Row    = 2;
            app.TestedByEditField.Layout.Column = 4;

            app.EngineerNotesLabel = uilabel(app.MetadataNotesGrid);
            app.EngineerNotesLabel.Text              = 'Engineer Notes:';
            app.EngineerNotesLabel.FontWeight        = 'bold';
            app.EngineerNotesLabel.VerticalAlignment = 'top';
            app.EngineerNotesLabel.Layout.Row        = 3;
            app.EngineerNotesLabel.Layout.Column     = 1;

            app.EngineerNotesTextArea = uitextarea(app.MetadataNotesGrid);
            app.EngineerNotesTextArea.Placeholder   = 'Enter field observations, groundwater notes, or compaction recommendations...';
            app.EngineerNotesTextArea.Layout.Row    = 3;
            app.EngineerNotesTextArea.Layout.Column = [2, 4];

            % Export Footer Bar
            app.ExportBarGrid = uigridlayout(app.AdvisoryTabGrid, [1, 2]);
            app.ExportBarGrid.ColumnWidth   = {'1x', 240};
            app.ExportBarGrid.RowHeight     = {'1x'};
            app.ExportBarGrid.Padding       = [0, 0, 0, 0];
            app.ExportBarGrid.ColumnSpacing = 12;
            app.ExportBarGrid.Layout.Row    = 4;

            app.ExportStatusLabel = uilabel(app.ExportBarGrid);
            app.ExportStatusLabel.Text          = 'Ready to export composite light-mode site advisory report (PDF or PNG).';
            app.ExportStatusLabel.Layout.Column = 1;

            app.ExportReportButton = uibutton(app.ExportBarGrid, 'push');
            app.ExportReportButton.Text            = 'Export Lab Report (PDF/PNG)';
            app.ExportReportButton.FontWeight      = 'bold';
            app.ExportReportButton.FontSize        = 12;
            app.ExportReportButton.BackgroundColor = app.ACCENT_BLUE;
            app.ExportReportButton.FontColor       = app.TEXT_WHITE;
            app.ExportReportButton.ButtonPushedFcn = createCallbackFcn(app, @ExportReportButtonPushed, true);
            app.ExportReportButton.Layout.Column   = 2;

            % Scope Note Footer
            app.ScopeNoteLabel = uilabel(app.AdvisoryTabGrid);
            app.ScopeNoteLabel.Text                = '';
            app.ScopeNoteLabel.FontSize            = 9.5;
            app.ScopeNoteLabel.FontAngle           = 'italic';
            app.ScopeNoteLabel.WordWrap            = 'on';
            app.ScopeNoteLabel.HorizontalAlignment = 'center';
            app.ScopeNoteLabel.Layout.Row          = 5;
        end

        function lbl = makeMetricLabel(~, parentGrid, rowIdx, colIdx, initialText)
            lbl = uilabel(parentGrid);
            lbl.Text          = initialText;
            lbl.FontWeight    = 'bold';
            lbl.FontSize      = 12;
            lbl.Layout.Row    = rowIdx;
            lbl.Layout.Column = colIdx;
        end

        function lbl = makeCountPill(~, parentGrid, colIdx, initialText, bgColor, fgColor)
            lbl = uilabel(parentGrid);
            lbl.Text                = initialText;
            lbl.FontWeight          = 'bold';
            lbl.FontSize            = 11;
            lbl.BackgroundColor     = bgColor;
            lbl.FontColor           = fgColor;
            lbl.HorizontalAlignment = 'center';
            lbl.VerticalAlignment   = 'center';
            lbl.Layout.Row          = 1;
            lbl.Layout.Column       = colIdx;
        end

        function [keyLbl, valLbl] = makeAdvisoryRow(~, parentGrid, rowIdx, keyText)
            keyLbl = uilabel(parentGrid);
            keyLbl.Text              = keyText;
            keyLbl.FontWeight        = 'bold';
            keyLbl.FontSize          = 12;
            keyLbl.VerticalAlignment = 'top';
            keyLbl.Layout.Row        = rowIdx;
            keyLbl.Layout.Column     = 1;

            valLbl = uilabel(parentGrid);
            valLbl.Text              = '--';
            valLbl.FontSize          = 12;
            valLbl.WordWrap          = 'on';
            valLbl.VerticalAlignment = 'top';
            valLbl.Layout.Row        = rowIdx;
            valLbl.Layout.Column     = 2;
        end

    end

    % =====================================================================
    %                         APP CREATION & DELETION
    % =====================================================================
    methods (Access = public)

        function app = SoilClassifierApp
            % Construct SoilClassifierApp, build UI, and run startup preset.
            createComponents(app);
            registerApp(app, app.UIFigure);
            runStartupFcn(app, @startupFcn);

            if nargout == 0
                clear app
            end
        end

        function delete(app)
            % Delete detached tabs and UIFigure safely when app is deleted.
            if ~isempty(app.BatchCSVTab) && isvalid(app.BatchCSVTab)
                delete(app.BatchCSVTab);
            end
            if ~isempty(app.AdvisoryTab) && isvalid(app.AdvisoryTab)
                delete(app.AdvisoryTab);
            end
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end

    end
end

function s = onOff(tf)
    if tf
        s = 'on';
    else
        s = 'off';
    end
end
