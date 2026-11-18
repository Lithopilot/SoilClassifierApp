function adv = evaluateSuitability(uscs, aash, grad, att, targetProject)
% EVALUATESUITABILITY Translates soil classification into practical construction
%   suitability ratings, compaction recommendations, and preliminary design ranges.

    if nargin < 5 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end
    targetProject = char(targetProject);
    sym = char(uscs.symbol);
    PI  = att.PI;
    LL  = att.LL;
    fines = grad.finesPct;

    % 1. Permeability / Drainage Speed Estimate (Hazen or USCS range)
    if ~isnan(grad.D10) && grad.D10 >= 0.05 && grad.D10 <= 3.0 && fines < 15.0
        k_val = 1.0 * (grad.D10^2); % Hazen approximation in cm/s (C = 1.0)
        k_str = sprintf('%.2e cm/s', k_val);
    elseif fines < 5.0
        k_str = '10^-1 to 10^-2 cm/s';
    elseif fines < 20.0
        k_str = '10^-3 to 10^-5 cm/s';
    elseif fines < 50.0
        k_str = '10^-5 to 10^-7 cm/s';
    else
        k_str = '10^-7 to 10^-9 cm/s';
    end

    if fines < 5.0
        drainage = sprintf('Free-Draining / Pervious (%s)', k_str);
    elseif fines <= 20.0
        drainage = sprintf('Moderate / Semi-Pervious (%s)', k_str);
    else
        drainage = sprintf('Poor / Impervious (%s)', k_str);
    end

    % 2. Shrink-Swell Hazard from Plasticity Index
    if PI < 15.0
        swellHazard = 'Low Risk (PI < 15)';
    elseif PI <= 25.0
        swellHazard = 'Moderate Risk (15 <= PI <= 25)';
    else
        swellHazard = 'High Expansive Risk (PI > 25)';
    end

    % 3. Compaction Equipment & Stabilization Advisory
    if strcmp(uscs.soilType, 'Coarse-Grained') && PI <= 15.0
        rollerType = 'Vibratory Smooth-Drum Roller';
        strengthEst = 'High bearing capacity (phi'' ~ 32-38 deg)';
    else
        rollerType = 'Sheepsfoot / Padfoot Roller';
        strengthEst = 'Moderate-to-low drained strength (phi'' ~ 20-28 deg)';
    end

    if PI > 20.0 || LL > 45.0
        stabilization = 'Lime or Cement stabilization recommended to control swell';
    elseif fines > 35.0
        stabilization = 'Strict moisture control near OMC required during compaction';
    else
        stabilization = 'None required; compact mechanically near OMC';
    end

    % 4. Target Construction Project Suitability Evaluation
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    switch targetProject
        case 'Highway Subgrade'
            if ismember(char(aash.group), {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'})
                rating = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason = sprintf('Rated %s under AASHTO; strong granular subgrade with low swell risk.', aash.group);
            elseif ismember(char(aash.group), {'A-2-6', 'A-2-7', 'A-4'})
                rating = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason = sprintf('Rated %s; requires proper drainage and moisture-controlled compaction.', aash.group);
            else
                rating = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason = sprintf('Rated %s; high clay/silt plasticity causes subgrade pumping and swelling.', aash.group);
            end

        case 'Shallow Building Foundation'
            if startsWith(sym, {'GW', 'GP', 'SW', 'SP'})
                rating = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason = 'High bearing capacity and negligible long-term consolidation settlement.';
            elseif startsWith(sym, {'GM', 'GC', 'SM', 'SC', 'CL'}) && PI <= 20.0
                rating = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason = 'Acceptable bearing capacity; check settlement and control groundwater.';
            else
                rating = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason = 'High compressibility or expansive clay hazard; consider deep foundations or soil replacement.';
            end

        case 'Retaining Wall Backfill'
            if fines <= 12.0 && PI <= 6.0
                rating = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason = 'Free-draining granular backfill prevents hydrostatic water pressure buildup.';
            elseif fines <= 25.0 && PI <= 15.0
                rating = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason = 'Semi-pervious; must install weep holes and geotextile filter drains.';
            else
                rating = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason = 'Poor drainage and high lateral swell pressure risk behind retaining walls.';
            end

        case 'Earth Dam / Pond Liner'
            if ismember(sym, {'CL', 'CH', 'GC', 'SC'}) && fines >= 25.0
                rating = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason = 'Low permeability clay/clayey soil provides an effective water-retaining barrier.';
            elseif ismember(sym, {'GM', 'SM', 'ML', 'CL-ML'}) && fines >= 15.0
                rating = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason = 'Moderate seepage; requires heavy compaction or bentonite/clay blending.';
            else
                rating = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason = sprintf('Coarse fraction is %.1f%%; too porous to retain water without excessive seepage.', grad.coarsePct);
            end

        otherwise
            rating = 'SUITABLE (GOOD)';
            badgeColor = GREEN;
            reason = 'Standard geotechnical criteria evaluated.';
    end

    adv.targetProject = string(targetProject);
    adv.rating        = string(rating);
    adv.badgeColor    = badgeColor;
    adv.reason        = string(reason);
    adv.drainage      = string(drainage);
    adv.swellHazard   = string(swellHazard);
    adv.rollerType    = string(rollerType);
    adv.stabilization = string(stabilization);
    adv.strengthEst   = string(strengthEst);
    adv.summaryLines  = {
        ['Verdict: ' rating];
        ['Reason: ' reason];
        ['Drainage: ' drainage];
        ['Swell Risk: ' swellHazard];
        ['Roller Type: ' rollerType];
        ['Stabilization: ' stabilization];
        ['Est. Strength: ' strengthEst]
    };
end
