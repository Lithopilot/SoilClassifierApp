function adv = evaluateSuitability(uscs, aash, grad, att, targetProject, depth_m)
% EVALUATESUITABILITY Translates soil classification into depth-aware
%   construction suitability ratings, compaction/ground-improvement guidance,
%   and preliminary engineering design ranges.
%
%   adv = core.evaluateSuitability(uscs, aash, grad, att, targetProject)
%   adv = core.evaluateSuitability(uscs, aash, grad, att, targetProject, depth_m)

    if nargin < 5 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end
    if nargin < 6 || isempty(depth_m)
        depth_m = NaN;
    elseif ischar(depth_m) || isstring(depth_m)
        depth_m = str2double(strtrim(char(depth_m)));
    end
    if ~isnumeric(depth_m) || ~isscalar(depth_m) || ~isfinite(depth_m) || depth_m < 0
        depth_m = NaN;
    else
        depth_m = double(depth_m);
    end

    targetProject = char(targetProject);
    sym   = char(uscs.symbol);
    PI    = att.PI;
    LL    = att.LL;
    fines = grad.finesPct;

    % Depth zone categorization
    if isnan(depth_m)
        depthZone = 'Unspecified (Assumed Shallow / Engineered Fill)';
    elseif depth_m <= 2.0
        depthZone = 'Shallow / Fill (<= 2.0 m)';
    elseif depth_m <= 5.0
        depthZone = 'Intermediate Stratum (2.0-5.0 m)';
    else
        depthZone = 'Deep In-Situ Stratum (> 5.0 m)';
    end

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

    % 3. Base Surface Compaction Equipment & Stabilization Advisory
    if strcmp(uscs.soilType, 'Coarse-Grained') && PI <= 15.0
        baseRoller  = 'Vibratory Smooth-Drum Roller';
        strengthEst = 'High bearing capacity (phi'' ~ 32-38 deg)';
    else
        baseRoller  = 'Sheepsfoot / Padfoot Roller';
        strengthEst = 'Moderate-to-low drained strength (phi'' ~ 20-28 deg)';
    end

    if PI > 20.0 || LL > 45.0
        stabilization = 'Lime or Cement stabilization recommended to control swell';
    elseif fines > 35.0
        stabilization = 'Strict moisture control near OMC required during compaction';
    else
        stabilization = 'None required; compact mechanically near OMC';
    end

    % 4. Target Construction Project Base Evaluation
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    switch targetProject
        case 'Highway Subgrade'
            if ismember(char(aash.group), {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'})
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = sprintf('Rated %s under AASHTO; strong granular subgrade with low swell risk.', aash.group);
            elseif ismember(char(aash.group), {'A-2-6', 'A-2-7', 'A-4'})
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = sprintf('Rated %s; requires proper drainage and moisture-controlled compaction.', aash.group);
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf('Rated %s; high clay/silt plasticity causes subgrade pumping and swelling.', aash.group);
            end

        case 'Shallow Building Foundation'
            if startsWith(sym, {'GW', 'GP', 'SW', 'SP'})
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'High bearing capacity and negligible long-term consolidation settlement.';
            elseif startsWith(sym, {'GM', 'GC', 'SM', 'SC', 'CL'}) && PI <= 20.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Acceptable bearing capacity; check settlement and control groundwater.';
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = 'High compressibility or expansive clay hazard; consider deep foundations or soil replacement.';
            end

        case 'Retaining Wall Backfill'
            if fines <= 12.0 && PI <= 6.0
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'Free-draining granular backfill prevents hydrostatic water pressure buildup.';
            elseif fines <= 25.0 && PI <= 15.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Semi-pervious; must install weep holes and geotextile filter drains.';
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = 'Poor drainage and high lateral swell pressure risk behind retaining walls.';
            end

        case 'Earth Dam / Pond Liner'
            if ismember(sym, {'CL', 'CH', 'GC', 'SC'}) && fines >= 25.0
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'Low permeability clay/clayey soil provides an effective water-retaining barrier.';
            elseif ismember(sym, {'GM', 'SM', 'ML', 'CL-ML'}) && fines >= 15.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Moderate seepage; requires heavy compaction or bentonite/clay blending.';
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf('Coarse fraction is %.1f%%; too porous to retain water without excessive seepage.', grad.coarsePct);
            end

        otherwise
            rating     = 'SUITABLE (GOOD)';
            badgeColor = GREEN;
            reason     = 'Standard geotechnical criteria evaluated.';
    end

    % 5. Depth-Aware Overrides for Compaction & Ground Improvement
    if strcmp(targetProject, 'Retaining Wall Backfill')
        rollerType = baseRoller;
        if ~isnan(depth_m) && depth_m > 2.0
            groundImprovement = sprintf(['Candidate borrow material from %.1f m depth: excavate, moisture-condition near OMC, ' ...
                'and compact in 200-300 mm lifts behind wall using %s.'], depth_m, baseRoller);
            reason = sprintf('Candidate borrow backfill (sampled at %.1f m): %s', depth_m, reason);
        else
            groundImprovement = sprintf('Compact in 200-300 mm thin lifts behind wall using %s with filter/weep drainage.', baseRoller);
        end
    elseif isnan(depth_m) || depth_m <= 2.0
        rollerType        = baseRoller;
        groundImprovement = sprintf('Shallow lift / subgrade treatment: compact near OMC with %s. %s', baseRoller, stabilization);
    elseif depth_m <= 5.0
        rollerType        = sprintf('Excavate & Lift-Compact / Ground Improvement (%.1f m exceeds surface roller reach)', depth_m);
        groundImprovement = sprintf(['Stratum at %.1f m lies below surface roller lift reach (~0.5-1.5 m): excavate and ' ...
            're-compact in lifts, undercut and replace, or apply ground improvement.'], depth_m);
        if strcmp(targetProject, 'Shallow Building Foundation') && (strcmp(uscs.soilType, 'Fine-Grained') || PI > 10.0)
            reason = sprintf('%s Stratum at %.1f m lies inside the footing stress bulb: check consolidation settlement and bearing capacity.', reason, depth_m);
            stabilization = sprintf('Undercut/replacement, structural fill mat, or preloading/stone columns (surface rolling ineffective at %.1f m).', depth_m);
        else
            reason = sprintf('%s Note: %.1f m lies below standard surface roller depth unless exposed by cut excavation.', reason, depth_m);
        end
    else
        rollerType = 'N/A — Deep In-Situ Stratum (> 5 m)';
        if strcmp(targetProject, 'Shallow Building Foundation')
            if strcmp(uscs.soilType, 'Fine-Grained')
                groundImprovement = sprintf(['Deep foundations (driven piles or bored shafts bypassing weak %s at %.1f m) or ' ...
                    'deep ground improvement (PVDs + preloading, stone columns, deep soil mixing); verify with SPT/CPT and consolidation tests.'], sym, depth_m);
                stabilization = 'Deep foundations or deep ground improvement (PVDs + preloading, stone columns, deep soil mixing) required; surface compaction ineffective.';
                reason = sprintf(['Deep fine-grained stratum at %.1f m (%s / %s): surface rollers are ineffective; ' ...
                    'evaluate deep foundations (piles/shafts) or deep ground improvement via SPT/CPT and consolidation testing.'], depth_m, sym, aash.group);
            elseif startsWith(sym, {'GW', 'GP', 'SW', 'SP'})
                groundImprovement = sprintf(['Potential competent deep bearing stratum at %.1f m (%s) for pile tips or drilled shafts; ' ...
                    'verify relative density and N-values via SPT/CPT.'], depth_m, sym);
                stabilization = 'No surface stabilization applicable below 5 m; verify density via SPT/CPT for deep foundation tip bearing.';
                reason = sprintf(['Clean/well-graded granular stratum at %.1f m (%s): potential competent deep bearing layer ' ...
                    'for driven piles or drilled shafts (verify relative density via SPT/CPT).'], depth_m, sym);
            else
                groundImprovement = sprintf('Evaluate in-situ bearing and settlement behavior at %.1f m via SPT/CPT before selecting deep foundation or improvement.', depth_m);
                stabilization = 'Surface rollers inapplicable below 5 m; assess deep soil mixing or pile support if loaded.';
                reason = sprintf('%s At %.1f m depth, verify in-situ SPT/CPT engineering properties.', reason, depth_m);
            end
        else
            groundImprovement = sprintf('Deep stratum at %.1f m lies below active %s zone unless exposed by deep cut/excavation; verify cut-slope stability and seepage.', depth_m, lower(targetProject));
            stabilization = sprintf('Not part of active shallow %s unless uncovered by deep cut; evaluate deep stability/seepage separately.', lower(targetProject));
            reason = sprintf('%s Note: At %.1f m depth, this layer sits below the active %s zone unless exposed by deep cut/excavation.', reason, depth_m, lower(targetProject));
        end
    end

    scopeNote = ['Disturbed index classification only (ASTM D2487 / AASHTO M 145). ' ...
        'Final bearing capacity, settlement, and seepage design require in-situ testing (SPT/CPT, triaxial, consolidation, permeability).'];

    % Pack backward-compatible and new fields
    adv.targetProject     = string(targetProject);
    adv.rating            = string(rating);
    adv.badgeColor        = badgeColor;
    adv.reason            = string(reason);
    adv.rationale         = string(reason);
    adv.drainage          = string(drainage);
    adv.swellHazard       = string(swellHazard);
    adv.swellRisk         = string(swellHazard);
    adv.rollerType        = string(rollerType);
    adv.roller            = string(rollerType);
    adv.stabilization     = string(stabilization);
    adv.strengthEst       = string(strengthEst);
    adv.shearStrength     = string(strengthEst);
    adv.depth_m           = depth_m;
    adv.depthZone         = string(depthZone);
    adv.groundImprovement = string(groundImprovement);
    adv.scopeNote         = string(scopeNote);
    adv.summaryLines      = {
        ['Verdict: ' rating];
        ['Depth Zone: ' depthZone];
        ['Reason: ' reason];
        ['Drainage: ' drainage];
        ['Swell Risk: ' swellHazard];
        ['Compaction / Improvement: ' rollerType];
        ['Stabilization: ' stabilization];
        ['Est. Strength: ' strengthEst]
    };
end
