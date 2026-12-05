function updatePlots(axGrad, axCasa, grad, att, uscs, themeMode)
% UPDATEPLOTS Renders the Semi-Log Gradation Curve and Casagrande Plasticity Chart
%   inside MATLAB App Designer UIAxes or standard figure axes components.
%   Optional themeMode: 'dark' | 'light' (auto-detected from axGrad.Color if omitted).
%   Maintained by: Paul Lanuza (Frontend Lead)

    if nargin < 6 || isempty(themeMode)
        axBg = axGrad.Color;
        if isnumeric(axBg) && numel(axBg) == 3 && all(axBg >= 0.5)
            themeMode = 'light';
        else
            themeMode = 'dark';
        end
    end
    isLight = strcmpi(char(themeMode), 'light');

    if isLight
        dTextColor  = [0.72, 0.40, 0.00];
        clmlColor   = [0.42, 0.48, 0.56];
        zoneColor   = [0.35, 0.40, 0.48];
        npTextColor = [0.15, 0.18, 0.24];
        npBgColor   = [0.95, 0.96, 0.98];
        npEdgeColor = [0.45, 0.52, 0.62];
        markerEdge  = [0.11, 0.16, 0.29];
    else
        dTextColor  = [0.98, 0.75, 0.14];
        clmlColor   = [0.75, 0.80, 0.88];
        zoneColor   = [0.72, 0.77, 0.84];
        npTextColor = [0.98, 0.75, 0.14];
        npBgColor   = [0.14, 0.17, 0.22];
        npEdgeColor = [0.75, 0.80, 0.88];
        markerEdge  = [0.95, 0.96, 0.98];
    end

    % ================= 1. SEMI-LOG GRADATION CURVE =================
    cla(axGrad);
    semilogx(axGrad, grad.opening_mm, grad.pctPassing, '-o', ...
        'Color', [0.00, 0.46, 0.66], 'LineWidth', 1.8, 'MarkerFaceColor', [0.00, 0.46, 0.66], 'MarkerSize', 4);
    hold(axGrad, 'on');

    % Highlight D10, D30, D60 if valid
    dVals = [grad.D10, grad.D30, grad.D60];
    pVals = [10, 30, 60];
    dLabels = {'D10', 'D30', 'D60'};
    for k = 1:3
        if ~isnan(dVals(k))
            plot(axGrad, dVals(k), pVals(k), 's', 'MarkerSize', 8, ...
                'MarkerEdgeColor', [0.85, 0.47, 0.02], 'MarkerFaceColor', [0.98, 0.75, 0.14]);
            if dVals(k) < 0.15
                % XDir is reversed ([0.05, 100]): shift slightly left (> mm) and right-align so text grows leftward inside border
                xTxt   = max(dVals(k) * 1.15, 0.065);
                yTxt   = pVals(k) + 4.5;
                hAlign = 'right';
            else
                xTxt   = dVals(k);
                yTxt   = pVals(k) + 4;
                hAlign = 'left';
            end
            text(axGrad, xTxt, yTxt, sprintf('%s=%.2f', dLabels{k}, dVals(k)), ...
                'FontSize', 8, 'FontWeight', 'bold', 'Color', dTextColor, ...
                'HorizontalAlignment', hAlign);
        end
    end

    set(axGrad, 'XDir', 'reverse');
    xlim(axGrad, [0.05, 100]);
    ylim(axGrad, [0, 105]);
    grid(axGrad, 'on');
    xlabel(axGrad, 'Particle Diameter / Sieve Opening (mm)');
    ylabel(axGrad, 'Percent Passing (%)');
    title(axGrad, sprintf('Grain Size Distribution (%s)', char(uscs.symbol)), 'Interpreter', 'none');
    hold(axGrad, 'off');

    if isLight
        applyLightAxesStyle(axGrad);
    end

    % ================= 2. CASAGRANDE PLASTICITY CHART =================
    cla(axCasa);
    hold(axCasa, 'on');

    % A-Line: PI = 0.73 * (LL - 20)
    ll_A = linspace(20, 100, 100);
    pi_A = 0.73 * (ll_A - 20);
    plot(axCasa, ll_A, pi_A, '-', 'Color', [0.09, 0.64, 0.29], 'LineWidth', 1.6, 'DisplayName', 'A-Line');

    % U-Line: PI = 0.90 * (LL - 8)
    ll_U = linspace(8, 75, 100);
    pi_U = 0.90 * (ll_U - 8);
    plot(axCasa, ll_U, pi_U, '--', 'Color', [0.02, 0.71, 0.83], 'LineWidth', 1.4, 'DisplayName', 'U-Line');

    % Vertical LL = 50 Line
    plot(axCasa, [50, 50], [0, 60], '-', 'Color', [0.75, 0.15, 0.15], 'LineWidth', 1.5, 'DisplayName', 'LL = 50');

    % CL-ML Hatched Box Bounds (PI = 4 and PI = 7)
    plot(axCasa, [12.4, 25.5], [4, 4], '-', 'Color', clmlColor, 'LineWidth', 1.3, 'HandleVisibility', 'off');
    plot(axCasa, [15.8, 29.6], [7, 7], '-', 'Color', clmlColor, 'LineWidth', 1.3, 'HandleVisibility', 'off');

    % Zone Labels
    text(axCasa, 38, 24, 'CL', 'FontWeight', 'bold', 'Color', zoneColor);
    text(axCasa, 72, 48, 'CH', 'FontWeight', 'bold', 'Color', zoneColor);
    text(axCasa, 38, 7,  'ML', 'FontWeight', 'bold', 'Color', zoneColor);
    text(axCasa, 75, 22, 'MH', 'FontWeight', 'bold', 'Color', zoneColor);

    % Plot live soil point or Non-Plastic annotation
    isNP = att.isNonPlastic || isnan(att.LL);
    if ~isNP
        plot(axCasa, att.LL, att.PI, 'p', 'MarkerSize', 12, ...
            'MarkerEdgeColor', markerEdge, 'MarkerFaceColor', [0.86, 0.15, 0.15], ...
            'DisplayName', sprintf('Sample (LL=%.1f, PI=%.1f)', att.LL, att.PI));
    else
        text(axCasa, 50, 30, ['Non-Plastic (NP) ' char(8212) ' Atterberg Limits Not Applicable'], ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
            'FontSize', 9, 'FontWeight', 'bold', ...
            'Color', npTextColor, 'BackgroundColor', npBgColor, ...
            'EdgeColor', npEdgeColor, 'Margin', 6);
    end

    xlim(axCasa, [0, 100]);
    ylim(axCasa, [0, 60]);
    grid(axCasa, 'on');
    xlabel(axCasa, 'Liquid Limit, LL (%)');
    ylabel(axCasa, 'Plasticity Index, PI (%)');
    title(axCasa, 'Casagrande Plasticity Chart');
    lgd = legend(axCasa, 'Location', 'northwest');
    hold(axCasa, 'off');

    if isLight
        applyLightAxesStyle(axCasa);
        if ~isempty(lgd) && isvalid(lgd)
            lgd.TextColor = [0.15, 0.18, 0.24];
            lgd.Color     = [1, 1, 1];
            lgd.EdgeColor = [0.75, 0.80, 0.86];
        end
    end
end

function applyLightAxesStyle(ax)
    % APPLYLIGHTAXESSTYLE Force crisp light-mode axes colors for PDF/PNG reports.
    ax.Color     = [1, 1, 1];
    ax.XColor    = [0.15, 0.18, 0.24];
    ax.YColor    = [0.15, 0.18, 0.24];
    ax.GridColor = [0.78, 0.82, 0.86];
    ax.GridAlpha = 0.65;
    ax.Box       = 'on';
    ax.Title.Color  = [0.12, 0.15, 0.20];
    ax.XLabel.Color = [0.15, 0.18, 0.24];
    ax.YLabel.Color = [0.15, 0.18, 0.24];
end
