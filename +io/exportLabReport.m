function exportLabReport(reportInput, outFilePath)
% EXPORTLABREPORT Exports a single-page light-mode composite PDF/PNG report
%   ('lab' mode for laboratory index sheets or 'site' mode for full site
%   advisory reports) or exports a legacy UI container/figure handle directly.
%
%   Signatures:
%     io.exportLabReport(reportDataStruct, outFilePath)
%     io.exportLabReport(targetContainer, outFilePath)
%
%   Maintained by: Kael Chiong (Backend & QA Lead)

    if isempty(outFilePath)
        error('Export:InvalidPath', 'No output file path specified.');
    end
    outFilePath = char(outFilePath);

    % Legacy fallback if caller passes a figure or UI container handle
    if ~isstruct(reportInput)
        if any(isgraphics(reportInput))
            exportgraphics(reportInput, outFilePath, 'Resolution', 200);
            return;
        else
            error('Export:InvalidInput', 'Expected a report data struct or valid graphics container handle.');
        end
    end

    grad = reportInput.grad;
    att  = reportInput.att;
    uscs = reportInput.uscs;
    aash = reportInput.aash;
    adv  = reportInput.adv;
    meta = normalizeMeta(reportInput);

    reportMode = 'site';
    if isfield(reportInput, 'reportMode') && ~isempty(reportInput.reportMode)
        reportMode = lower(strtrim(char(reportInput.reportMode)));
    end
    isLabOnly = strcmp(reportMode, 'lab');

    % Hidden letter-portrait light-mode figure
    fig = figure( ...
        'Visible', 'off', ...
        'Color', [1, 1, 1], ...
        'Units', 'inches', ...
        'Position', [0.5, 0.5, 8.5, 11.0], ...
        'InvertHardcopy', 'off');
    if isprop(fig, 'Theme')
        fig.Theme = 'light';
    end
    cleanupGuard = onCleanup(@() closeIfValid(fig)); %#ok<NASGU>

    axPage = axes(fig, 'Position', [0, 0, 1, 1], 'Visible', 'off', ...
        'XLim', [0, 1], 'YLim', [0, 1]);
    hold(axPage, 'on');

    NAVY     = [0.09, 0.17, 0.28];
    CHARCOAL = [0.12, 0.14, 0.18];
    MUTED    = [0.35, 0.40, 0.48];
    CARD_BG  = [0.96, 0.97, 0.99];
    BORDER   = [0.80, 0.84, 0.90];
    CYAN     = [0.00, 0.46, 0.66];

    % ================= 1. HEADER & SAMPLE METADATA =================
    drawBox(axPage, 0.04, 0.912, 0.92, 0.062, NAVY, NAVY);
    if isLabOnly
        hdrTitle = 'GEOTECHNICAL SOIL CLASSIFICATION LABORATORY SHEET';
        hdrSub   = 'ASTM D2487 (USCS)  |  AASHTO M 145  |  Laboratory Index Classification Summary';
    else
        hdrTitle = 'GEOTECHNICAL SOIL CLASSIFICATION & SITE ADVISORY REPORT';
        hdrSub   = 'ASTM D2487 (USCS)  |  AASHTO M 145  |  Depth-Aware Construction Suitability Advisory';
    end
    text(axPage, 0.056, 0.954, hdrTitle, 'Color', [1, 1, 1], 'FontSize', 12, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.056, 0.927, hdrSub,   'Color', [0.80, 0.87, 0.95], 'FontSize', 8.5, 'Interpreter', 'none');

    drawBox(axPage, 0.04, 0.836, 0.92, 0.068, CARD_BG, BORDER);
    text(axPage, 0.056, 0.889, sprintf('Project Name: %s', truncateText(meta.projectName, 44)), ...
        'Color', CHARCOAL, 'FontSize', 8.2, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.056, 0.869, sprintf('Sample / BH ID: %s', truncateText(meta.sampleID, 42)), ...
        'Color', CHARCOAL, 'FontSize', 8.2, 'Interpreter', 'none');

    if isLabOnly
        text(axPage, 0.056, 0.849, 'Report Scope: Laboratory Classification Sheet (No Site Project Selected)', ...
            'Color', CHARCOAL, 'FontSize', 8.2, 'Interpreter', 'none');
        text(axPage, 0.52, 0.889, 'Standards: ASTM D2487 / AASHTO M 145', ...
            'Color', CHARCOAL, 'FontSize', 8.2, 'FontWeight', 'bold', 'Interpreter', 'none');
    else
        text(axPage, 0.056, 0.849, sprintf('Depth (m): %s', truncateText(meta.depth, 30)), ...
            'Color', CHARCOAL, 'FontSize', 8.2, 'Interpreter', 'none');
        text(axPage, 0.52, 0.889, sprintf('Target Construction Project: %s', char(adv.targetProject)), ...
            'Color', CHARCOAL, 'FontSize', 8.2, 'FontWeight', 'bold', 'Interpreter', 'none');
    end
    text(axPage, 0.52, 0.869, sprintf('Tested By: %s', truncateText(meta.testedBy, 34)), ...
        'Color', CHARCOAL, 'FontSize', 8.2, 'Interpreter', 'none');
    text(axPage, 0.52, 0.849, sprintf('Date: %s', meta.dateStr), ...
        'Color', CHARCOAL, 'FontSize', 8.2, 'Interpreter', 'none');

    % ================= 2. CLASSIFICATION KPI CARDS =================
    % USCS Card (omit redundant soilType suffix so full USCS group name wraps cleanly)
    drawBox(axPage, 0.040, 0.742, 0.295, 0.084, [1, 1, 1], BORDER);
    text(axPage, 0.054, 0.812, 'USCS CLASSIFICATION', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.788, char(uscs.symbol), 'Color', CYAN, 'FontSize', 13.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.771, wrapLines(char(uscs.name), 32, 2), ...
        'Color', CHARCOAL, 'FontSize', 8, 'VerticalAlignment', 'top', 'Interpreter', 'none');

    % AASHTO Card
    drawBox(axPage, 0.3525, 0.742, 0.295, 0.084, [1, 1, 1], BORDER);
    text(axPage, 0.3665, 0.812, 'AASHTO CLASSIFICATION', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.3665, 0.788, aash.fullCode, 'Color', CYAN, 'FontSize', 13.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.3665, 0.771, wrapLines(char(aash.desc), 32, 2), ...
        'Color', CHARCOAL, 'FontSize', 8, 'VerticalAlignment', 'top', 'Interpreter', 'none');

    % Card 3: Soil Group Summary ('lab') OR Suitability Verdict + Depth Zone ('site')
    if isLabOnly
        drawBox(axPage, 0.665, 0.742, 0.295, 0.084, [1, 1, 1], BORDER);
        text(axPage, 0.679, 0.812, 'SOIL GROUP & METHOD', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
        text(axPage, 0.679, 0.786, char(uscs.soilType), 'Color', NAVY, 'FontSize', 11.5, 'FontWeight', 'bold', 'Interpreter', 'none');
        if att.isNonPlastic && (isempty(att.llBlows) || (isfield(att, 'isDirectOverride') && att.isDirectOverride))
            methodTxt = 'Non-Plastic (NP) Soil';
        elseif isfield(att, 'isDirectOverride') && att.isDirectOverride
            methodTxt = 'Atterberg: Direct LL/PL Override';
        else
            methodTxt = 'Atterberg: Semi-Log Blow Fit (N=25)';
        end
        text(axPage, 0.679, 0.761, methodTxt, 'Color', CHARCOAL, 'FontSize', 8, 'Interpreter', 'none');
    else
        badgeFg = [1, 1, 1];
        if contains(upper(char(adv.rating)), 'CAUTION')
            badgeFg = CHARCOAL;
        end
        drawBox(axPage, 0.665, 0.742, 0.295, 0.084, adv.badgeColor, adv.badgeColor);
        text(axPage, 0.8125, 0.810, upper(char(adv.targetProject)), ...
            'Color', badgeFg, 'FontSize', 7.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
        text(axPage, 0.8125, 0.782, char(adv.rating), ...
            'Color', badgeFg, 'FontSize', 11.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
        depthZoneStr = 'Depth Zone: Unspecified';
        if isfield(adv, 'depthZone')
            depthZoneStr = char(adv.depthZone);
        end
        text(axPage, 0.8125, 0.755, truncateText(depthZoneStr, 38), ...
            'Color', badgeFg, 'FontSize', 7.2, 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    end

    % Gradation Metrics Card
    drawBox(axPage, 0.040, 0.658, 0.6075, 0.076, CARD_BG, BORDER);
    text(axPage, 0.054, 0.719, 'GRADATION METRICS', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.695, sprintf('%% Gravel: %.1f%%', grad.gravelPct), 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.205, 0.695, sprintf('%% Sand: %.1f%%', grad.sandPct),     'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.355, 0.695, sprintf('%% Fines: %.1f%%', grad.finesPct),   'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.505, 0.695, ['D10: ' fmtVal(grad.D10, ' mm', '%.2f')],    'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');

    text(axPage, 0.054, 0.671, ['D30: ' fmtVal(grad.D30, ' mm', '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.205, 0.671, ['D60: ' fmtVal(grad.D60, ' mm', '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.355, 0.671, ['Cu: '  fmtVal(grad.Cu,  '',    '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.505, 0.671, ['Cc: '  fmtVal(grad.Cc,  '',    '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');

    % Atterberg Limits Card
    drawBox(axPage, 0.665, 0.658, 0.295, 0.076, CARD_BG, BORDER);
    text(axPage, 0.679, 0.719, 'ATTERBERG LIMITS', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    isDirect = isfield(att, 'isDirectOverride') && att.isDirectOverride;
    if att.isNonPlastic && (isempty(att.llBlows) || isDirect)
        llTxt = 'LL: NP'; plTxt = 'PL: NP'; piTxt = 'PI: NP'; r2Txt = ['R' char(178) ': N/A'];
    else
        llTxt = sprintf('LL: %.1f%%', att.LL);
        plTxt = sprintf('PL: %.1f%%', att.PL);
        piTxt = sprintf('PI: %.1f%%', att.PI);
        if isDirect
            r2Txt = ['R' char(178) ': Direct'];
        else
            r2Txt = ['R' char(178) ': ' fmtVal(att.R2, '', '%.4f')];
        end
    end
    text(axPage, 0.679, 0.695, llTxt, 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.815, 0.695, plTxt, 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.679, 0.671, piTxt, 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.815, 0.671, r2Txt, 'Color', CHARCOAL, 'FontSize', 8.3, 'FontWeight', 'bold', 'Interpreter', 'none');

    % ================= 3. LIGHT-THEME GEOTECHNICAL PLOTS =================
    % Generous vertical padding below y=0.658 prevents any title clipping
    axGrad = axes(fig, 'Position', [0.085, 0.368, 0.385, 0.238]);
    axCasa = axes(fig, 'Position', [0.555, 0.368, 0.385, 0.238]);
    ui.updatePlots(axGrad, axCasa, grad, att, uscs, 'light');
    axGrad.FontSize = 8;
    axCasa.FontSize = 8;

    % ================= 4. MODE-SPECIFIC ADVISORY OR TRACE =================
    drawBox(axPage, 0.040, 0.114, 0.920, 0.202, [1, 1, 1], BORDER);
    if isLabOnly
        text(axPage, 0.056, 0.304, 'CLASSIFICATION DECISION TRACE', ...
            'Color', NAVY, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

        text(axPage, 0.056, 0.286, 'USCS Logic (ASTM D2487)', ...
            'Color', CYAN, 'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
        uscsTraceLines = formatTraceLines(uscs, 58);
        text(axPage, 0.056, 0.270, uscsTraceLines, ...
            'Color', CHARCOAL, 'FontSize', 7.0, 'VerticalAlignment', 'top', 'Interpreter', 'none');

        text(axPage, 0.512, 0.286, 'AASHTO Logic (M 145)', ...
            'Color', CYAN, 'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
        aashTraceLines = formatTraceLines(aash, 58);
        text(axPage, 0.512, 0.270, aashTraceLines, ...
            'Color', CHARCOAL, 'FontSize', 7.0, 'VerticalAlignment', 'top', 'Interpreter', 'none');
    else
        text(axPage, 0.056, 0.304, 'CONSTRUCTION & DEPTH-AWARE SITE ADVISORY', ...
            'Color', NAVY, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

        depthZoneVal = 'Unspecified';
        if isfield(adv, 'depthZone')
            depthZoneVal = char(adv.depthZone);
        end
        groundImprVal = char(adv.rollerType);
        if isfield(adv, 'groundImprovement') && strlength(adv.groundImprovement) > 0
            groundImprVal = char(adv.groundImprovement);
        end

        advRows = {
            'Verdict:',                  char(adv.rating);
            'Depth Zone:',               depthZoneVal;
            'Engineering Rationale:',    char(adv.reason);
            'Drainage / Perm.:',         char(adv.drainage);
            'Shrink-Swell Hazard:',      char(adv.swellHazard);
            'Compaction / Ground Impr.:', groundImprVal;
            'Stabilization Strategy:',   char(adv.stabilization);
            'Est. Shear Strength:',      char(adv.strengthEst)
        };
        yCurr = 0.289;
        for k = 1:size(advRows, 1)
            text(axPage, 0.056, yCurr, advRows{k, 1}, ...
                'Color', CHARCOAL, 'FontSize', 7.3, 'FontWeight', 'bold', 'VerticalAlignment', 'top', 'Interpreter', 'none');
            wrapped = wrapLines(advRows{k, 2}, 90, 3);
            text(axPage, 0.244, yCurr, wrapped, ...
                'Color', CHARCOAL, 'FontSize', 7.2, 'VerticalAlignment', 'top', 'Interpreter', 'none');
            yCurr = yCurr - 0.0108 * max(1, numel(wrapped)) - 0.0018;
        end
    end

    % Notes Card
    drawBox(axPage, 0.040, 0.046, 0.920, 0.061, CARD_BG, BORDER);
    text(axPage, 0.056, 0.097, 'ENGINEER / LAB NOTES', ...
        'Color', NAVY, 'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
    notesWrapped = wrapLines(meta.notes, 114, 3);
    text(axPage, 0.056, 0.083, notesWrapped, ...
        'Color', CHARCOAL, 'FontSize', 7.5, 'VerticalAlignment', 'top', 'Interpreter', 'none');

    % Scope Note Footer
    scopeTxt = ['Disturbed index classification only (ASTM D2487 / AASHTO M 145). ' ...
        'Final bearing capacity, settlement, and seepage design require in-situ testing (SPT/CPT, triaxial, consolidation, permeability).'];
    if isfield(adv, 'scopeNote') && strlength(adv.scopeNote) > 0
        scopeTxt = char(adv.scopeNote);
    end
    scopeLines = wrapLines(scopeTxt, 128, 2);
    text(axPage, 0.50, 0.039, scopeLines, ...
        'Color', MUTED, 'FontSize', 7.0, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'Interpreter', 'none');

    % Export as vector PDF or high-DPI PNG
    [~, ~, ext] = fileparts(outFilePath);
    if strcmpi(ext, '.pdf')
        exportgraphics(fig, outFilePath, 'ContentType', 'vector', 'BackgroundColor', [1, 1, 1]);
    else
        exportgraphics(fig, outFilePath, 'Resolution', 200, 'BackgroundColor', [1, 1, 1]);
    end
end

function meta = normalizeMeta(reportInput)
    meta.projectName = 'Geotechnical Site Investigation';
    meta.sampleID    = 'Unspecified Sample';
    meta.depth       = 'N/A';
    meta.testedBy    = 'Geotechnical Lab';
    meta.notes       = 'None recorded.';
    meta.dateStr     = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'));

    if isfield(reportInput, 'meta') && isstruct(reportInput.meta)
        m = reportInput.meta;
        if isfield(m, 'projectName') && ~isempty(strtrim(char(m.projectName))), meta.projectName = char(m.projectName); end
        if isfield(m, 'sampleID')    && ~isempty(strtrim(char(m.sampleID))),    meta.sampleID    = char(m.sampleID);    end
        if isfield(m, 'depth')       && ~isempty(strtrim(char(m.depth))),       meta.depth       = char(m.depth);       end
        if isfield(m, 'testedBy')    && ~isempty(strtrim(char(m.testedBy))),    meta.testedBy    = char(m.testedBy);    end
        if isfield(m, 'notes')       && ~isempty(strtrim(char(m.notes))),       meta.notes       = char(m.notes);       end
        if isfield(m, 'dateStr')     && ~isempty(strtrim(char(m.dateStr))),     meta.dateStr     = char(m.dateStr);     end
    end
end

function lines = formatTraceLines(clsStruct, maxChars)
    lines = {};
    if ~isfield(clsStruct, 'decisionTrace') || isempty(clsStruct.decisionTrace)
        lines = {'Trace unavailable.'};
        return;
    end
    rawSteps = string(clsStruct.decisionTrace(:));
    for i = 1:numel(rawSteps)
        wrapped = wrapLines(rawSteps(i), maxChars, 3);
        lines = [lines; wrapped]; %#ok<AGROW>
    end
    if numel(lines) > 13
        lines = lines(1:13);
    end
end

function drawBox(ax, x, y, w, h, faceColor, edgeColor)
    rectangle(ax, 'Position', [x, y, w, h], ...
        'FaceColor', faceColor, 'EdgeColor', edgeColor, 'LineWidth', 0.8);
end

function str = fmtVal(val, unitStr, fmt)
    if isempty(val) || isnan(val)
        str = 'N/A';
    else
        str = sprintf([fmt '%s'], val, unitStr);
    end
end

function out = truncateText(txt, maxLen)
    txt = strtrim(char(txt));
    if numel(txt) <= maxLen
        out = txt;
    else
        out = [txt(1:maxLen-3) '...'];
    end
end

function lines = wrapLines(txt, maxChars, maxLines)
    if isstring(txt) || iscell(txt)
        txt = strjoin(string(txt(:)), ' ');
    end
    txt = regexprep(strtrim(char(txt)), '\s+', ' ');
    if isempty(txt)
        lines = {'None recorded.'};
        return;
    end

    words = strsplit(txt, ' ');
    lines = {};
    curr  = '';
    for i = 1:numel(words)
        w = words{i};
        if isempty(curr)
            curr = w;
        elseif numel(curr) + 1 + numel(w) <= maxChars
            curr = [curr ' ' w]; %#ok<AGROW>
        else
            lines{end+1, 1} = curr; %#ok<AGROW>
            curr = w;
            if numel(lines) == maxLines
                break;
            end
        end
    end
    if numel(lines) < maxLines && ~isempty(curr)
        lines{end+1, 1} = curr;
    elseif numel(lines) == maxLines && numel(curr) > 0 && ~endsWith(lines{end}, '...')
        lines{end} = truncateText([lines{end} ' ...'], maxChars);
    end
end

function closeIfValid(figHandle)
    if ~isempty(figHandle) && isvalid(figHandle)
        delete(figHandle);
    end
end
