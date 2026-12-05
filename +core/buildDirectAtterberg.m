function att = buildDirectAtterberg(LL, PL, isNonPlastic)
% BUILDDIRECTATTERBERG Constructs an Atterberg struct directly from slider/numeric
%   LL and PL overrides (Tier 1 quick entry) matching computeAtterberg's struct shape.
%   Inputs:
%     LL           - Liquid Limit (%)
%     PL           - Plastic Limit (%)
%     isNonPlastic - (Optional) Logical flag for Non-Plastic soil (default = false)
%   Output:
%     att          - Struct with LL, PL, PI, R2=NaN, slope=NaN, isNonPlastic,
%                    and isDirectOverride=true

    if nargin < 3 || isempty(isNonPlastic)
        isNonPlastic = false;
    end

    if logical(isNonPlastic)
        att.LL               = 0;
        att.PL               = 0;
        att.PI               = 0;
        att.llBlows          = [];
        att.llWater          = [];
        att.slope            = NaN;
        att.intercept        = NaN;
        att.R2               = NaN;
        att.isNonPlastic     = true;
        att.isDirectOverride = true;
        return;
    end

    if isempty(LL) || isempty(PL) || ~isnumeric(LL) || ~isnumeric(PL) || ...
            ~isscalar(LL) || ~isscalar(PL) || ~isfinite(LL) || ~isfinite(PL)
        error('Atterberg:InvalidDirectInput', 'Liquid Limit and Plastic Limit must be finite numeric scalars.');
    end

    LL = double(LL);
    PL = double(PL);

    if LL < 0 || PL < 0
        error('Atterberg:NegativeLimit', 'Liquid Limit and Plastic Limit cannot be negative.');
    end

    if PL > LL
        error('Atterberg:InvalidPI', 'Plastic Limit (%.2f%%) exceeds Liquid Limit (%.2f%%). Check slider or lab inputs.', PL, LL);
    end

    PI = LL - PL;

    att.LL               = LL;
    att.PL               = PL;
    att.PI               = PI;
    att.llBlows          = [];
    att.llWater          = [];
    att.slope            = NaN;
    att.intercept        = NaN;
    att.R2               = NaN;
    att.isNonPlastic     = (PI == 0);
    att.isDirectOverride = true;
end
