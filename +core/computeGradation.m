function grad = computeGradation(opening_mm, retained_g, pan_g)
% COMPUTEGRADATION Computes grain-size distribution curve and coefficients.
%   Inputs:
%     opening_mm - Vector of sieve opening sizes in mm (descending order)
%     retained_g - Vector of net soil mass retained on each sieve (grams)
%     pan_g      - (Optional) Mass retained in bottom pan (grams, default = 0)
%   Output:
%     grad       - Struct with pctPassing, gravelPct, sandPct, finesPct,
%                  D10, D30, D60, Cu, Cc, totalWeight

    if nargin < 3 || isempty(pan_g)
        pan_g = 0;
    end

    opening_mm = double(opening_mm(:));
    retained_g = double(retained_g(:));
    pan_g      = double(pan_g);

    % --- Defensive Input Validation ---
    if isempty(opening_mm) || numel(opening_mm) ~= numel(retained_g)
        error('Gradation:InvalidSize', 'Sieve opening sizes and retained weights must have the same length.');
    end
    if any(isnan(retained_g)) || isnan(pan_g)
        error('Gradation:MissingValue', 'Sieve weights cannot contain empty or NaN values. Enter 0 for empty sieves.');
    end
    if any(retained_g < 0) || pan_g < 0
        error('Gradation:NegativeWeight', 'Retained soil weights cannot be negative.');
    end

    totalWeight = sum(retained_g) + pan_g;
    if totalWeight <= 0
        error('Gradation:ZeroTotal', 'Total sample weight must be greater than 0 grams.');
    end

    % Ensure descending order of sieve sizes
    [opening_mm, sortIdx] = sort(opening_mm, 'descend');
    retained_g = retained_g(sortIdx);

    % Cumulative retained and Percent Passing
    cumRetained = cumsum(retained_g);
    pctPassing  = 100.0 * (1.0 - (cumRetained ./ totalWeight));
    pctPassing  = max(0, min(100, pctPassing));

    % Standard sieve boundary lookups (75 mm, #4 = 4.75 mm, #200 = 0.075 mm)
    pass75mm  = interpPctAtSize(opening_mm, pctPassing, 75.0);
    passNo4   = interpPctAtSize(opening_mm, pctPassing, 4.75);
    passNo10  = interpPctAtSize(opening_mm, pctPassing, 2.00);
    passNo40  = interpPctAtSize(opening_mm, pctPassing, 0.425);
    passNo200 = interpPctAtSize(opening_mm, pctPassing, 0.075);

    gravelPct = max(0, 100.0 - passNo4);
    finesPct  = max(0, passNo200);
    sandPct   = max(0, 100.0 - gravelPct - finesPct);

    % Semi-log interpolation for D10, D30, D60
    D10 = interpSizeAtPct(opening_mm, pctPassing, 10.0);
    D30 = interpSizeAtPct(opening_mm, pctPassing, 30.0);
    D60 = interpSizeAtPct(opening_mm, pctPassing, 60.0);

    if ~isnan(D10) && D10 > 0 && ~isnan(D60)
        Cu = D60 / D10;
    else
        Cu = NaN;
    end

    if ~isnan(D10) && D10 > 0 && ~isnan(D30) && ~isnan(D60) && D60 > 0
        Cc = (D30^2) / (D10 * D60);
    else
        Cc = NaN;
    end

    % Pack output struct
    grad.opening_mm  = opening_mm;
    grad.retained_g  = retained_g;
    grad.pan_g       = pan_g;
    grad.totalWeight = totalWeight;
    grad.pctPassing  = pctPassing;
    grad.pass75mm    = pass75mm;
    grad.passNo4     = passNo4;
    grad.passNo10    = passNo10;
    grad.passNo40    = passNo40;
    grad.passNo200   = passNo200;
    grad.gravelPct   = gravelPct;
    grad.sandPct     = sandPct;
    grad.finesPct    = finesPct;
    grad.coarsePct   = 100.0 - finesPct;
    grad.D10         = D10;
    grad.D30         = D30;
    grad.D60         = D60;
    grad.Cu          = Cu;
    grad.Cc          = Cc;
end

function pct = interpPctAtSize(sizes, pcts, targetSize)
    % Exact match check first
    idxExact = find(abs(sizes - targetSize) < 1e-6, 1);
    if ~isempty(idxExact)
        pct = pcts(idxExact);
        return;
    end
    if targetSize >= sizes(1)
        pct = pcts(1);
    elseif targetSize <= sizes(end)
        pct = pcts(end);
    else
        logS = log10(sizes);
        pct = interp1(logS, pcts, log10(targetSize), 'linear');
    end
end

function d = interpSizeAtPct(sizes, pcts, targetPct)
    if targetPct > max(pcts) || targetPct < min(pcts)
        d = NaN;
        return;
    end
    for k = 1:(numel(pcts) - 1)
        p1 = pcts(k);
        p2 = pcts(k + 1);
        if (p1 >= targetPct && p2 <= targetPct)
            if abs(p1 - p2) < 1e-9
                d = sizes(k);
            else
                logD1 = log10(sizes(k));
                logD2 = log10(sizes(k + 1));
                frac  = (targetPct - p1) / (p2 - p1);
                d     = 10^(logD1 + frac * (logD2 - logD1));
            end
            return;
        end
    end
    d = NaN;
end
