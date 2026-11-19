function profile = evaluateBoreholeProfile(rawSamples, targetProject)
% EVALUATEBOREHOLEPROFILE Evaluates an entire multi-depth borehole log
%   stratigraphically (shallowest to deepest) for a target construction project.
%
%   profile = core.evaluateBoreholeProfile(rawSamples, targetProject)
%   Outputs:
%     profile.targetProject    - Target project string
%     profile.rating           - Overall site/profile suitability rating
%     profile.badgeColor       - RGB color corresponding to profile.rating
%     profile.governingStratum - SampleID of the governing stratum
%     profile.headline         - Short site-level engineering headline
%     profile.rationale        - Stratigraphic engineering explanation
%     profile.recommendations  - String column vector of actionable field recommendations
%     profile.orderedSummary   - Depth-sorted stratum summary table
%     profile.scopeNote        - Testing/design scope disclaimer

    if nargin < 2 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end
    targetProject = char(targetProject);

    if isempty(rawSamples) || ~isstruct(rawSamples)
        error('BoreholeProfile:EmptyInput', 'Provide at least one classified sample in rawSamples.');
    end

    n = numel(rawSamples);
    depths = nan(n, 1);
    for k = 1:n
        if isfield(rawSamples(k), 'depth_m') && isnumeric(rawSamples(k).depth_m) && ...
                isscalar(rawSamples(k).depth_m) && isfinite(rawSamples(k).depth_m)
            depths(k) = double(rawSamples(k).depth_m);
        elseif isfield(rawSamples(k), 'SampleID')
            depths(k) = parseDepthFallback(rawSamples(k).SampleID);
        end
    end

    % Sort shallowest to deepest; NaN depths trail at end while preserving order
    sortKeys = depths;
    sortKeys(isnan(sortKeys)) = Inf;
    [~, order] = sort(sortKeys);
    sorted = rawSamples(order);
    sortedDepths = depths(order);

    % Re-evaluate every stratum at targetProject and build ordered summary
    SampleID         = strings(n, 1);
    Depth_m          = sortedDepths;
    USCS             = strings(n, 1);
    AASHTO           = strings(n, 1);
    Fines_pct        = zeros(n, 1);
    LL_pct           = nan(n, 1);
    PI_pct           = nan(n, 1);
    LayerSuitability = strings(n, 1);
    DepthZone        = strings(n, 1);

    evalAdv = cell(n, 1);
    for k = 1:n
        s = sorted(k);
        d = sortedDepths(k);
        adv = core.evaluateSuitability(s.uscs, s.aash, s.grad, s.att, targetProject, d);
        evalAdv{k} = adv;

        SampleID(k)         = string(s.SampleID);
        USCS(k)             = s.uscs.symbol;
        AASHTO(k)           = s.aash.fullCode;
        Fines_pct(k)        = round(s.grad.finesPct, 1);
        if ~(s.att.isNonPlastic && isempty(s.att.llBlows))
            LL_pct(k) = round(s.att.LL, 1);
            PI_pct(k) = round(s.att.PI, 1);
        end
        LayerSuitability(k) = adv.rating;
        DepthZone(k)        = adv.depthZone;
    end

    orderedSummary = table(SampleID, Depth_m, USCS, AASHTO, Fines_pct, LL_pct, PI_pct, LayerSuitability, DepthZone);

    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    switch targetProject
        case 'Highway Subgrade'
            [rating, badgeColor, govID, headline, rationale, recs] = ...
                evalHighwayProfile(sorted, sortedDepths, evalAdv);

        case 'Earth Dam / Pond Liner'
            [rating, badgeColor, govID, headline, rationale, recs] = ...
                evalPondLinerProfile(sorted, sortedDepths);

        case 'Shallow Building Foundation'
            [rating, badgeColor, govID, headline, rationale, recs] = ...
                evalFoundationProfile(sorted, sortedDepths);

        case 'Retaining Wall Backfill'
            [rating, badgeColor, govID, headline, rationale, recs] = ...
                evalBackfillProfile(sorted, sortedDepths);

        otherwise
            [rating, badgeColor, govID, headline, rationale, recs] = ...
                evalHighwayProfile(sorted, sortedDepths, evalAdv);
    end

    profile.targetProject    = string(targetProject);
    profile.rating           = string(rating);
    profile.badgeColor       = badgeColor;
    profile.governingStratum = string(govID);
    profile.headline         = string(headline);
    profile.rationale        = string(rationale);
    profile.recommendations  = string(recs(:));
    profile.orderedSummary   = orderedSummary;
    profile.scopeNote        = evalAdv{1}.scopeNote;
