function att = computeAtterberg(llBlows, llWaterContent, plWaterContent)
% COMPUTEATTERBERG Computes Liquid Limit (N=25 semi-log fit), Plastic Limit, and PI.
%   Inputs:
%     llBlows        - Vector of blow counts N for Liquid Limit trials (>= 2 trials)
%     llWaterContent - Vector of water contents (%) corresponding to llBlows
%     plWaterContent - Vector of water contents (%) for Plastic Limit trials (>= 1 trial)
%   Output:
%     att            - Struct with LL, PL, PI, slope, intercept, R2, isNonPlastic

    llBlows        = double(llBlows(:));
    llWaterContent = double(llWaterContent(:));
    plWaterContent = double(plWaterContent(:));

    % Remove any completely blank (NaN) rows if user left trailing empty cells
    validLL = ~isnan(llBlows) & ~isnan(llWaterContent) & (llBlows > 0) & (llWaterContent > 0);
    llBlows        = llBlows(validLL);
    llWaterContent = llWaterContent(validLL);

    validPL = ~isnan(plWaterContent) & (plWaterContent > 0);
    plWaterContent = plWaterContent(validPL);

    % Handle Non-Plastic (NP) soils cleanly if user enters 0 for all Atterberg trials
    if isempty(llBlows) && isempty(plWaterContent)
        att.LL           = 0;
        att.PL           = 0;
        att.PI           = 0;
        att.llBlows      = [];
        att.llWater      = [];
        att.slope        = NaN;
        att.intercept    = NaN;
        att.R2               = NaN;
        att.isNonPlastic     = true;
        att.isDirectOverride = false;
        return;
    end

    if numel(llBlows) < 2
        error('Atterberg:InsufficientLL', '%s', 'Enter at least 2 valid Liquid Limit trials (Blows and Water Content %).');
    end
    if numel(unique(llBlows)) < 2
        error('Atterberg:DuplicateBlows', 'Liquid Limit trials must have at least 2 distinct blow counts.');
    end
    if isempty(plWaterContent)
        error('Atterberg:InsufficientPL', '%s', 'Enter at least 1 valid Plastic Limit water content (%).');
    end

    % Semi-log linear regression: w = m * log10(N) + b
    x = log10(llBlows);
    y = llWaterContent;
    p = polyfit(x, y, 1);

    LL = polyval(p, log10(25.0));
    PL = mean(plWaterContent);
    PI = LL - PL;

    % Goodness of fit (R^2)
    yPred = polyval(p, x);
    ssRes = sum((y - yPred).^2);
    ssTot = sum((y - mean(y)).^2);
    if ssTot > 0
        R2 = 1 - (ssRes / ssTot);
    else
        R2 = 1.0;
    end

    if PI < -0.5
        error('Atterberg:InvalidPI', 'Computed Plastic Limit (%.2f%%) exceeds Liquid Limit (%.2f%%). Check lab inputs.', PL, LL);
    end
    PI = max(0, PI);

    att.LL           = LL;
    att.PL           = PL;
    att.PI           = PI;
    att.llBlows      = llBlows;
    att.llWater      = llWaterContent;
    att.slope        = p(1);
    att.intercept    = p(2);
    att.R2               = R2;
    att.isNonPlastic     = (PI == 0);
    att.isDirectOverride = false;
end
