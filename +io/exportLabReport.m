function exportLabReport(reportInput, outFilePath)
% EXPORTLABREPORT Exports a single-page light-mode composite PDF/PNG lab report
%   or exports a legacy UI container/figure handle directly.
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
    cleanupGuard = onCleanup(@() closeIfValid(fig));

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
    drawBox(axPage, 0.04, 0.902, 0.92, 0.068, NAVY, NAVY);
    text(axPage, 0.058, 0.947, 'GEOTECHNICAL SOIL CLASSIFICATION LABORATORY REPORT', ...
        'Color', [1, 1, 1], 'FontSize', 12.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.058, 0.919, 'ASTM D2487 (USCS)  |  AASHTO M 145  |  Construction Suitability Advisory', ...
        'Color', [0.80, 0.87, 0.95], 'FontSize', 8.5, 'Interpreter', 'none');

    drawBox(axPage, 0.04, 0.818, 0.92, 0.076, CARD_BG, BORDER);
    text(axPage, 0.058, 0.876, sprintf('Project Name: %s', truncateText(meta.projectName, 44)), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.058, 0.855, sprintf('Sample / Borehole ID: %s', truncateText(meta.sampleID, 40)), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'Interpreter', 'none');
    text(axPage, 0.058, 0.834, sprintf('Depth (m): %s', truncateText(meta.depth, 28)), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'Interpreter', 'none');

    text(axPage, 0.52, 0.876, sprintf('Target Construction Project: %s', char(adv.targetProject)), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.52, 0.855, sprintf('Tested By: %s', truncateText(meta.testedBy, 34)), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'Interpreter', 'none');
    text(axPage, 0.52, 0.834, sprintf('Date: %s', meta.dateStr), ...
        'Color', CHARCOAL, 'FontSize', 8.5, 'Interpreter', 'none');

    % ================= 2. CLASSIFICATION KPI CARDS =================
    % USCS Card
    drawBox(axPage, 0.040, 0.728, 0.295, 0.078, [1, 1, 1], BORDER);
    text(axPage, 0.054, 0.790, 'USCS CLASSIFICATION', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.764, char(uscs.symbol), 'Color', CYAN, 'FontSize', 14, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.742, truncateText(sprintf('%s (%s)', char(uscs.name), char(uscs.soilType)), 36), ...
        'Color', CHARCOAL, 'FontSize', 8, 'Interpreter', 'none');

    % AASHTO Card
    drawBox(axPage, 0.3525, 0.728, 0.295, 0.078, [1, 1, 1], BORDER);
    text(axPage, 0.3665, 0.790, 'AASHTO CLASSIFICATION', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.3665, 0.764, aash.fullCode, 'Color', CYAN, 'FontSize', 14, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.3665, 0.742, truncateText(char(aash.desc), 36), ...
        'Color', CHARCOAL, 'FontSize', 8, 'Interpreter', 'none');

    % Verdict Badge Card
    badgeFg = [1, 1, 1];
    if contains(upper(char(adv.rating)), 'CAUTION')
        badgeFg = CHARCOAL;
    end
    drawBox(axPage, 0.665, 0.728, 0.295, 0.078, adv.badgeColor, adv.badgeColor);
    text(axPage, 0.8125, 0.788, upper(char(adv.targetProject)), ...
        'Color', badgeFg, 'FontSize', 7.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    text(axPage, 0.8125, 0.755, char(adv.rating), ...
        'Color', badgeFg, 'FontSize', 11.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');

    % Gradation Metrics Card
    drawBox(axPage, 0.040, 0.638, 0.6075, 0.080, CARD_BG, BORDER);
    text(axPage, 0.054, 0.702, 'GRADATION METRICS', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.054, 0.677, sprintf('%% Gravel: %.1f%%', grad.gravelPct), 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.205, 0.677, sprintf('%% Sand: %.1f%%', grad.sandPct),     'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.355, 0.677, sprintf('%% Fines: %.1f%%', grad.finesPct),   'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.505, 0.677, ['D10: ' fmtVal(grad.D10, ' mm', '%.2f')],    'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

    text(axPage, 0.054, 0.652, ['D30: ' fmtVal(grad.D30, ' mm', '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.205, 0.652, ['D60: ' fmtVal(grad.D60, ' mm', '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.355, 0.652, ['Cu: '  fmtVal(grad.Cu,  '',    '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.505, 0.652, ['Cc: '  fmtVal(grad.Cc,  '',    '%.2f')], 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

    % Atterberg Limits Card
    drawBox(axPage, 0.665, 0.638, 0.295, 0.080, CARD_BG, BORDER);
    text(axPage, 0.679, 0.702, 'ATTERBERG LIMITS', 'Color', MUTED, 'FontSize', 7.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    if att.isNonPlastic && isempty(att.llBlows)
        llTxt = 'LL: NP'; plTxt = 'PL: NP'; piTxt = 'PI: NP'; r2Txt = ['R' char(178) ': N/A'];
    else
        llTxt = sprintf('LL: %.1f%%', att.LL);
        plTxt = sprintf('PL: %.1f%%', att.PL);
        piTxt = sprintf('PI: %.1f%%', att.PI);
        r2Txt = ['R' char(178) ': ' fmtVal(att.R2, '', '%.4f')];
    end
    text(axPage, 0.679, 0.677, llTxt, 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.815, 0.677, plTxt, 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.679, 0.652, piTxt, 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    text(axPage, 0.815, 0.652, r2Txt, 'Color', CHARCOAL, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

    % ================= 3. LIGHT-THEME GEOTECHNICAL PLOTS =================
    axGrad = axes(fig, 'Position', [0.085, 0.355, 0.385, 0.242]);
    axCasa = axes(fig, 'Position', [0.555, 0.355, 0.385, 0.242]);
    ui.updatePlots(axGrad, axCasa, grad, att, uscs, 'light');
    axGrad.FontSize = 8;
    axCasa.FontSize = 8;

    % ================= 4. ADVISORY & ENGINEER NOTES =================
    drawBox(axPage, 0.040, 0.118, 0.920, 0.178, [1, 1, 1], BORDER);
    text(axPage, 0.056, 0.281, 'CONSTRUCTION & GEOTECHNICAL ADVISORY', ...
        'Color', NAVY, 'FontSize', 8.5, 'FontWeight', 'bold', 'Interpreter', 'none');

    advRows = {
        'Verdict:',                char(adv.rating);
        'Engineering Rationale:',  char(adv.reason);
        'Drainage / Perm.:',       char(adv.drainage);
        'Shrink-Swell Hazard:',    char(adv.swellHazard);
        'Compaction Roller:',      char(adv.rollerType);
        'Stabilization Strategy:', char(adv.stabilization);
        'Est. Shear Strength:',    char(adv.strengthEst)
    };
    yCurr = 0.258;
    for k = 1:size(advRows, 1)
        text(axPage, 0.056, yCurr, advRows{k, 1}, ...
            'Color', CHARCOAL, 'FontSize', 8, 'FontWeight', 'bold', 'VerticalAlignment', 'top', 'Interpreter', 'none');
        wrapped = wrapLines(advRows{k, 2}, 78, 2);
        text(axPage, 0.245, yCurr, wrapped, ...
            'Color', CHARCOAL, 'FontSize', 8, 'VerticalAlignment', 'top', 'Interpreter', 'none');
        yCurr = yCurr - 0.0155 * max(1, numel(wrapped)) - 0.004;
    end

    drawBox(axPage, 0.040, 0.036, 0.920, 0.072, CARD_BG, BORDER);
    text(axPage, 0.056, 0.094, 'ENGINEER NOTES', ...
        'Color', NAVY, 'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
    notesWrapped = wrapLines(meta.notes, 108, 3);
    text(axPage, 0.056, 0.076, notesWrapped, ...
        'Color', CHARCOAL, 'FontSize', 8, 'VerticalAlignment', 'top', 'Interpreter', 'none');

    text(axPage, 0.50, 0.018, 'Generated by SoilClassifierApp | Automated Geotechnical Classification Report', ...
        'Color', MUTED, 'FontSize', 7.5, 'HorizontalAlignment', 'center', 'Interpreter', 'none');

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