end

function [rating, color, govID, headline, rationale, recs] = evalHighwayProfile(sorted, depths, evalAdv)
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    activeIdx = find(~isnan(depths) & depths <= 1.5);
    if isempty(activeIdx)
        activeIdx = 1;
    end

    worstSev = 0;
    govIdx   = activeIdx(1);
    for idx = activeIdx(:)'
        sev = ratingSeverity(evalAdv{idx}.rating);
        if sev > worstSev
            worstSev = sev;
            govIdx   = idx;
        end
    end

    gov   = sorted(govIdx);
    govID = char(gov.SampleID);
    advG  = evalAdv{govIdx};

    if worstSev == 3
        rating = 'UNSUITABLE (POOR)'; color = RED;
        headline = sprintf('Unsuitable Active Subgrade (%s at %s)', char(gov.uscs.symbol), govID);
    elseif worstSev == 2
        rating = 'CAUTION (FAIR)'; color = YELLOW;
        headline = sprintf('Marginal Active Subgrade (%s at %s)', char(gov.uscs.symbol), govID);
    else
        rating = 'SUITABLE (GOOD)'; color = GREEN;
        headline = sprintf('Suitable Active Subgrade (%s at %s)', char(gov.uscs.symbol), govID);
    end

    rationale = sprintf('Highway pavement performance is governed by the shallow active zone (<= 1.5 m). Governing stratum %s (%s, %s): %s', ...
        govID, char(gov.uscs.symbol), gov.aash.fullCode, char(advG.reason));

    recs = {
        sprintf('Proof-roll and compact active subgrade (%s) using %s.', govID, char(advG.rollerType));
        sprintf('Stabilization: %s', char(advG.stabilization));
        'Verify CBR / resilient modulus on active subgrade strata; deeper layers (> 1.5 m) only govern inside deep cut sections.'
    };
end

