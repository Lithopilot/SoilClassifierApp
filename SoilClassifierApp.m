classdef SoilClassifierApp < matlab.apps.AppBase
    % SOILCLASSIFIERAPP Geotechnical Soil Classification & Decision Support System.
    %   Standalone programmatic AppBase GUI implementing ASTM D2487 (USCS),
    %   AASHTO M 145, construction suitability advisory, batch CSV processing,
    %   borehole-to-analyzer inspection, and composite PDF/PNG report export.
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
        PresetDropDownLabel        matlab.ui.control.Label
        PresetDropDown             matlab.ui.control.DropDown
        TargetProjectDropDownLabel matlab.ui.control.Label
        TargetProjectDropDown      matlab.ui.control.DropDown
        RunButton                  matlab.ui.control.Button
        StatusLampLabel            matlab.ui.control.Label
        StatusLamp                 matlab.ui.control.Lamp

        TabGroup                   matlab.ui.container.TabGroup

        % Tab 1: Single-Sample Analyzer
        SingleSampleTab            matlab.ui.container.Tab
        SingleTabGrid              matlab.ui.container.GridLayout
        InputPanel                 matlab.ui.container.Panel
        InputGrid                  matlab.ui.container.GridLayout
        SampleActionGrid           matlab.ui.container.GridLayout
        ActiveSampleLabel          matlab.ui.control.Label
        ClearInputsButton          matlab.ui.control.Button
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

        PlotsPanel                 matlab.ui.container.Panel
        PlotsGrid                  matlab.ui.container.GridLayout
        GradationAxes              matlab.ui.control.UIAxes
        CasagrandeAxes             matlab.ui.control.UIAxes

        % Tab 2: Batch CSV Processor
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
        BatchPreviewPanel          matlab.ui.container.Panel
        BatchPreviewGrid           matlab.ui.container.GridLayout
        PreviewSampleKeyLabel      matlab.ui.control.Label
        PreviewSampleValueLabel    matlab.ui.control.Label
        PreviewReasonKeyLabel      matlab.ui.control.Label
        PreviewReasonValueLabel    matlab.ui.control.Label
        PreviewStabKeyLabel        matlab.ui.control.Label
        PreviewStabValueLabel      matlab.ui.control.Label

        % Tab 3: Construction Advisory & Report Export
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
    end

    properties (Access = private)
        ProjectRoot       char   = ''
        LastBatchFilePath char   = ''
        BatchResultsTable table  = table()
        BatchDisplayTable table  = table()
        BatchRawSamples   struct = struct([])
        SelectedBatchRow  double = 0
        LastGrad          struct = struct()
        LastAtt           struct = struct()
        LastUSCS          struct = struct()
        LastAASHTO        struct = struct()
        LastAdvice        struct = struct()
    end

    properties (Constant, Access = private)
        ACCENT_BLUE   = [0.00, 0.46, 0.66]
        ACCENT_CYAN   = [0.00, 0.58, 0.78]
        STATUS_GREEN  = [0.09, 0.64, 0.29]
        STATUS_AMBER  = [0.95, 0.70, 0.15]
        STATUS_RED    = [0.86, 0.15, 0.15]
        TEXT_WHITE    = [1.00, 1.00, 1.00]
        TEXT_CHARCOAL = [0.12, 0.14, 0.18]
    end

    % =====================================================================
    %                 PUBLIC PROGRAMMATIC API (BRIDGE & EXPORT)
    % =====================================================================
    methods (Access = public)

        function loadBatchCSV(app, filePath)
            % LOADBATCHCSV Process a CSV file via +io/importBatchCSV and populate Tab 2.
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
                if app.SelectedBatchRow < 1 || app.SelectedBatchRow > numel(rawSamples)
                    app.SelectedBatchRow = 1;
                end
                app.LoadToAnalyzerButton.Enable = 'on';
                app.updateBatchPreview(app.SelectedBatchRow);
            else
                app.SelectedBatchRow            = 0;
                app.LoadToAnalyzerButton.Enable = 'off';
                app.clearBatchPreview();
            end
        end

        function loadBoreholeIntoAnalyzer(app, rowIdx)
            % LOADBOREHOLEINTOANALYZER Populate Tab 1 & Tab 3 from a Batch CSV row.
            if isempty(app.BatchRawSamples) || rowIdx < 1 || rowIdx > numel(app.BatchRawSamples)
                error('BatchBridge:NoSelection', 'Select a borehole row in the batch table first.');
            end

            s = app.BatchRawSamples(rowIdx);
            app.SieveTable.Data  = app.toCellData(s.sieveTable, 3);
            app.PanEditField.Value = s.pan_g;
            app.LLTable.Data     = app.toCellData(s.llTable, 2);
            app.PLTable.Data     = app.toCellData(s.plTable, 1);

            isNP = isempty(s.llTable) || (isfield(s.att, 'isNonPlastic') && s.att.isNonPlastic && isempty(s.att.llBlows));
            app.setAtterbergControlsEnabled(~isNP);

            sampleStr = char(s.SampleID);
            app.ActiveSampleLabel.Text = sprintf('Active Sample: %s', sampleStr);
            app.SampleIDEditField.Value = sampleStr;
            app.DepthEditField.Value    = app.parseDepthFromSampleID(sampleStr);

            app.runAnalysis();
            app.TabGroup.SelectedTab = app.SingleSampleTab;
        end

        function reportData = buildReportData(app)
            % BUILDREPORTDATA Package current classification results & Tab 3 metadata.
            if isempty(fieldnames(app.LastAdvice))
                app.runAnalysis();
            end

            reportData.grad = app.LastGrad;
            reportData.att  = app.LastAtt;
            reportData.uscs = app.LastUSCS;
            reportData.aash = app.LastAASHTO;
            reportData.adv  = app.LastAdvice;

            notesVal = app.EngineerNotesTextArea.Value;
            if iscell(notesVal) || isstring(notesVal)
                notesStr = strjoin(string(notesVal), ' ');
            else
                notesStr = string(notesVal);
            end

            reportData.meta = struct( ...
                'projectName', app.ProjectNameEditField.Value, ...
                'sampleID',    app.SampleIDEditField.Value, ...
                'depth',       app.DepthEditField.Value, ...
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
            % LOADPRESETDATA Populate single-sample input controls from a preset.
            preset = io.loadPreset(presetName);
            app.SieveTable.Data  = app.toCellData(preset.sieveTable, 3);
            app.PanEditField.Value = preset.pan_g;
            app.LLTable.Data     = app.toCellData(preset.llTable, 2);
            app.PLTable.Data     = app.toCellData(preset.plTable, 1);

            isNP = isempty(preset.llTable) && isempty(preset.plTable);
            app.setAtterbergControlsEnabled(~isNP);

            presetStr = char(presetName);
            app.ActiveSampleLabel.Text  = sprintf('Active Sample: %s', presetStr);
            app.SampleIDEditField.Value = presetStr;
            app.DepthEditField.Value    = '';
        end

        function tf = hasPositiveSieveMass(app)
            % HASPOSITIVESIEVEMASS True when total sieve + pan mass exceeds 0 g.
            retained = app.extractNumericCol(app.SieveTable.Data, 3, 'Retained_g');
            tf = sum(max(0, retained), 'omitnan') + max(0, double(app.PanEditField.Value)) > 0;
        end

        function setAtterbergControlsEnabled(app, isEnabled)
            % SETATTERBERGCONTROLSENABLED Sync Non-Plastic checkbox and table enable states.
            app.NonPlasticCheckBox.Value = ~isEnabled;
            if isEnabled
                state = 'on';
            else
                state = 'off';
            end
            app.LLTable.Enable           = state;
            app.PLTable.Enable           = state;
            app.AddLLRowButton.Enable    = state;
            app.RemoveLLRowButton.Enable = state;
            app.AddPLRowButton.Enable    = state;
            app.RemovePLRowButton.Enable = state;
        end

        function runAnalysis(app)
            % RUNANALYSIS Validate inputs, execute +core solvers, and refresh UI.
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

            app.LastGrad   = grad;
            app.LastAtt    = att;
            app.LastUSCS   = uscs;
            app.LastAASHTO = aash;
            app.LastAdvice = adv;

            app.updateKPIPanels(grad, att, uscs, aash, adv);
            app.updateAdvisoryTab(uscs, aash, adv);
            ui.updatePlots(app.GradationAxes, app.CasagrandeAxes, grad, att, uscs);

            app.applyFlowCurveQualityStatus(att);
        end

        function applyFlowCurveQualityStatus(app, att)
            % APPLYFLOWCURVEQUALITYSTATUS Flag inverted or low-R^2 flow curves with amber lamp.
            hasLL      = ~isempty(att.llBlows);
            isInverted = hasLL && ~isnan(att.slope) && (att.slope >= 0);
            isPoorFit  = hasLL && ~isnan(att.R2)    && (att.R2 < 0.85);
            r2Sym      = ['R' char(178)];

            if isInverted
                app.StatusLamp.Color = app.STATUS_AMBER;
                app.AtterbergWarningLabel.Text = sprintf( ...
                    'Warning: Inverted LL flow curve (slope %.2f >= 0, %s = %.2f). Water content should decrease with blows.', ...
                    att.slope, r2Sym, att.R2);
            elseif isPoorFit
                app.StatusLamp.Color = app.STATUS_AMBER;
                app.AtterbergWarningLabel.Text = sprintf( ...
                    'Warning: Low flow-curve reliability (%s = %.3f < 0.85). Verify LL trial data.', ...
                    r2Sym, att.R2);
            else
                app.StatusLamp.Color = app.STATUS_GREEN;
                app.AtterbergWarningLabel.Text = '';
            end
        end

        function updateKPIPanels(app, grad, att, uscs, aash, adv)
            % UPDATEKPIPANELS Populate Tab 1 classification cards, metric grids, and badge pill.
            app.USCSSymbolLabel.Text = char(uscs.symbol);
            app.USCSNameLabel.Text   = sprintf('%s (%s)', char(uscs.name), char(uscs.soilType));

            app.AASHTOLabel.Text     = aash.fullCode;
            app.AASHTODescLabel.Text = char(aash.desc);

            badgeFg = app.getBadgeFontColor(adv.rating);
            app.SuitabilityProjectLabel.Text  = upper(char(adv.targetProject));
            app.SuitabilityLabel.Text         = char(adv.rating);
            app.SuitabilityLabel.BackgroundColor = adv.badgeColor;
            app.SuitabilityLabel.FontColor       = badgeFg;

            app.GravelMetricLabel.Text = sprintf('%% Gravel: %.1f%%', grad.gravelPct);
            app.SandMetricLabel.Text   = sprintf('%% Sand: %.1f%%', grad.sandPct);
            app.FinesMetricLabel.Text  = sprintf('%% Fines: %.1f%%', grad.finesPct);
            app.D10MetricLabel.Text    = ['D10: ' app.formatMetric(grad.D10, ' mm', '%.2f')];
            app.D30MetricLabel.Text    = ['D30: ' app.formatMetric(grad.D30, ' mm', '%.2f')];
            app.D60MetricLabel.Text    = ['D60: ' app.formatMetric(grad.D60, ' mm', '%.2f')];
            app.CuMetricLabel.Text     = ['Cu: '  app.formatMetric(grad.Cu,  '',    '%.2f')];
            app.CcMetricLabel.Text     = ['Cc: '  app.formatMetric(grad.Cc,  '',    '%.2f')];

            r2Label = ['R' char(178) ': '];
            if att.isNonPlastic && isempty(att.llBlows)
                app.LLMetricLabel.Text = 'LL: NP';
                app.PLMetricLabel.Text = 'PL: NP';
                app.PIMetricLabel.Text = 'PI: NP';
                app.R2MetricLabel.Text = [r2Label 'N/A'];
            else
                app.LLMetricLabel.Text = sprintf('LL: %.1f%%', att.LL);
                app.PLMetricLabel.Text = sprintf('PL: %.1f%%', att.PL);
                app.PIMetricLabel.Text = sprintf('PI: %.1f%%', att.PI);
                app.R2MetricLabel.Text = [r2Label app.formatMetric(att.R2, '', '%.4f')];
            end
        end

        function updateAdvisoryTab(app, uscs, aash, adv)
            % UPDATEADVISORYTAB Populate Tab 3 structured verdict banner & advisory rows.
            badgeFg = app.getBadgeFontColor(adv.rating);
            app.AdvisoryHeaderLabel.Text            = sprintf('%s  -  %s', char(adv.rating), char(adv.targetProject));
            app.AdvisoryHeaderLabel.BackgroundColor = adv.badgeColor;
            app.AdvisoryHeaderLabel.FontColor       = badgeFg;

            sampleID = strtrim(app.SampleIDEditField.Value);
            if isempty(sampleID)
                sampleID = 'Unspecified Sample';
            end
            app.AdvisoryContextLabel.Text = sprintf('Sample: %s   |   USCS: %s (%s)   |   AASHTO: %s', ...
                sampleID, char(uscs.symbol), char(uscs.name), aash.fullCode);

            app.AdvVerdictValueLabel.Text       = char(adv.rating);
            app.AdvReasonValueLabel.Text        = char(adv.reason);
            app.AdvDrainageValueLabel.Text      = char(adv.drainage);
            app.AdvSwellValueLabel.Text         = char(adv.swellHazard);
            app.AdvRollerValueLabel.Text        = char(adv.rollerType);
            app.AdvStabilizationValueLabel.Text = char(adv.stabilization);
            app.AdvStrengthValueLabel.Text      = char(adv.strengthEst);
        end

        function updateBatchSummaryStrip(app, summaryTbl)
            % UPDATEBATCHSUMMARYSTRIP Update live Suitable/Caution/Unsuitable count badges.
            ratings = string(summaryTbl.Suitability);
            nSuit   = sum(contains(ratings, 'SUITABLE') & ~contains(ratings, 'UNSUITABLE'));
            nCaut   = sum(contains(ratings, 'CAUTION'));
            nUnsuit = sum(contains(ratings, 'UNSUITABLE'));

            app.BatchStatusLabel.Text          = sprintf('Batch summary (%d samples):', height(summaryTbl));
            app.BatchSuitableCountLabel.Text   = sprintf('%d Suitable',   nSuit);
            app.BatchCautionCountLabel.Text    = sprintf('%d Caution',    nCaut);
            app.BatchUnsuitableCountLabel.Text = sprintf('%d Unsuitable', nUnsuit);
        end

        function updateBatchPreview(app, rowIdx)
            % UPDATEBATCHPREVIEW Show selected borehole's rationale & stabilization details.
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

        function handleError(app, ME)
            % HANDLEERROR Set StatusLamp to Red and display validation alert.
            app.StatusLamp.Color = app.STATUS_RED;
            uialert(app.UIFigure, ME.message, 'Input Validation Error');
        end

        function restoreFigureFocus(app)
            % RESTOREFIGUREFOCUS Keep UIFigure in front after native file dialogs.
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
            tok = regexp(char(sampleID), '(\d+(?:\.\d+)?)\s*m$', 'tokens', 'once');
            if isempty(tok)
                depthStr = '';
            else
                depthStr = tok{1};
            end
        end

        function dispTbl = buildBatchDisplayTable(summaryTbl)
            % BUILDBATCHDISPLAYTABLE Format NaN LL/PI values cleanly as "NP" for display.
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
            % TOCELLDATA Convert table inputs to cell arrays so uitable ColumnFormat applies cleanly.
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
            % EXTRACTNUMERICCOL Read numeric column from cell, table, or numeric matrix.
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
                app.loadPresetData(app.PresetDropDown.Value);
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function PresetDropDownValueChanged(app, ~)
            try
                app.loadPresetData(app.PresetDropDown.Value);
                app.runAnalysis();
            catch ME
                app.handleError(ME);
            end
        end

        function TargetProjectDropDownValueChanged(app, ~)
            try
                if app.hasPositiveSieveMass()
                    app.runAnalysis();
                end
                if ~isempty(app.LastBatchFilePath) && isfile(app.LastBatchFilePath)
                    app.loadBatchCSV(app.LastBatchFilePath);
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

        function NonPlasticCheckBoxValueChanged(app, ~)
            try
                isNP = app.NonPlasticCheckBox.Value;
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

                app.setAtterbergControlsEnabled(true);
                app.LLTable.Data = cell(3, 2);
                app.PLTable.Data = cell(2, 1);

                app.ActiveSampleLabel.Text     = 'Active Sample: Custom Manual Entry';
                app.SampleIDEditField.Value    = 'Custom Sample';
                app.DepthEditField.Value       = '';
                app.AtterbergWarningLabel.Text = '';
                app.StatusLamp.Color           = app.STATUS_GREEN;
            catch ME
                app.handleError(ME);
            end
        end

        function AddLLRowButtonPushed(app, ~)
            try
                app.LLTable.Data = app.appendBlankRow(app.LLTable.Data, 2);
            catch ME
                app.handleError(ME);
            end
        end

        function RemoveLLRowButtonPushed(app, ~)
            try
                app.LLTable.Data = app.trimLastRow(app.LLTable.Data);
            catch ME
                app.handleError(ME);
            end
        end

        function AddPLRowButtonPushed(app, ~)
            try
                app.PLTable.Data = app.appendBlankRow(app.PLTable.Data, 1);
            catch ME
                app.handleError(ME);
            end
        end

        function RemovePLRowButtonPushed(app, ~)
            try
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
                app.StatusLamp.Color = app.STATUS_GREEN;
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
                fileGuard = onCleanup(@() fclose(fid));

                fprintf(fid, 'SampleID,S_75,S_63,S_50,S_37_5,S_25,S_19,S_12_5,S_9_5,S_4_75,S_2_36,S_2_0,S_1_18,S_0_6,S_0_425,S_0_355,S_0_25,S_0_15,S_0_075,Pan_g,LL_N1,LL_W1,LL_N2,LL_W2,LL_N3,LL_W3,PL_W1,PL_W2\n');
                fprintf(fid, 'BH-01_1.5m,0,0,0,5,15,30,40,80,100,0,120,220,0,20,10,0,0,81,79,13,36.80,19,34.90,26,33.60,25.21,24.87\n');

                app.BatchStatusLabel.Text = sprintf('CSV template saved to: %s', outPath);
                app.StatusLamp.Color = app.STATUS_GREEN;
                uialert(app.UIFigure, sprintf('Batch CSV template saved to:\n%s', outPath), ...
                    'Template Saved', 'Icon', 'success');
            catch ME
                app.handleError(ME);
            end
        end

        function CSVHelpButtonPushed(app, ~)
            try
                msg = sprintf([ ...
                    'Required CSV Column Order (28 columns):\n' ...
                    '1. SampleID  (e.g., BH-01_1.5m)\n' ...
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
                app.StatusLamp.Color = app.STATUS_GREEN;
                uialert(app.UIFigure, sprintf('Batch results saved to:\n%s', outPath), ...
                    'Batch Export Complete', 'Icon', 'success');
            catch ME
                app.handleError(ME);
            end
        end

        function ExportReportButtonPushed(app, ~)
            try
                defaultOut = fullfile(app.ProjectRoot, 'SoilClassificationReport.pdf');
                [fileName, folderPath] = uiputfile( ...
                    {'*.pdf', 'PDF Report (*.pdf)'; '*.png', 'PNG Image (*.png)'}, ...
                    'Export Lab Report', ...
                    defaultOut);
                app.restoreFigureFocus();

                if isequal(fileName, 0)
                    return;
                end

                outPath = fullfile(folderPath, fileName);
                reportData = app.buildReportData();
                io.exportLabReport(reportData, outPath);
                app.ExportStatusLabel.Text = sprintf('Last exported report: %s', outPath);
                app.StatusLamp.Color = app.STATUS_GREEN;
                uialert(app.UIFigure, sprintf('Lab report exported to:\n%s', outPath), ...
                    'Report Export Complete', 'Icon', 'success');
            catch ME
                app.handleError(ME);
            end
        end

    end

    % =====================================================================
    %                  COMPONENT INITIALIZATION & LAYOUT
    % =====================================================================
    methods (Access = private)

        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [80, 60, 1360, 860];
            app.UIFigure.Name = 'SoilClassifierApp - Geotechnical Soil Classification & Decision Support';
            app.UIFigure.AutoResizeChildren = 'off';

            app.MainGrid = uigridlayout(app.UIFigure, [2, 1]);
            app.MainGrid.RowHeight   = {76, '1x'};
            app.MainGrid.ColumnWidth = {'1x'};
            app.MainGrid.Padding     = [10, 10, 10, 10];
            app.MainGrid.RowSpacing  = 8;

            app.createHeaderBar();

            app.TabGroup = uitabgroup(app.MainGrid);
            app.TabGroup.Layout.Row    = 2;
            app.TabGroup.Layout.Column = 1;

            app.createSingleSampleTab();
            app.createBatchCSVTab();
            app.createAdvisoryTab();

            app.UIFigure.Visible = 'on';
        end

        function createHeaderBar(app)
            app.HeaderPanel = uipanel(app.MainGrid);
            app.HeaderPanel.Layout.Row    = 1;
            app.HeaderPanel.Layout.Column = 1;

            app.HeaderGrid = uigridlayout(app.HeaderPanel, [2, 5]);
            app.HeaderGrid.RowHeight     = {20, 34};
            app.HeaderGrid.ColumnWidth   = {'1.4x', 210, 220, 210, 68};
            app.HeaderGrid.Padding       = [12, 8, 12, 8];
            app.HeaderGrid.ColumnSpacing = 12;
            app.HeaderGrid.RowSpacing    = 2;

            app.TitleLabel = uilabel(app.HeaderGrid);
            app.TitleLabel.Text          = 'Geotechnical Soil Classification & Decision Support System';
            app.TitleLabel.FontSize      = 15;
            app.TitleLabel.FontWeight    = 'bold';
            app.TitleLabel.Layout.Row    = 1;
            app.TitleLabel.Layout.Column = 1;

            app.SubtitleLabel = uilabel(app.HeaderGrid);
            app.SubtitleLabel.Text          = 'ASTM D2487 (USCS)  |  AASHTO M 145  |  Construction Suitability Advisory';
            app.SubtitleLabel.FontSize      = 11;
            app.SubtitleLabel.Layout.Row    = 2;
            app.SubtitleLabel.Layout.Column = 1;

            app.PresetDropDownLabel = uilabel(app.HeaderGrid);
            app.PresetDropDownLabel.Text          = 'Demo Preset';
            app.PresetDropDownLabel.FontWeight    = 'bold';
            app.PresetDropDownLabel.FontSize      = 11;
            app.PresetDropDownLabel.Layout.Row    = 1;
            app.PresetDropDownLabel.Layout.Column = 2;

            app.PresetDropDown = uidropdown(app.HeaderGrid);
            app.PresetDropDown.Items           = { ...
                'Sand with Silt (SP-SM)', ...
                'High-Plasticity Clay (CH)', ...
                'Well-Graded Gravel (GW)'};
            app.PresetDropDown.Value           = 'Sand with Silt (SP-SM)';
            app.PresetDropDown.ValueChangedFcn = createCallbackFcn(app, @PresetDropDownValueChanged, true);
            app.PresetDropDown.Layout.Row      = 2;
            app.PresetDropDown.Layout.Column   = 2;

            app.TargetProjectDropDownLabel = uilabel(app.HeaderGrid);
            app.TargetProjectDropDownLabel.Text          = 'Target Construction Project';
            app.TargetProjectDropDownLabel.FontWeight    = 'bold';
            app.TargetProjectDropDownLabel.FontSize      = 11;
            app.TargetProjectDropDownLabel.Layout.Row    = 1;
            app.TargetProjectDropDownLabel.Layout.Column = 3;

            app.TargetProjectDropDown = uidropdown(app.HeaderGrid);
            app.TargetProjectDropDown.Items           = { ...
                'Highway Subgrade', ...
                'Shallow Building Foundation', ...
                'Retaining Wall Backfill', ...
                'Earth Dam / Pond Liner'};
            app.TargetProjectDropDown.Value           = 'Highway Subgrade';
            app.TargetProjectDropDown.ValueChangedFcn = createCallbackFcn(app, @TargetProjectDropDownValueChanged, true);
            app.TargetProjectDropDown.Layout.Row      = 2;
            app.TargetProjectDropDown.Layout.Column   = 3;

            app.RunButton = uibutton(app.HeaderGrid, 'push');
            app.RunButton.Text            = 'Run Classification & Advice';
            app.RunButton.FontWeight      = 'bold';
            app.RunButton.FontSize        = 12;
            app.RunButton.BackgroundColor = app.ACCENT_BLUE;
            app.RunButton.FontColor       = app.TEXT_WHITE;
            app.RunButton.ButtonPushedFcn = createCallbackFcn(app, @RunButtonPushed, true);
            app.RunButton.Layout.Row      = [1, 2];
            app.RunButton.Layout.Column   = 4;

            app.StatusLampLabel = uilabel(app.HeaderGrid);
            app.StatusLampLabel.Text                = 'Status';
            app.StatusLampLabel.FontWeight          = 'bold';
            app.StatusLampLabel.FontSize            = 11;
            app.StatusLampLabel.HorizontalAlignment = 'center';
            app.StatusLampLabel.Layout.Row          = 1;
            app.StatusLampLabel.Layout.Column       = 5;

            app.StatusLamp = uilamp(app.HeaderGrid);
            app.StatusLamp.Color         = app.STATUS_GREEN;
            app.StatusLamp.Layout.Row    = 2;
            app.StatusLamp.Layout.Column = 5;
        end

        function createSingleSampleTab(app)
            app.SingleSampleTab = uitab(app.TabGroup);
            app.SingleSampleTab.Title = '1. Single-Sample Analyzer';

            app.SingleTabGrid = uigridlayout(app.SingleSampleTab, [1, 2]);
            app.SingleTabGrid.ColumnWidth   = {410, '1x'};
            app.SingleTabGrid.RowHeight     = {'1x'};
            app.SingleTabGrid.Padding       = [10, 10, 10, 10];
            app.SingleTabGrid.ColumnSpacing = 10;

            % --- Left Panel: Laboratory Input Tables ---
            app.InputPanel = uipanel(app.SingleTabGrid);
            app.InputPanel.Title         = 'Laboratory Test Inputs';
            app.InputPanel.FontWeight    = 'bold';
            app.InputPanel.Layout.Row    = 1;
            app.InputPanel.Layout.Column = 1;

            app.InputGrid = uigridlayout(app.InputPanel, [9, 1]);
            app.InputGrid.RowHeight   = {26, 18, '2.3x', 28, 22, 24, '1.0x', 24, '0.85x'};
            app.InputGrid.ColumnWidth = {'1x'};
            app.InputGrid.Padding     = [8, 8, 8, 8];
            app.InputGrid.RowSpacing  = 5;

            app.SampleActionGrid = uigridlayout(app.InputGrid, [1, 2]);
            app.SampleActionGrid.ColumnWidth   = {'1x', 96};
            app.SampleActionGrid.RowHeight     = {'1x'};
            app.SampleActionGrid.Padding       = [0, 0, 0, 0];
            app.SampleActionGrid.ColumnSpacing = 6;
            app.SampleActionGrid.Layout.Row    = 1;
            app.SampleActionGrid.Layout.Column = 1;

            app.ActiveSampleLabel = uilabel(app.SampleActionGrid);
            app.ActiveSampleLabel.Text          = 'Active Sample: Sand with Silt (SP-SM)';
            app.ActiveSampleLabel.FontWeight    = 'bold';
            app.ActiveSampleLabel.FontSize      = 11;
            app.ActiveSampleLabel.FontColor     = app.ACCENT_CYAN;
            app.ActiveSampleLabel.Layout.Row    = 1;
            app.ActiveSampleLabel.Layout.Column = 1;

            app.ClearInputsButton = uibutton(app.SampleActionGrid, 'push');
            app.ClearInputsButton.Text            = 'Clear Inputs';
            app.ClearInputsButton.ButtonPushedFcn = createCallbackFcn(app, @ClearInputsButtonPushed, true);
            app.ClearInputsButton.Layout.Row      = 1;
            app.ClearInputsButton.Layout.Column   = 2;

            app.SieveTableLabel = uilabel(app.InputGrid);
            app.SieveTableLabel.Text          = 'Sieve Analysis (g retained)';
            app.SieveTableLabel.FontWeight    = 'bold';
            app.SieveTableLabel.Layout.Row    = 2;
            app.SieveTableLabel.Layout.Column = 1;

            app.SieveTable = uitable(app.InputGrid);
            app.SieveTable.ColumnName     = {'Sieve', 'Opening (mm)', 'Retained (g)'};
            app.SieveTable.ColumnFormat   = {'char', 'shortg', 'shortg'};
            app.SieveTable.ColumnEditable = [false, true, true];
            app.SieveTable.RowName        = {};
            app.SieveTable.ColumnWidth    = {'1x', '1x', '1x'};
            app.SieveTable.Layout.Row     = 3;
            app.SieveTable.Layout.Column  = 1;

            app.PanGrid = uigridlayout(app.InputGrid, [1, 2]);
            app.PanGrid.ColumnWidth   = {90, '1x'};
            app.PanGrid.RowHeight     = {'1x'};
            app.PanGrid.Padding       = [0, 0, 0, 0];
            app.PanGrid.Layout.Row    = 4;
            app.PanGrid.Layout.Column = 1;

            app.PanEditFieldLabel = uilabel(app.PanGrid);
            app.PanEditFieldLabel.Text          = 'Pan (g):';
            app.PanEditFieldLabel.FontWeight    = 'bold';
            app.PanEditFieldLabel.Layout.Row    = 1;
            app.PanEditFieldLabel.Layout.Column = 1;

            app.PanEditField = uieditfield(app.PanGrid, 'numeric');
            app.PanEditField.ValueDisplayFormat = '%.2f';
            app.PanEditField.Layout.Row         = 1;
            app.PanEditField.Layout.Column      = 2;

            app.NonPlasticCheckBox = uicheckbox(app.InputGrid);
            app.NonPlasticCheckBox.Text            = 'Non-Plastic (NP) Soil';
            app.NonPlasticCheckBox.FontWeight      = 'bold';
            app.NonPlasticCheckBox.ValueChangedFcn = createCallbackFcn(app, @NonPlasticCheckBoxValueChanged, true);
            app.NonPlasticCheckBox.Layout.Row      = 5;
            app.NonPlasticCheckBox.Layout.Column   = 1;

            app.LLHeaderGrid = uigridlayout(app.InputGrid, [1, 3]);
            app.LLHeaderGrid.ColumnWidth   = {'1x', 62, 62};
            app.LLHeaderGrid.RowHeight     = {'1x'};
            app.LLHeaderGrid.Padding       = [0, 0, 0, 0];
            app.LLHeaderGrid.ColumnSpacing = 6;
            app.LLHeaderGrid.Layout.Row    = 6;
            app.LLHeaderGrid.Layout.Column = 1;

            app.LLTableLabel = uilabel(app.LLHeaderGrid);
            app.LLTableLabel.Text          = 'Liquid Limit Trials';
            app.LLTableLabel.FontWeight    = 'bold';
            app.LLTableLabel.Layout.Row    = 1;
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
            app.LLTable.ColumnName     = {'Blows', 'WaterContent (%)'};
            app.LLTable.ColumnFormat   = {'shortg', 'bank'};
            app.LLTable.ColumnEditable = [true, true];
            app.LLTable.RowName        = {};
            app.LLTable.ColumnWidth    = {'1x', '1x'};
            app.LLTable.Layout.Row     = 7;
            app.LLTable.Layout.Column  = 1;

            app.PLHeaderGrid = uigridlayout(app.InputGrid, [1, 3]);
            app.PLHeaderGrid.ColumnWidth   = {'1x', 62, 62};
            app.PLHeaderGrid.RowHeight     = {'1x'};
            app.PLHeaderGrid.Padding       = [0, 0, 0, 0];
            app.PLHeaderGrid.ColumnSpacing = 6;
            app.PLHeaderGrid.Layout.Row    = 8;
            app.PLHeaderGrid.Layout.Column = 1;

            app.PLTableLabel = uilabel(app.PLHeaderGrid);
            app.PLTableLabel.Text          = 'Plastic Limit Trials';
            app.PLTableLabel.FontWeight    = 'bold';
            app.PLTableLabel.Layout.Row    = 1;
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
            app.PLTable.ColumnName     = {'WaterContent (%)'};
            app.PLTable.ColumnFormat   = {'bank'};
            app.PLTable.ColumnEditable = true;
            app.PLTable.RowName        = {};
            app.PLTable.ColumnWidth    = {'1x'};
            app.PLTable.Layout.Row     = 9;
            app.PLTable.Layout.Column  = 1;

            % --- Right Side: KPI Cards + Plots ---
            app.RightGrid = uigridlayout(app.SingleTabGrid, [2, 1]);
            app.RightGrid.RowHeight     = {228, '1x'};
            app.RightGrid.ColumnWidth   = {'1x'};
            app.RightGrid.Padding       = [0, 0, 0, 0];
            app.RightGrid.RowSpacing    = 10;
            app.RightGrid.Layout.Row    = 1;
            app.RightGrid.Layout.Column = 2;

            app.createKPIPanels();
            app.createPlotsPanel();
        end

        function createKPIPanels(app)
            app.KPIGrid = uigridlayout(app.RightGrid, [2, 3]);
            app.KPIGrid.RowHeight     = {'1x', '1.2x'};
            app.KPIGrid.ColumnWidth   = {'1x', '1x', '1x'};
            app.KPIGrid.Padding       = [0, 0, 0, 0];
            app.KPIGrid.RowSpacing    = 8;
            app.KPIGrid.ColumnSpacing = 8;
            app.KPIGrid.Layout.Row    = 1;
            app.KPIGrid.Layout.Column = 1;

            % USCS Card
            app.USCSPanel = uipanel(app.KPIGrid);
            app.USCSPanel.Title         = 'USCS Classification';
            app.USCSPanel.FontWeight    = 'bold';
            app.USCSPanel.Layout.Row    = 1;
            app.USCSPanel.Layout.Column = 1;

            app.USCSGrid = uigridlayout(app.USCSPanel, [2, 1]);
            app.USCSGrid.RowHeight  = {32, '1x'};
            app.USCSGrid.Padding    = [10, 6, 10, 6];
            app.USCSGrid.RowSpacing = 2;

            app.USCSSymbolLabel = uilabel(app.USCSGrid);
            app.USCSSymbolLabel.Text          = '--';
            app.USCSSymbolLabel.FontSize      = 22;
            app.USCSSymbolLabel.FontWeight    = 'bold';
            app.USCSSymbolLabel.FontColor     = app.ACCENT_CYAN;
            app.USCSSymbolLabel.Layout.Row    = 1;
            app.USCSSymbolLabel.Layout.Column = 1;

            app.USCSNameLabel = uilabel(app.USCSGrid);
            app.USCSNameLabel.Text              = 'Run classification to compute';
            app.USCSNameLabel.WordWrap          = 'on';
            app.USCSNameLabel.VerticalAlignment = 'top';
            app.USCSNameLabel.Layout.Row        = 2;
            app.USCSNameLabel.Layout.Column     = 1;

            % AASHTO Card
            app.AASHTOPanel = uipanel(app.KPIGrid);
            app.AASHTOPanel.Title         = 'AASHTO Classification';
            app.AASHTOPanel.FontWeight    = 'bold';
            app.AASHTOPanel.Layout.Row    = 1;
            app.AASHTOPanel.Layout.Column = 2;

            app.AASHTOGrid = uigridlayout(app.AASHTOPanel, [2, 1]);
            app.AASHTOGrid.RowHeight  = {32, '1x'};
            app.AASHTOGrid.Padding    = [10, 6, 10, 6];
            app.AASHTOGrid.RowSpacing = 2;

            app.AASHTOLabel = uilabel(app.AASHTOGrid);
            app.AASHTOLabel.Text          = '--';
            app.AASHTOLabel.FontSize      = 22;
            app.AASHTOLabel.FontWeight    = 'bold';
            app.AASHTOLabel.FontColor     = app.ACCENT_CYAN;
            app.AASHTOLabel.Layout.Row    = 1;
            app.AASHTOLabel.Layout.Column = 1;

            app.AASHTODescLabel = uilabel(app.AASHTOGrid);
            app.AASHTODescLabel.Text              = 'Group & Group Index';
            app.AASHTODescLabel.WordWrap          = 'on';
            app.AASHTODescLabel.VerticalAlignment = 'top';
            app.AASHTODescLabel.Layout.Row        = 2;
            app.AASHTODescLabel.Layout.Column     = 1;

            % Suitability Verdict Pill Card (Dark-theme-safe uilabel badge)
            app.SuitabilityPanel = uipanel(app.KPIGrid);
            app.SuitabilityPanel.Title         = 'Suitability Verdict';
            app.SuitabilityPanel.FontWeight    = 'bold';
            app.SuitabilityPanel.Layout.Row    = 1;
            app.SuitabilityPanel.Layout.Column = 3;

            app.SuitabilityGrid = uigridlayout(app.SuitabilityPanel, [2, 1]);
            app.SuitabilityGrid.RowHeight  = {18, '1x'};
            app.SuitabilityGrid.Padding    = [10, 6, 10, 6];
            app.SuitabilityGrid.RowSpacing = 4;

            app.SuitabilityProjectLabel = uilabel(app.SuitabilityGrid);
            app.SuitabilityProjectLabel.Text                = 'HIGHWAY SUBGRADE';
            app.SuitabilityProjectLabel.FontSize            = 10;
            app.SuitabilityProjectLabel.FontWeight          = 'bold';
            app.SuitabilityProjectLabel.HorizontalAlignment = 'center';
            app.SuitabilityProjectLabel.Layout.Row          = 1;
            app.SuitabilityProjectLabel.Layout.Column       = 1;

            app.SuitabilityLabel = uilabel(app.SuitabilityGrid);
            app.SuitabilityLabel.Text                = '--';
            app.SuitabilityLabel.FontSize            = 14;
            app.SuitabilityLabel.FontWeight          = 'bold';
            app.SuitabilityLabel.BackgroundColor     = app.STATUS_GREEN;
            app.SuitabilityLabel.FontColor           = app.TEXT_WHITE;
            app.SuitabilityLabel.HorizontalAlignment = 'center';
            app.SuitabilityLabel.VerticalAlignment   = 'center';
            app.SuitabilityLabel.WordWrap            = 'on';
            app.SuitabilityLabel.Layout.Row          = 2;
            app.SuitabilityLabel.Layout.Column       = 1;

            % Gradation Metrics Card
            app.GradationMetricsPanel = uipanel(app.KPIGrid);
            app.GradationMetricsPanel.Title         = 'Gradation Metrics';
            app.GradationMetricsPanel.FontWeight    = 'bold';
            app.GradationMetricsPanel.Layout.Row    = 2;
            app.GradationMetricsPanel.Layout.Column = [1, 2];

            app.GradationMetricsGrid = uigridlayout(app.GradationMetricsPanel, [2, 4]);
            app.GradationMetricsGrid.Padding       = [10, 8, 10, 8];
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

            % Atterberg Limits Card + Flow-Curve Reliability Warning
            app.AtterbergMetricsPanel = uipanel(app.KPIGrid);
            app.AtterbergMetricsPanel.Title         = 'Atterberg Limits';
            app.AtterbergMetricsPanel.FontWeight    = 'bold';
            app.AtterbergMetricsPanel.Layout.Row    = 2;
            app.AtterbergMetricsPanel.Layout.Column = 3;

            app.AtterbergMetricsGrid = uigridlayout(app.AtterbergMetricsPanel, [3, 2]);
            app.AtterbergMetricsGrid.RowHeight     = {22, 22, '1x'};
            app.AtterbergMetricsGrid.Padding       = [10, 6, 10, 6];
            app.AtterbergMetricsGrid.ColumnSpacing = 8;
            app.AtterbergMetricsGrid.RowSpacing    = 2;

            app.LLMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 1, 1, 'LL: --');
            app.PLMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 1, 2, 'PL: --');
            app.PIMetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 2, 1, 'PI: --');
            app.R2MetricLabel = app.makeMetricLabel(app.AtterbergMetricsGrid, 2, 2, ['R' char(178) ': --']);

            app.AtterbergWarningLabel = uilabel(app.AtterbergMetricsGrid);
            app.AtterbergWarningLabel.Text          = '';
            app.AtterbergWarningLabel.FontSize      = 10;
            app.AtterbergWarningLabel.FontWeight    = 'bold';
            app.AtterbergWarningLabel.FontColor     = app.STATUS_AMBER;
            app.AtterbergWarningLabel.WordWrap      = 'on';
            app.AtterbergWarningLabel.Layout.Row    = 3;
            app.AtterbergWarningLabel.Layout.Column = [1, 2];
        end

        function createPlotsPanel(app)
            app.PlotsPanel = uipanel(app.RightGrid);
            app.PlotsPanel.Title         = 'Geotechnical Plots';
            app.PlotsPanel.FontWeight    = 'bold';
            app.PlotsPanel.Layout.Row    = 2;
            app.PlotsPanel.Layout.Column = 1;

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
            app.BatchCSVTab.Title = '2. Batch CSV Processor';

            app.BatchTabGrid = uigridlayout(app.BatchCSVTab, [4, 1]);
            app.BatchTabGrid.RowHeight   = {38, '1.45x', 44, 130};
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
            app.BatchToolbarGrid.Layout.Column = 1;

            app.ImportCSVButton = uibutton(app.BatchToolbarGrid, 'push');
            app.ImportCSVButton.Text            = 'Import CSV...';
            app.ImportCSVButton.FontWeight      = 'bold';
            app.ImportCSVButton.BackgroundColor = app.ACCENT_BLUE;
            app.ImportCSVButton.FontColor       = app.TEXT_WHITE;
            app.ImportCSVButton.ButtonPushedFcn = createCallbackFcn(app, @ImportCSVButtonPushed, true);
            app.ImportCSVButton.Layout.Row      = 1;
            app.ImportCSVButton.Layout.Column   = 1;

            app.DownloadTemplateButton = uibutton(app.BatchToolbarGrid, 'push');
            app.DownloadTemplateButton.Text            = 'Download CSV Template';
            app.DownloadTemplateButton.ButtonPushedFcn = createCallbackFcn(app, @DownloadTemplateButtonPushed, true);
            app.DownloadTemplateButton.Layout.Row      = 1;
            app.DownloadTemplateButton.Layout.Column   = 2;

            app.CSVHelpButton = uibutton(app.BatchToolbarGrid, 'push');
            app.CSVHelpButton.Text            = 'CSV Format Help';
            app.CSVHelpButton.ButtonPushedFcn = createCallbackFcn(app, @CSVHelpButtonPushed, true);
            app.CSVHelpButton.Layout.Row      = 1;
            app.CSVHelpButton.Layout.Column   = 3;

            app.BatchFileLabel = uilabel(app.BatchToolbarGrid);
            app.BatchFileLabel.Text          = 'No CSV loaded (default: data/sample_borehole_batch.csv).';
            app.BatchFileLabel.Layout.Row    = 1;
            app.BatchFileLabel.Layout.Column = 4;

            app.LoadToAnalyzerButton = uibutton(app.BatchToolbarGrid, 'push');
            app.LoadToAnalyzerButton.Text            = 'Load Selected Row into Analyzer';
            app.LoadToAnalyzerButton.FontWeight      = 'bold';
            app.LoadToAnalyzerButton.BackgroundColor = app.ACCENT_BLUE;
            app.LoadToAnalyzerButton.FontColor       = app.TEXT_WHITE;
            app.LoadToAnalyzerButton.Enable          = 'off';
            app.LoadToAnalyzerButton.ButtonPushedFcn = createCallbackFcn(app, @LoadToAnalyzerButtonPushed, true);
            app.LoadToAnalyzerButton.Layout.Row      = 1;
            app.LoadToAnalyzerButton.Layout.Column   = 5;

            app.ExportBatchButton = uibutton(app.BatchToolbarGrid, 'push');
            app.ExportBatchButton.Text            = 'Export Batch Results (.csv)';
            app.ExportBatchButton.FontWeight      = 'bold';
            app.ExportBatchButton.Enable          = 'off';
            app.ExportBatchButton.ButtonPushedFcn = createCallbackFcn(app, @ExportBatchButtonPushed, true);
            app.ExportBatchButton.Layout.Row      = 1;
            app.ExportBatchButton.Layout.Column   = 6;

            % Results Table
            app.BatchTable = uitable(app.BatchTabGrid);
            app.BatchTable.ColumnName            = {'Sample ID', 'USCS', 'Soil Name', 'AASHTO', 'LL (%)', 'PI (%)', 'Suitability', 'Recommended Roller'};
            app.BatchTable.ColumnSortable        = true;
            app.BatchTable.ColumnEditable        = false;
            app.BatchTable.RowName               = 'numbered';
            app.BatchTable.CellSelectionCallback = createCallbackFcn(app, @BatchTableCellSelection, true);
            app.BatchTable.Layout.Row            = 2;
            app.BatchTable.Layout.Column         = 1;

            % Batch Summary Strip
            app.BatchSummaryPanel = uipanel(app.BatchTabGrid);
            app.BatchSummaryPanel.Layout.Row    = 3;
            app.BatchSummaryPanel.Layout.Column = 1;

            app.BatchSummaryGrid = uigridlayout(app.BatchSummaryPanel, [1, 4]);
            app.BatchSummaryGrid.ColumnWidth   = {'1x', 135, 135, 135};
            app.BatchSummaryGrid.RowHeight     = {'1x'};
            app.BatchSummaryGrid.Padding       = [10, 6, 10, 6];
            app.BatchSummaryGrid.ColumnSpacing = 10;

            app.BatchStatusLabel = uilabel(app.BatchSummaryGrid);
            app.BatchStatusLabel.Text          = 'Ready to import borehole batch CSV data.';
            app.BatchStatusLabel.FontWeight    = 'bold';
            app.BatchStatusLabel.Layout.Row    = 1;
            app.BatchStatusLabel.Layout.Column = 1;

            app.BatchSuitableCountLabel   = app.makeCountPill(app.BatchSummaryGrid, 2, '0 Suitable',   app.STATUS_GREEN, app.TEXT_WHITE);
            app.BatchCautionCountLabel    = app.makeCountPill(app.BatchSummaryGrid, 3, '0 Caution',    app.STATUS_AMBER, app.TEXT_CHARCOAL);
            app.BatchUnsuitableCountLabel = app.makeCountPill(app.BatchSummaryGrid, 4, '0 Unsuitable', app.STATUS_RED,   app.TEXT_WHITE);

            % Selected Borehole Preview Panel
            app.BatchPreviewPanel = uipanel(app.BatchTabGrid);
            app.BatchPreviewPanel.Title         = 'Selected Borehole Preview';
            app.BatchPreviewPanel.FontWeight    = 'bold';
            app.BatchPreviewPanel.Layout.Row    = 4;
            app.BatchPreviewPanel.Layout.Column = 1;

            app.BatchPreviewGrid = uigridlayout(app.BatchPreviewPanel, [3, 2]);
            app.BatchPreviewGrid.ColumnWidth   = {175, '1x'};
            app.BatchPreviewGrid.RowHeight     = {22, '1x', '1x'};
            app.BatchPreviewGrid.Padding       = [12, 8, 12, 8];
            app.BatchPreviewGrid.RowSpacing    = 4;
            app.BatchPreviewGrid.ColumnSpacing = 10;

            [app.PreviewSampleKeyLabel, app.PreviewSampleValueLabel] = app.makeAdvisoryRow(app.BatchPreviewGrid, 1, 'Selected Borehole:');
            [app.PreviewReasonKeyLabel, app.PreviewReasonValueLabel] = app.makeAdvisoryRow(app.BatchPreviewGrid, 2, 'Engineering Rationale:');
            [app.PreviewStabKeyLabel,   app.PreviewStabValueLabel]   = app.makeAdvisoryRow(app.BatchPreviewGrid, 3, 'Stabilization Strategy:');
        end

        function createAdvisoryTab(app)
            app.AdvisoryTab = uitab(app.TabGroup);
            app.AdvisoryTab.Title = '3. Construction Advisory & Report Export';

            app.AdvisoryTabGrid = uigridlayout(app.AdvisoryTab, [4, 1]);
            app.AdvisoryTabGrid.RowHeight   = {72, '1.2x', '1.05x', 40};
            app.AdvisoryTabGrid.ColumnWidth = {'1x'};
            app.AdvisoryTabGrid.Padding     = [12, 12, 12, 12];
            app.AdvisoryTabGrid.RowSpacing  = 10;

            % Top Verdict Banner (Dark-theme-safe uilabel banner)
            app.AdvisoryBannerPanel = uipanel(app.AdvisoryTabGrid);
            app.AdvisoryBannerPanel.Layout.Row    = 1;
            app.AdvisoryBannerPanel.Layout.Column = 1;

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
            app.AdvisoryHeaderLabel.Layout.Column       = 1;

            app.AdvisoryContextLabel = uilabel(app.AdvisoryBannerGrid);
            app.AdvisoryContextLabel.Text                = '--';
            app.AdvisoryContextLabel.FontSize            = 11;
            app.AdvisoryContextLabel.FontWeight          = 'bold';
            app.AdvisoryContextLabel.HorizontalAlignment = 'center';
            app.AdvisoryContextLabel.Layout.Row          = 2;
            app.AdvisoryContextLabel.Layout.Column       = 1;

            % Structured Advisory Grid
            app.AdvisoryDetailsPanel = uipanel(app.AdvisoryTabGrid);
            app.AdvisoryDetailsPanel.Title         = 'Structured Engineering Advisory';
            app.AdvisoryDetailsPanel.FontWeight    = 'bold';
            app.AdvisoryDetailsPanel.Layout.Row    = 2;
            app.AdvisoryDetailsPanel.Layout.Column = 1;

            app.AdvisoryDetailsGrid = uigridlayout(app.AdvisoryDetailsPanel, [7, 2]);
            app.AdvisoryDetailsGrid.ColumnWidth   = {230, '1x'};
            app.AdvisoryDetailsGrid.RowHeight     = {'1x', '1.3x', '1x', '1x', '1x', '1.2x', '1x'};
            app.AdvisoryDetailsGrid.Padding       = [14, 8, 14, 8];
            app.AdvisoryDetailsGrid.RowSpacing    = 5;
            app.AdvisoryDetailsGrid.ColumnSpacing = 12;

            [app.AdvVerdictKeyLabel,       app.AdvVerdictValueLabel]       = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 1, 'Verdict:');
            [app.AdvReasonKeyLabel,        app.AdvReasonValueLabel]        = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 2, 'Engineering Rationale:');
            [app.AdvDrainageKeyLabel,      app.AdvDrainageValueLabel]      = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 3, 'Drainage / Permeability:');
            [app.AdvSwellKeyLabel,         app.AdvSwellValueLabel]         = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 4, 'Shrink-Swell Hazard:');
            [app.AdvRollerKeyLabel,        app.AdvRollerValueLabel]        = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 5, 'Recommended Compaction Roller:');
            [app.AdvStabilizationKeyLabel, app.AdvStabilizationValueLabel] = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 6, 'Stabilization Strategy:');
            [app.AdvStrengthKeyLabel,      app.AdvStrengthValueLabel]      = app.makeAdvisoryRow(app.AdvisoryDetailsGrid, 7, 'Estimated Shear Strength:');

            % Sample Metadata & Engineer Notes
            app.MetadataNotesPanel = uipanel(app.AdvisoryTabGrid);
            app.MetadataNotesPanel.Title         = 'Sample Metadata & Engineer Notes';
            app.MetadataNotesPanel.FontWeight    = 'bold';
            app.MetadataNotesPanel.Layout.Row    = 3;
            app.MetadataNotesPanel.Layout.Column = 1;

            app.MetadataNotesGrid = uigridlayout(app.MetadataNotesPanel, [3, 4]);
            app.MetadataNotesGrid.ColumnWidth   = {145, '1x', 120, '1x'};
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
            app.SampleIDLabel.Text          = 'Sample / Borehole ID:';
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
            app.DepthEditField.Value         = '';
            app.DepthEditField.Placeholder   = 'e.g., 1.5';
            app.DepthEditField.Layout.Row    = 2;
            app.DepthEditField.Layout.Column = 2;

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
            app.ExportBarGrid.Layout.Column = 1;

            app.ExportStatusLabel = uilabel(app.ExportBarGrid);
            app.ExportStatusLabel.Text          = 'Ready to export composite light-mode laboratory report (PDF or PNG).';
            app.ExportStatusLabel.Layout.Row    = 1;
            app.ExportStatusLabel.Layout.Column = 1;

            app.ExportReportButton = uibutton(app.ExportBarGrid, 'push');
            app.ExportReportButton.Text            = 'Export Lab Report (PDF/PNG)';
            app.ExportReportButton.FontWeight      = 'bold';
            app.ExportReportButton.FontSize        = 12;
            app.ExportReportButton.BackgroundColor = app.ACCENT_BLUE;
            app.ExportReportButton.FontColor       = app.TEXT_WHITE;
            app.ExportReportButton.ButtonPushedFcn = createCallbackFcn(app, @ExportReportButtonPushed, true);
            app.ExportReportButton.Layout.Row      = 1;
            app.ExportReportButton.Layout.Column   = 2;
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
            % Delete UIFigure when app is deleted.
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end

    end
end
