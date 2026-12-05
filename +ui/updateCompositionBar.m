function updateCompositionBar(ax, grad, themeMode)
% UPDATECOMPOSITIONBAR Renders a horizontal stacked grain-size fraction bar
%   (% Gravel, % Sand, % Fines) inside a UIAxes or standard axes component.
%   Maintained by: Paul Lanuza (Frontend Lead)

    if nargin < 3 || isempty(themeMode)
        axBg = ax.Color;
        if isnumeric(axBg) && numel(axBg) == 3 && all(axBg >= 0.5)
            themeMode = 'light';
        else
            themeMode = 'dark';
        end
    end
    isLight = strcmpi(char(themeMode), 'light');

    vals   = [grad.gravelPct, grad.sandPct, grad.finesPct];
    colors = [
        0.85, 0.55, 0.14;  % Gravel (Amber)
        0.02, 0.62, 0.78;  % Sand (Teal-Cyan)
        0.82, 0.30, 0.36   % Fines (Coral-Red)
    ];
    names = {
        sprintf('Gravel %.1f%%', vals(1)), ...
        sprintf('Sand %.1f%%',   vals(2)), ...
        sprintf('Fines %.1f%%',  vals(3))
    };

    cla(ax);
    hold(ax, 'on');
    bars = barh(ax, 1, vals, 'stacked', 'BarWidth', 0.56);
    for k = 1:3
        bars(k).FaceColor   = colors(k, :);
        bars(k).EdgeColor   = 'none';
        bars(k).DisplayName = names{k};
    end

    % Centered percentage label inside wider segments
    xStart = 0;
    for k = 1:3
        if vals(k) >= 12.0
            text(ax, xStart + vals(k) / 2.0, 1.0, sprintf('%.0f%%', vals(k)), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                'FontSize', 9, 'FontWeight', 'bold', 'Color', [1, 1, 1]);
        end
        xStart = xStart + vals(k);
    end

    xlim(ax, [0, 100]);
    ylim(ax, [0.45, 1.55]);
    yticks(ax, []);
    xticks(ax, [0, 25, 50, 75, 100]);
    xlabel(ax, 'Grain-Size Fractions (%)');
    grid(ax, 'on');
    lgd = legend(ax, 'Orientation', 'horizontal', 'Location', 'northoutside', 'Box', 'off');
    hold(ax, 'off');

    if isLight
        ax.Color     = [1, 1, 1];
        ax.XColor    = [0.15, 0.18, 0.24];
        ax.YColor    = [0.15, 0.18, 0.24];
        ax.GridColor = [0.78, 0.82, 0.86];
        ax.XLabel.Color = [0.15, 0.18, 0.24];
        if ~isempty(lgd) && isvalid(lgd)
            lgd.TextColor = [0.15, 0.18, 0.24];
        end
    end
end