function [rating, color, govID, headline, rationale, recs] = evalPondLinerProfile(sorted, depths)
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    capIdx = find(~isnan(depths) & depths <= 2.0);
    if isempty(capIdx)
        capIdx = 1;
    end

    isClayCap   = false(numel(capIdx), 1);
    isPervious  = false(numel(sorted), 1);
    for k = 1:numel(sorted)
        sym   = char(sorted(k).uscs.symbol);
        fines = sorted(k).grad.finesPct;
        isPervious(k) = startsWith(sym, {'GW', 'GP', 'SW', 'SP'}) || fines < 15.0;
    end

    capPerviousIdx = [];
    for j = 1:numel(capIdx)
        idx   = capIdx(j);
        sym   = char(sorted(idx).uscs.symbol);
        fines = sorted(idx).grad.finesPct;
        isClayCap(j) = ismember(sym, {'CL', 'CH', 'GC', 'SC'}) && fines >= 25.0;
        if isPervious(idx) && isempty(capPerviousIdx)
            capPerviousIdx = idx;
        end
    end

    deeperIdx          = setdiff(1:numel(sorted), capIdx);
    deeperPerviousIdx  = deeperIdx(isPervious(deeperIdx));

    if ~isempty(capPerviousIdx)
        gov   = sorted(capPerviousIdx);
        govID = char(gov.SampleID);
        rating = 'UNSUITABLE (POOR)'; color = RED;
        headline = sprintf('Unsuitable Natural Pond Liner — Pervious %s at Surface (%s)', char(gov.uscs.symbol), govID);
        rationale = sprintf(['Top containment stratum %s (%s, %.1f%% fines) is highly pervious and will cause excessive seepage ' ...
            'regardless of any deeper clay strata.'], govID, char(gov.uscs.symbol), gov.grad.finesPct);
        recs = {
            'Do NOT rely on in-situ natural soils as an unlined water-retaining barrier.';
            'Install an engineered HDPE or GCL geomembrane liner, or import and compact >= 1.0 m of low-permeability clay (CL/CH).';
            'Provide protective bedding and underdrainage beneath any synthetic liner over coarse gravel/sand.'
        };
    elseif any(isClayCap) && ~isempty(deeperPerviousIdx)
        clayPos = capIdx(find(isClayCap, 1, 'first'));
        deepPos = deeperPerviousIdx(1);
        gov     = sorted(clayPos);
        deepS   = sorted(deepPos);
        govID   = char(gov.SampleID);
        rating  = 'CAUTION (FAIR)'; color = YELLOW;
        headline = sprintf('Natural Clay Cap (%s) Over Pervious Granular Stratum (%s)', govID, char(deepS.SampleID));
        rationale = sprintf(['Upper clay layer %s (%s, %.1f%% fines) provides an effective seepage barrier, but deeper pervious %s ' ...
            'at %s (%s) creates a puncture and internal-erosion (piping) hazard if the clay cap is over-excavated.'], ...
            govID, char(gov.uscs.symbol), gov.grad.finesPct, char(deepS.uscs.symbol), char(deepS.SampleID), fmtDepth(depths(deepPos)));
        recs = {
            sprintf('Maintain at least 1.0 to 1.5 m of intact compacted clay (%s) below final pond invert; prevent excavation puncture.', govID);
            sprintf('Verify Terzaghi filter criteria or install geotextile separation against piping into underlying %s (%s).', char(deepS.uscs.symbol), char(deepS.SampleID));
            'Rework and moisture-condition the upper clay liner with a sheepsfoot/padfoot roller and confirm k <= 1e-7 cm/s.'
        };
    elseif all(isClayCap)
        gov   = sorted(capIdx(1));
        govID = char(gov.SampleID);
        rating = 'SUITABLE (GOOD)'; color = GREEN;
        headline = sprintf('Suitable Natural Clay Containment Cap (%s at %s)', char(gov.uscs.symbol), govID);
        rationale = sprintf('Shallow containment zone (%s, %s, %.1f%% fines) consists of low-permeability clayey soil.', ...
            govID, char(gov.uscs.symbol), gov.grad.finesPct);
        recs = {
            sprintf('Scarify, moisture-condition, and compact top clay (%s) with a sheepsfoot/padfoot roller.', govID);
            'Confirm minimum compacted liner thickness (>= 1.0 m) and verify laboratory permeability (k <= 1e-7 cm/s).'
        };
    else
        gov   = sorted(capIdx(1));
        govID = char(gov.SampleID);
        rating = 'CAUTION (FAIR)'; color = YELLOW;
        headline = sprintf('Semi-Pervious Top Cap (%s at %s) — Enhancement Recommended', char(gov.uscs.symbol), govID);
        rationale = sprintf('Top containment layer %s (%s, %.1f%% fines) exhibits moderate permeability and requires amendment or lining.', ...
            govID, char(gov.uscs.symbol), gov.grad.finesPct);
        recs = {
            'Blend upper soil with bentonite/clay or install a geomembrane liner to meet seepage limits.';
            'Avoid excavating into deeper pervious strata and evaluate filter protection if granular zones exist below.'
        };
    end
end

