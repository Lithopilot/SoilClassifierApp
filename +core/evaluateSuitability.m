function adv = evaluateSuitability(uscs, aash, grad, att, targetProject)
% EVALUATESUITABILITY Translates soil classification into single-sample
%   construction suitability ratings, compaction/stabilization guidance,
%   and preliminary engineering ranges aligned with Philippine preliminary
%   screening standards (NSCP 2015, DPWH Blue Book Vol. II).
%
%   adv = core.evaluateSuitability(uscs, aash, grad, att, targetProject)

    if nargin < 5 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end
    targetProject = char(targetProject);

    sym   = char(uscs.symbol);
    PI    = att.PI;
    LL    = att.LL;
    fines = grad.finesPct;

    % Check passing 75 mm (3-in.) for DPWH Blue Book Item 104.2 Selected Borrow
    if isfield(grad, 'pass75mm') && isfinite(grad.pass75mm)
        pass75mm = grad.pass75mm;
    elseif isfield(grad, 'opening_mm') && isfield(grad, 'pctPassing') && ~isempty(grad.opening_mm)
        idx75 = find(abs(grad.opening_mm - 75.0) < 1e-6, 1);
        if ~isempty(idx75)
            pass75mm = grad.pctPassing(idx75);
        else
            pass75mm = grad.pctPassing(1);
        end
    else
        pass75mm = 100.0;
    end

    % 1. Permeability / Drainage Speed Estimate (Hazen restricted to clean uniform sands, or USCS range)
    isHazenValid = ~isnan(grad.D10) && grad.D10 >= 0.05 && grad.D10 <= 3.0 && ...
        fines < 5.0 && ~isnan(grad.Cu) && grad.Cu <= 5.0;
    if isHazenValid
        k_val = 1.0 * (grad.D10^2); % Hazen approximation in cm/s (C = 1.0)
        k_str = sprintf('%.2e cm/s; Hazen est. for uniform clean sand, C=1.0', k_val);
    elseif fines < 5.0
        k_str = '10^-1 to 10^-2 cm/s (USCS est.)';
    elseif fines < 20.0
        k_str = '10^-3 to 10^-5 cm/s (USCS est.)';
    elseif fines < 50.0
        k_str = '10^-5 to 10^-7 cm/s (USCS est.)';
    else
        k_str = '10^-7 to 10^-9 cm/s (USCS est.)';
    end

    if fines < 5.0
        drainage = sprintf('Free-Draining / Pervious (%s)', k_str);
    elseif fines <= 20.0
        drainage = sprintf('Moderate / Semi-Pervious (%s)', k_str);
    else
        drainage = sprintf('Poor / Impervious (%s)', k_str);
    end

    % 2. Shrink-Swell Hazard from Plasticity Index & NSCP 2015 Sec. 303.5
    if PI < 15.0
        swellHazard = 'Low Risk (PI < 15)';
    elseif PI <= 25.0
        if fines > 10.0
            swellHazard = 'Moderate Risk (15 <= PI <= 25; confirm NSCP 2015 Sec. 303.5 via hydrometer <5 um or ASTM D4829 EI > 20)';
        else
            swellHazard = 'Moderate Risk (15 <= PI <= 25)';
        end
    else
        if fines > 10.0
            swellHazard = 'High Expansive Risk (PI > 25; confirm NSCP 2015 Sec. 303.5 via hydrometer <5 um or ASTM D4829 EI > 20)';
        else
            swellHazard = 'High Expansive Risk (PI > 25)';
        end
    end

    % 3. Compaction Equipment, Index-Based Strength Advisory & Stabilization
    if strcmp(uscs.soilType, 'Coarse-Grained') && PI <= 15.0
        rollerType  = 'Vibratory Smooth-Drum Roller';
        strengthEst = 'Index-based preliminary range (phi'' ~ 32-38 deg for dense-to-medium coarse) — verify in-situ density via SPT';
    else
        rollerType  = 'Sheepsfoot / Padfoot Roller';
        strengthEst = 'Index-based preliminary range (phi'' ~ 20-28 deg for drained fines) — verify in-situ consistency via SPT/triaxial';
    end

    if PI > 20.0 || LL > 45.0
        stabilization = 'Lime or Cement stabilization recommended to control swell';
    elseif fines > 35.0
        stabilization = 'Strict moisture control near OMC required during compaction';
    else
        stabilization = 'None required; compact mechanically near OMC';
    end

    % DPWH Blue Book Vol. II Item 104.2 criteria
    isDPWHUnsuitable     = (LL > 80.0) || (PI > 55.0);
    isDPWHSelectedBorrow = (pass75mm >= 99.99) && (fines <= 15.0) && (LL <= 30.0) && (PI <= 6.0);

    % 4. Target Construction Project Evaluation
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    switch targetProject
        case 'Highway Subgrade'
            if isDPWHUnsuitable
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf(['Rated %s; disqualified as Unsuitable Material under DPWH Blue Book Item 104.2 ' ...
                    '(LL = %.1f%% > 80%% or PI = %.1f%% > 55%%) — undercut and replace per Item 102.'], aash.group, LL, PI);
            elseif ismember(char(aash.group), {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'})
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = sprintf('Rated %s under AASHTO; strong granular subgrade with low swell risk.', aash.group);
                if isDPWHSelectedBorrow
                    reason = [reason ' Meets DPWH Blue Book Item 104.2 Selected Borrow for Topping criteria (100% pass 75 mm, fines <= 15%, LL <= 30, PI <= 6).'];
                end
            elseif ismember(char(aash.group), {'A-2-6', 'A-2-7', 'A-4'})
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = sprintf('Rated %s; requires proper drainage and moisture-controlled compaction.', aash.group);
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf('Rated %s; high clay/silt plasticity causes subgrade pumping and swelling.', aash.group);
            end
            compactionAdvice = sprintf('%s — compact in <= 200 mm loose lifts near OMC (DPWH Blue Book Item 104.3).', rollerType);

        case 'Shallow Building Foundation'
            if startsWith(sym, {'GW', 'GP', 'SW', 'SP'})
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'Favorable granular index profile with low long-term consolidation settlement (verify relative density via SPT).';
            elseif startsWith(sym, {'GM', 'GC', 'SM', 'SC', 'CL'}) && PI <= 20.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Moderate bearing potential; verify settlement, SPT N-values, and groundwater control.';
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = 'High compressibility or expansive clay hazard; consider deep foundations or soil replacement.';
            end
            compactionAdvice = sprintf('%s — proof-roll and compact structural fill lifts near OMC; verify bearing capacity via SPT.', rollerType);

        case 'Retaining Wall Backfill'
            if isDPWHUnsuitable
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf(['Disqualified as Unsuitable Material under DPWH Blue Book Item 104.2 ' ...
                    '(LL = %.1f%% > 80%% or PI = %.1f%% > 55%%); severe lateral swell pressure and poor drainage risk.'], LL, PI);
            elseif fines <= 12.0 && PI <= 6.0
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'Free-draining granular backfill prevents hydrostatic water pressure buildup.';
                if isDPWHSelectedBorrow
                    reason = [reason ' Meets DPWH Blue Book Item 104.2 Selected Borrow criteria (100% pass 75 mm, fines <= 15%, LL <= 30, PI <= 6).'];
                end
            elseif fines <= 25.0 && PI <= 15.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Semi-pervious; must install weep holes and geotextile filter drains.';
                if isDPWHSelectedBorrow
                    reason = [reason ' Meets DPWH Blue Book Item 104.2 Selected Borrow index limits (fines <= 15%, LL <= 30, PI <= 6).'];
                end
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = 'Poor drainage and high lateral swell pressure risk behind retaining walls.';
            end
            compactionAdvice = sprintf('%s — place in <= 200 mm loose lifts (DPWH Item 104.3) behind wall with filter/weep drainage.', rollerType);

        case 'Earth Dam / Pond Liner'
            if ismember(sym, {'CL', 'CH', 'GC', 'SC'}) && fines >= 25.0
                rating     = 'SUITABLE (GOOD)';
                badgeColor = GREEN;
                reason     = 'Low permeability clay/clayey soil provides an effective water-retaining barrier (confirm lab k <= 1e-7 cm/s).';
            elseif ismember(sym, {'GM', 'SM', 'ML', 'CL-ML'}) && fines >= 15.0
                rating     = 'CAUTION (FAIR)';
                badgeColor = YELLOW;
                reason     = 'Moderate seepage; requires heavy compaction or bentonite/clay blending.';
            else
                rating     = 'UNSUITABLE (POOR)';
                badgeColor = RED;
                reason     = sprintf('Coarse fraction is %.1f%%; too porous to retain water without excessive seepage.', grad.coarsePct);
            end
            compactionAdvice = sprintf('%s — knead-compact wet of OMC to minimize permeability and verify lab hydraulic conductivity.', rollerType);

        otherwise
            rating           = 'SUITABLE (GOOD)';
            badgeColor       = GREEN;
            reason           = 'Standard geotechnical criteria evaluated.';
            compactionAdvice = sprintf('%s — compact mechanically near OMC.', rollerType);
    end

    % 5. NSCP 2015 Sec. 303.4 Liquefaction Caution for Sandy Foundation Soils
    isLiquefactionSand = ismember(sym, {'SW', 'SP', 'SM', 'SP-SM', 'SW-SM', 'SC-SM'});
    if strcmp(targetProject, 'Shallow Building Foundation') && isLiquefactionSand
        liqNote = 'NSCP 2015 Sec. 303.4: verify groundwater depth (<= 2 m) and SPT N-value (N < 15) to assess liquefaction susceptibility in sandy soils.';
        reason  = sprintf('%s %s', reason, liqNote);
    end

    scopeNote = ['Preliminary Laboratory Index Screening only (inorganic mineral soils per ASTM D2487 / AASHTO M 145; ' ...
        'no organic OL/OH/Pt test, no hydrometer < 5 um for NSCP 303.5, no SPT/GWT/consolidation/CBR). ' ...
        'Final design & OBO/DPWH permitting require a full geotechnical investigation per NSCP 2015 & DPWH standards.'];

    % Pack output struct
    adv.targetProject    = string(targetProject);
    adv.rating           = string(rating);
    adv.badgeColor       = badgeColor;
    adv.reason           = string(reason);
    adv.rationale        = string(reason);
    adv.drainage         = string(drainage);
    adv.swellHazard      = string(swellHazard);
    adv.swellRisk        = string(swellHazard);
    adv.rollerType       = string(rollerType);
    adv.roller           = string(rollerType);
    adv.compactionAdvice = string(compactionAdvice);
    adv.stabilization    = string(stabilization);
    adv.strengthEst      = string(strengthEst);
    adv.shearStrength    = string(strengthEst);
    adv.scopeNote        = string(scopeNote);
    adv.summaryLines     = {
        ['Verdict: ' rating];
        ['Reason: ' reason];
        ['Drainage: ' drainage];
        ['Swell Risk: ' swellHazard];
        ['Compaction Equipment: ' compactionAdvice];
        ['Stabilization: ' stabilization];
        ['Est. Strength: ' strengthEst]
    };
end
