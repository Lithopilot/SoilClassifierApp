function uiHandles = buildExplorerPanel(parentGrid, presetItems, cb)
% BUILDEXPLORERPANEL Constructs the Tier 1 Soil Explorer workspace panel
%   inside parentGrid (Row 2, Column 1) and returns component handles.
%
%   cb struct fields:
%     PresetChanged, NPChanged, LLChanging, LLChanged,
%     PLChanging, PLChanged, ResetPlasticity

    ACCENT_CYAN = [0.00, 0.58, 0.78];

    root = uipanel(parentGrid);
    root.Title         = '';
    root.BorderType    = 'none';
    root.Visible       = 'off';
    root.Layout.Row    = 2;
    root.Layout.Column = 1;

    mainGrid = uigridlayout(root, [1, 2]);
    mainGrid.ColumnWidth   = {435, '1x'};
    mainGrid.RowHeight     = {'1x'};
    mainGrid.Padding       = [6, 6, 6, 6];
    mainGrid.ColumnSpacing = 10;

    % ================= LEFT COLUMN: EXPLORE & EXPERIMENT =================
    leftGrid = uigridlayout(mainGrid, [3, 1]);
    leftGrid.RowHeight   = {200, 172, '1x'};
    leftGrid.ColumnWidth = {'1x'};
    leftGrid.Padding     = [0, 0, 0, 0];
    leftGrid.RowSpacing  = 8;
    leftGrid.Layout.Row  = 1;
    leftGrid.Layout.Column = 1;

    % 1. Preset & Field Guide Card
    fgPanel = uipanel(leftGrid);
    fgPanel.Title         = 'Soil Preset & Field Guide';
    fgPanel.FontWeight    = 'bold';
    fgPanel.Layout.Row    = 1;
    fgPanel.Layout.Column = 1;

    fgGrid = uigridlayout(fgPanel, [4, 2]);
    fgGrid.ColumnWidth   = {105, '1x'};
    fgGrid.RowHeight     = {28, 30, '1.15x', '1x'};
    fgGrid.Padding       = [10, 8, 10, 8];
    fgGrid.RowSpacing    = 4;
    fgGrid.ColumnSpacing = 8;

    lblPreset = uilabel(fgGrid, 'Text', 'Soil Preset:', 'FontWeight', 'bold');
    lblPreset.Layout.Row = 1; lblPreset.Layout.Column = 1;

    presetDropDown = uidropdown(fgGrid);
    presetDropDown.Items           = presetItems;
    presetDropDown.Value           = presetItems{1};
    presetDropDown.ValueChangedFcn = cb.PresetChanged;
    presetDropDown.Layout.Row      = 1;
    presetDropDown.Layout.Column   = 2;

    lblSrcKey = uilabel(fgGrid, 'Text', 'Typical Source:', 'FontWeight', 'bold', 'VerticalAlignment', 'top');
    lblSrcKey.Layout.Row = 2; lblSrcKey.Layout.Column = 1;
    sourceVal = uilabel(fgGrid, 'Text', '--', 'WordWrap', 'on', 'VerticalAlignment', 'top');
    sourceVal.Layout.Row = 2; sourceVal.Layout.Column = 2;

    lblFeelKey = uilabel(fgGrid, 'Text', 'Field Feel:', 'FontWeight', 'bold', 'VerticalAlignment', 'top');
    lblFeelKey.Layout.Row = 3; lblFeelKey.Layout.Column = 1;
    feelVal = uilabel(fgGrid, 'Text', '--', 'WordWrap', 'on', 'VerticalAlignment', 'top');
    feelVal.Layout.Row = 3; feelVal.Layout.Column = 2;

    lblUseKey = uilabel(fgGrid, 'Text', 'Typical Role:', 'FontWeight', 'bold', 'VerticalAlignment', 'top');
    lblUseKey.Layout.Row = 4; lblUseKey.Layout.Column = 1;
    useVal = uilabel(fgGrid, 'Text', '--', 'WordWrap', 'on', 'VerticalAlignment', 'top');
    useVal.Layout.Row = 4; useVal.Layout.Column = 2;

    % 2. Grain-Size Composition Card
    compPanel = uipanel(leftGrid);
    compPanel.Title         = 'Grain-Size Composition';
    compPanel.FontWeight    = 'bold';
    compPanel.Layout.Row    = 2;
    compPanel.Layout.Column = 1;

    compGrid = uigridlayout(compPanel, [2, 1]);
    compGrid.RowHeight  = {'1x', 22};
    compGrid.Padding    = [8, 4, 8, 6];
    compGrid.RowSpacing = 2;

    compAxes = uiaxes(compGrid);
    compAxes.Layout.Row    = 1;
    compAxes.Layout.Column = 1;

    gradSummaryLbl = uilabel(compGrid, 'Text', 'D10: -- | D30: -- | D60: -- | Cu: -- | Cc: --', ...
        'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    gradSummaryLbl.Layout.Row    = 2;
    gradSummaryLbl.Layout.Column = 1;

    % 3. Interactive Plasticity Playground
    playPanel = uipanel(leftGrid);
    playPanel.Title         = 'Interactive Plasticity Playground';
    playPanel.FontWeight    = 'bold';
    playPanel.Layout.Row    = 3;
    playPanel.Layout.Column = 1;

    playGrid = uigridlayout(playPanel, [5, 2]);
    playGrid.ColumnWidth   = {120, '1x'};
    playGrid.RowHeight     = {24, 54, 54, 24, 30};
    playGrid.Padding       = [10, 6, 10, 8];
    playGrid.RowSpacing    = 4;
    playGrid.ColumnSpacing = 8;

    npCheckBox = uicheckbox(playGrid, 'Text', 'Non-Plastic (NP) Soil', 'FontWeight', 'bold');
    npCheckBox.ValueChangedFcn = cb.NPChanged;
    npCheckBox.Layout.Row      = 1;
    npCheckBox.Layout.Column   = [1, 2];

    llValLbl = uilabel(playGrid, 'Text', 'Liquid Limit (LL): 34.1%', 'FontWeight', 'bold');
    llValLbl.WordWrap          = 'on';
    llValLbl.VerticalAlignment = 'center';
    llValLbl.Layout.Row        = 2;
    llValLbl.Layout.Column     = 1;

    llSlider = uislider(playGrid);
    llSlider.Limits           = [0, 100];
    llSlider.MajorTicks       = [0, 20, 40, 60, 80, 100];
    llSlider.Value            = 34.1;
    llSlider.ValueChangingFcn = cb.LLChanging;
    llSlider.ValueChangedFcn  = cb.LLChanged;
    llSlider.Layout.Row       = 2;
    llSlider.Layout.Column    = 2;

    plValLbl = uilabel(playGrid, 'Text', 'Plastic Limit (PL): 25.0%', 'FontWeight', 'bold');
    plValLbl.WordWrap          = 'on';
    plValLbl.VerticalAlignment = 'center';
    plValLbl.Layout.Row        = 3;
    plValLbl.Layout.Column     = 1;

    plSlider = uislider(playGrid);
    plSlider.Limits           = [0, 60];
    plSlider.MajorTicks       = [0, 15, 30, 45, 60];
    plSlider.Value            = 25.0;
    plSlider.ValueChangingFcn = cb.PLChanging;
    plSlider.ValueChangedFcn  = cb.PLChanged;
    plSlider.Layout.Row       = 3;
    plSlider.Layout.Column    = 2;

    piReadoutLbl = uilabel(playGrid, 'Text', 'Plasticity Index (PI): 9.1%', ...
        'FontWeight', 'bold', 'FontColor', ACCENT_CYAN, 'HorizontalAlignment', 'center');
    piReadoutLbl.Layout.Row    = 4;
    piReadoutLbl.Layout.Column = [1, 2];

    resetBtn = uibutton(playGrid, 'push', 'Text', 'Reset to Preset Plasticity', 'FontWeight', 'bold');
    resetBtn.ButtonPushedFcn = cb.ResetPlasticity;
    resetBtn.Layout.Row      = 5;
    resetBtn.Layout.Column   = [1, 2];

    % ================= RIGHT COLUMN: UNDERSTAND HOW IT WORKS =================
    rightGrid = uigridlayout(mainGrid, [3, 1]);
    rightGrid.RowHeight     = {86, 156, '1x'};
    rightGrid.ColumnWidth   = {'1x'};
    rightGrid.Padding       = [0, 0, 0, 0];
    rightGrid.RowSpacing    = 8;
    rightGrid.Layout.Row    = 1;
    rightGrid.Layout.Column = 2;

    % 1. Identity Banner
    idPanel = uipanel(rightGrid);
    idPanel.Title         = 'Live Classification Identity';
    idPanel.FontWeight    = 'bold';
    idPanel.Layout.Row    = 1;
    idPanel.Layout.Column = 1;

    idGrid = uigridlayout(idPanel, [2, 2]);
    idGrid.ColumnWidth   = {'1x', '1x'};
    idGrid.RowHeight     = {32, '1x'};
    idGrid.Padding       = [12, 4, 12, 6];
    idGrid.RowSpacing    = 2;
    idGrid.ColumnSpacing = 16;

    uscsSymLbl = uilabel(idGrid, 'Text', '--', 'FontSize', 22, 'FontWeight', 'bold', 'FontColor', ACCENT_CYAN);
    uscsSymLbl.Layout.Row = 1; uscsSymLbl.Layout.Column = 1;
    uscsNameLbl = uilabel(idGrid, 'Text', '--', 'FontSize', 12, 'WordWrap', 'on', 'VerticalAlignment', 'top');
    uscsNameLbl.Layout.Row = 2; uscsNameLbl.Layout.Column = 1;

    aashLbl = uilabel(idGrid, 'Text', '--', 'FontSize', 22, 'FontWeight', 'bold', 'FontColor', ACCENT_CYAN);
    aashLbl.Layout.Row = 1; aashLbl.Layout.Column = 2;
    aashDescLbl = uilabel(idGrid, 'Text', '--', 'FontSize', 12, 'WordWrap', 'on', 'VerticalAlignment', 'top');
    aashDescLbl.Layout.Row = 2; aashDescLbl.Layout.Column = 2;

    % 2. Live Decision Trace Panel
    tracePanel = uipanel(rightGrid);
    tracePanel.Title         = 'Step-by-Step Classification Trace';
    tracePanel.FontWeight    = 'bold';
    tracePanel.Layout.Row    = 2;
    tracePanel.Layout.Column = 1;

    traceGrid = uigridlayout(tracePanel, [2, 2]);
    traceGrid.RowHeight     = {18, '1x'};
    traceGrid.ColumnWidth   = {'1x', '1x'};
    traceGrid.Padding       = [10, 4, 10, 6];
    traceGrid.RowSpacing    = 2;
    traceGrid.ColumnSpacing = 10;

    lblUscsTrace = uilabel(traceGrid, 'Text', 'USCS Logic (ASTM D2487)', 'FontWeight', 'bold', 'FontSize', 11);
    lblUscsTrace.Layout.Row = 1; lblUscsTrace.Layout.Column = 1;
    lblAashTrace = uilabel(traceGrid, 'Text', 'AASHTO Logic (M 145)', 'FontWeight', 'bold', 'FontSize', 11);
    lblAashTrace.Layout.Row = 1; lblAashTrace.Layout.Column = 2;

    uscsTraceTA = uitextarea(traceGrid, 'Editable', 'off', 'FontSize', 11);
    uscsTraceTA.Layout.Row = 2; uscsTraceTA.Layout.Column = 1;
    aashTraceTA = uitextarea(traceGrid, 'Editable', 'off', 'FontSize', 11);
    aashTraceTA.Layout.Row = 2; aashTraceTA.Layout.Column = 2;

    % 3. Live Plots Panel
    plotsPanel = uipanel(rightGrid);
    plotsPanel.Title         = 'Live Geotechnical Charts';
    plotsPanel.FontWeight    = 'bold';
    plotsPanel.Layout.Row    = 3;
    plotsPanel.Layout.Column = 1;

    plotsGrid = uigridlayout(plotsPanel, [1, 2]);
    plotsGrid.Padding       = [8, 8, 8, 8];
    plotsGrid.ColumnSpacing = 10;

    axGrad = uiaxes(plotsGrid);
    axGrad.Layout.Row = 1; axGrad.Layout.Column = 1;
    axCasa = uiaxes(plotsGrid);
    axCasa.Layout.Row = 1; axCasa.Layout.Column = 2;

    % Return structured handles
    uiHandles.RootPanel             = root;
    uiHandles.PresetDropDown        = presetDropDown;
    uiHandles.SourceValueLabel      = sourceVal;
    uiHandles.FieldFeelValueLabel   = feelVal;
    uiHandles.CommonUseValueLabel   = useVal;
    uiHandles.CompositionAxes       = compAxes;
    uiHandles.GradSummaryLabel      = gradSummaryLbl;
    uiHandles.NonPlasticCheckBox    = npCheckBox;
    uiHandles.LLValueLabel          = llValLbl;
    uiHandles.LLSlider              = llSlider;
    uiHandles.PLValueLabel          = plValLbl;
    uiHandles.PLSlider              = plSlider;
    uiHandles.PIReadoutLabel        = piReadoutLbl;
    uiHandles.ResetPlasticityButton = resetBtn;
    uiHandles.USCSSymbolLabel       = uscsSymLbl;
    uiHandles.USCSNameLabel         = uscsNameLbl;
    uiHandles.AASHTOLabel           = aashLbl;
    uiHandles.AASHTODescLabel       = aashDescLbl;
    uiHandles.USCSTraceTextArea     = uscsTraceTA;
    uiHandles.AASHTOTraceTextArea   = aashTraceTA;
    uiHandles.GradationAxes         = axGrad;
    uiHandles.CasagrandeAxes        = axCasa;
end