function [rating, color, govID, headline, rationale, recs] = evalFoundationProfile(sorted, depths)
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    bulbIdx = find(~isnan(depths) & depths <= 5.0);
    if isempty(bulbIdx)
        bulbIdx = 1;
    end

    % Inspect shallow stress bulb (0 - 5.0 m) for weakest/most expansive stratum
    worstScore = 0;
    govIdx     = bulbIdx(1);
    for idx = bulbIdx(:)'
        s     = sorted(idx);
        sym   = char(s.uscs.symbol);
        agrp  = char(s.aash.group);
        PI    = s.att.PI;

        if ismember(sym, {'CH', 'MH'}) || ismember(agrp, {'A-7-5', 'A-7-6'}) || (strcmp(sym, 'CL') && PI > 20.0)
            score = 3;
        elseif ismember(sym, {'CL', 'ML', 'CL-ML', 'GM', 'GC', 'SM', 'SC'})
            score = 2;
        else
            score = 1;
        end

        if score > worstScore
            worstScore = score;
            govIdx     = idx;
        end
    end

    gov   = sorted(govIdx);
    govID = char(gov.SampleID);

    % Check for competent granular bearing stratum below governing layer
    deeperBearingIdx = [];
    for k = (govIdx + 1):numel(sorted)
        symK = char(sorted(k).uscs.symbol);
        if startsWith(symK, {'GW', 'GP', 'SW', 'SP'})
            deeperBearingIdx = k;
            break;
        end
    end

    if worstScore == 3
        rating = 'UNSUITABLE (POOR)'; color = RED;
        headline = sprintf('Weak / Expansive Stratum Inside Footing Zone (%s: %s)', govID, char(gov.uscs.symbol));
        if ~isempty(deeperBearingIdx)
            deepS = sorted(deeperBearingIdx);
            rationale = sprintf(['Compressible/expansive %s (%s, LL=%.1f%%, PI=%.1f%%) at %s (%s) lies inside the 0-5.0 m ' ...
                'shallow footing stress bulb. Competent granular %s exists deeper at %s (%s), enabling load transfer via deep foundations.'], ...
                char(gov.uscs.symbol), gov.aash.fullCode, gov.att.LL, gov.att.PI, govID, fmtDepth(depths(govIdx)), ...
                char(deepS.uscs.symbol), char(deepS.SampleID), fmtDepth(depths(deeperBearingIdx)));
            recs = {
                sprintf('Avoid conventional shallow spread footings bearing above %s (%s).', govID, char(gov.uscs.symbol));
                sprintf('Transfer building loads through %s down into the deeper %s stratum (%s at %s) using driven piles or drilled shafts.', ...
                    govID, char(deepS.uscs.symbol), char(deepS.SampleID), fmtDepth(depths(deeperBearingIdx)));
                'Perform SPT/CPT borings and 1-D consolidation / swell testing to verify bearing depth and pile end-bearing resistance.'
            };
        else
            rationale = sprintf(['Compressible/expansive %s (%s, LL=%.1f%%, PI=%.1f%%) at %s (%s) governs the 0-5.0 m ' ...
                'shallow foundation influence zone with excessive settlement and swell hazard.'], ...
                char(gov.uscs.symbol), gov.aash.fullCode, gov.att.LL, gov.att.PI, govID, fmtDepth(depths(govIdx)));
            recs = {
                'Avoid unimproved shallow footings; evaluate deep foundations, stiffened mat foundations, or full undercut-and-replace.';
                'Conduct SPT/CPT soundings, triaxial shear, and 1-D consolidation/swell tests before final foundation sizing.'
            };
        end
    elseif worstScore == 2
        rating = 'CAUTION (FAIR)'; color = YELLOW;
        headline = sprintf('Moderate-Bearing Stratum Inside Footing Zone (%s: %s)', govID, char(gov.uscs.symbol));
        if ~isempty(deeperBearingIdx)
            deepS = sorted(deeperBearingIdx);
            rationale = sprintf(['Stratum %s (%s at %s) governs shallow settlement inside 0-5.0 m; deeper %s at %s (%s) ' ...
                'provides an alternative bearing layer if settlements exceed tolerable limits.'], ...
                govID, char(gov.uscs.symbol), fmtDepth(depths(govIdx)), char(deepS.uscs.symbol), char(deepS.SampleID), fmtDepth(depths(deeperBearingIdx)));
            recs = {
                'Evaluate total and differential footing settlement via SPT/CPT and laboratory consolidation testing.';
                sprintf('Consider deep foundations seated in %s (%s) if column loads require minimal settlement.', char(deepS.SampleID), char(deepS.uscs.symbol))
            };
        else
            rationale = sprintf('Stratum %s (%s at %s) lies inside 0-5.0 m and requires settlement and groundwater verification.', ...
                govID, char(gov.uscs.symbol), fmtDepth(depths(govIdx)));
            recs = {
                'Confirm allowable bearing pressure and settlement via SPT/CPT and groundwater monitoring.';
                'Compact shallow subgrade lifts carefully and maintain positive surface drainage around footings.'
            };
        end
    else
        rating = 'SUITABLE (GOOD)'; color = GREEN;
        headline = sprintf('Competent Granular Profile Across Footing Zone (%s)', govID);
        rationale = sprintf('All strata within the 0-5.0 m shallow foundation zone (governed by %s, %s) are competent clean/well-graded granular soils.', ...
            govID, char(gov.uscs.symbol));
        recs = {
            'Proceed with shallow spread or strip footings after verifying in-situ density via SPT/CPT.';
            'Compact footing subgrades with a vibratory smooth-drum or plate compactor prior to concrete placement.'
        };
    end
end

function [rating, color, govID, headline, rationale, recs] = evalBackfillProfile(sorted, depths)
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    acceptList = strings(0, 1);
    condList   = strings(0, 1);
    rejectList = strings(0, 1);

    for k = 1:numel(sorted)
        s     = sorted(k);
        label = sprintf('%s (%s, %s)', char(s.SampleID), char(s.uscs.symbol), fmtDepth(depths(k)));
        fines = s.grad.finesPct;
        PI    = s.att.PI;

        if fines <= 12.0 && PI <= 6.0
            acceptList(end+1, 1) = string(label);
        elseif fines <= 25.0 && PI <= 15.0
            condList(end+1, 1)   = string(label);
        else
            rejectList(end+1, 1) = string(label);
        end
    end

    govID = char(sorted(1).SampleID);
    if ~isempty(acceptList)
        govID = char(extractBefore(acceptList(1), ' ('));
    elseif ~isempty(condList)
        govID = char(extractBefore(condList(1), ' ('));
    end

    if isempty(condList) && isempty(rejectList)
        rating = 'SUITABLE (GOOD)'; color = GREEN;
        headline = 'All Borehole Strata Acceptable as Retaining Wall Borrow Backfill';
    elseif ~isempty(acceptList) || ~isempty(condList)
        rating = 'CAUTION (FAIR)'; color = YELLOW;
        headline = sprintf('Selective Borrow Screening Required (%d Acceptable, %d Conditional, %d Rejected)', ...
            numel(acceptList), numel(condList), numel(rejectList));
    else
        rating = 'UNSUITABLE (POOR)'; color = RED;
        headline = 'All Borehole Strata Rejected for Retaining Wall Backfill';
    end

    acceptTxt = joinOrNone(acceptList);
    condTxt   = joinOrNone(condList);
    rejectTxt = joinOrNone(rejectList);

    rationale = sprintf('Borrow screening — Acceptable: %s | Conditional (needs drains): %s | Rejected: %s.', ...
        acceptTxt, condTxt, rejectTxt);

    recs = {
        sprintf('Acceptable free-draining borrow: %s', acceptTxt);
        sprintf('Conditional borrow (requires weep holes + geotextile filter): %s', condTxt);
        sprintf('Reject & waste/stockpile away from wall zone: %s', rejectTxt);
        'Place approved borrow in 200-300 mm lifts using vibratory smooth-drum or hand-guided compaction behind wall.'
    };
end

function sev = ratingSeverity(rating)
    r = upper(char(rating));
    if contains(r, 'UNSUITABLE')
        sev = 3;
    elseif contains(r, 'CAUTION')
        sev = 2;
    else
        sev = 1;
    end
end

function txt = fmtDepth(d)
    if isnan(d)
        txt = 'depth N/A';
    else
        txt = sprintf('%.1f m', d);
    end
end

function txt = joinOrNone(arr)
    if isempty(arr)
        txt = 'None';
    else
        txt = char(strjoin(arr, '; '));
    end
end

function d = parseDepthFallback(sampleID)
    tok = regexp(char(sampleID), '(?:^|[_\-\s])(\d+(?:\.\d+)?)\s*m(?=$|[^A-Za-z0-9])', 'tokens', 'once');
    if isempty(tok)
        d = NaN;
    else
        d = str2double(tok{1});
    end
end
