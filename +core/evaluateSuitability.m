function adv = evaluateSuitability(uscs, aash, grad, att, targetProject)
% EVALUATESUITABILITY Translates soil classification into single-sample
%   construction suitability ratings, compaction/stabilization guidance,
%   and preliminary engineering ranges aligned with Philippine preliminary
%   screening standards (NSCP 2015, DPWH Blue Book Vol. II).
%
%   adv = core.evaluateSuitability(uscs, aash, grad, att, targetProject)
%
%   ENGINEERING REFERENCES & CITATION BASIS
%   (Distinguishes [CODE/STD] statutory clauses from [REF] textbook/manual screening heuristics)
%     [PH-CODE] NSCP 2015 (Vol. 1, 7th Ed., ASEP), Ch. 3:
%               - Sec. 303.1: Mandatory full geotechnical study scope triggers.
%               - Sec. 303.2 & Table 304-1: USCS per ASTM D2487; presumptive bearing classes.
%               - Sec. 303.4 & 303.9: Liquefaction study trigger (GWT <= 2 m & SPT N < 15 in sand).
%               - Sec. 303.5: Expansive soil criteria (PI >= 15, >10% pass No. 200, >10% <5 um, EI > 20).
%     [PH-SPEC] DPWH Standard Specifications Vol. II (Blue Book), Part C Earthwork:
%               - Item 102 / 102.2.9: Removal & disposal of unsuitable material.
%               - Item 104.2(1): Selected Borrow for Topping (100% pass 75 mm, <=15% No. 200, LL<=30, PI<=6).
%               - Item 104.2(2)(c): Unsuitable Material threshold (LL > 80 and/or PI > 55).
%               - Item 104.3: Embankment compaction in horizontal layers <= 200 mm loose thickness.
%     [STD]     AASHTO M 145 (Tables 1-2, Sec. 7.1.1-7.1.2, 7.3): Highway subgrade group ratings.
%     [STD]     ASTM D2487: USCS symbols for inorganic mineral soils (Sec. 1.2, 9.4, 11-12).
%     [REF]     Hazen (1892/1911); Das (Principles of Geotech. Eng.); Holtz & Kovacs:
%               Empirical k = C * D10^2 for clean uniform sands (fines < 5%, Cu <= 5); USCS k ranges.
%     [REF]     Holtz & Gibbs (1956); Chen (1988, Foundations on Expansive Soils):
%               Preliminary shrink-swell risk tiers by PI (<15 Low, 15-25 Moderate, >25 High).
%     [REF]     NAVFAC DM 7.1 & 7.2; USBR Earth Manual:
%               Compaction roller selection, drained phi' screening ranges, USCS foundation/backfill traits.
%     [REF]     FHWA-NHI-10-024 (GEC 11) / AASHTO LRFD:
%               Free-draining granular retaining wall backfill (fines <= 12-15%, PI <= 6).
%     [REF]     USACE TM 5-822-14 (UFC 3-250-11) / FHWA-NHI-05-037:
%               Lime/cement stabilization screening (PI > 20 / LL > 45; lime preferred when PI > 20).
%     [REF]     USBR Earth Manual; US EPA (EPA/600/R-93/182); Daniel (1993) / Benson:
%               Compacted clay liner / impervious barrier (fines >= 25%, wet of OMC, lab k <= 1e-7 cm/s).
%
%   See also: docs/STANDARDS_TRACEABILITY.md, docs/PH_ENGINEERING_SCOPE_AND_STANDARDS.md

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

    % 1. Permeability / Drainage Speed Estimate
    % [REF] Hazen (1892/1911), Das, Holtz & Kovacs: k = C * D10^2 (C = 1.0 cm/(s*mm^2))
    %       valid strictly for clean uniform sands (fines < 5%, Cu <= 5; classical D10 = 0.1-3.0 mm,
    %       widened to 0.05 mm lower screening bound here).
    % [REF] Fallback USCS order-of-magnitude k ranges & drainage tiers: NAVFAC DM 7.1, USBR Earth Manual, Das.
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
    % [PH-CODE] NSCP 2015 Sec. 303.5: Expansive soil requires PI >= 15 (ASTM D4318), >10% passing No. 200,
    %           >10% finer than 5 um (hydrometer), and/or Expansion Index > 20 (ASTM D4829).
    % [REF]     Holtz & Gibbs (1956), Chen (1988): PI < 15 Low, 15-25 Moderate, > 25 High swell screening tiers.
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
    % [REF] Roller selection (coarse low-plasticity -> vibratory; cohesive/fine -> sheepsfoot kneading):
    %       USBR Earth Manual, NAVFAC DM 7.2, Das.
    % [REF] Preliminary drained phi' index bands (non-design): NAVFAC DM 7.1, USBR Earth Manual, Das.
    if strcmp(uscs.soilType, 'Coarse-Grained') && PI <= 15.0
        rollerType  = 'Vibratory Smooth-Drum Roller';
        strengthEst = 'Index-based preliminary range (phi'' ~ 32-38 deg for dense-to-medium coarse) — verify in-situ density via SPT';
    else
        rollerType  = 'Sheepsfoot / Padfoot Roller';
        strengthEst = 'Index-based preliminary range (phi'' ~ 20-28 deg for drained fines) — verify in-situ consistency via SPT/triaxial';
    end

    % [REF] Chemical stabilization screening: USACE TM 5-822-14 (UFC 3-250-11), FHWA-NHI-05-037
    %       (high PI > 20 / LL > 45 -> lime preferred for clay PI > 20 or lime/cement blend;
    %        >35% fines aligns with AASHTO silt-clay threshold requiring strict OMC moisture control).
    if PI > 20.0 || LL > 45.0
        stabilization = 'Lime or Cement stabilization recommended to control swell';
    elseif fines > 35.0
        stabilization = 'Strict moisture control near OMC required during compaction';
    else
        stabilization = 'None required; compact mechanically near OMC';
    end

    % [PH-SPEC] DPWH Blue Book Vol. II, Item 104.2:
    %           - Item 104.2(2)(c) Unsuitable Material: LL > 80 and/or PI > 55 (prohibited in embankments).
    %           - Item 104.2(1) Selected Borrow for Topping: 100% pass 75 mm, <=15% No. 200, LL <= 30, PI <= 6.
    isDPWHUnsuitable     = (LL > 80.0) || (PI > 55.0);
    isDPWHSelectedBorrow = (pass75mm >= 99.99) && (fines <= 15.0) && (LL <= 30.0) && (PI <= 6.0);

    % 4. Target Construction Project Evaluation
    GREEN  = [0.09, 0.64, 0.29];
    YELLOW = [0.85, 0.47, 0.02];
    RED    = [0.86, 0.15, 0.15];

    switch targetProject
        case 'Highway Subgrade'
            % [PH-SPEC] DPWH Blue Book Vol. II Items 102, 104.2(1), 104.2(2)(c), 104.3 (<= 200 mm loose lifts).
            % [STD]     AASHTO M 145 Tables 1-2 & Sec. 7.1.1 (A-1-a, A-1-b, A-3, A-2-4, A-2-5 satisfactory/good),
            %           Sec. 7.1.2 (A-2-6, A-2-7, A-4..A-7 fair to poor; A-5/A-6/A-7 high-plasticity/elastic poor).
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
            % [PH-CODE] NSCP 2015 Sec. 303.2 & Table 304-1 (presumptive hierarchy: GW/GP > SW/SP/GM/GC/SM/SC > CL/ML/MH/CH).
            % [REF]     USBR Earth Manual & NAVFAC DM 7.1: clean/slightly silty-clayey gravels & sands offer low
            %           consolidation settlement; dirty granular & low-PI CL (PI <= 20) need SPT/settlement verification;
            %           high-PI clays (CH), elastic silts (MH), or silty soils (ML) screen poorly without deep/ground work.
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
            % [PH-SPEC] DPWH Blue Book Vol. II Items 104.2 (Selected Borrow / Unsuitable) & 104.3 (<= 200 mm lifts).
            % [REF]     FHWA-NHI-10-024 (GEC 11), AASHTO LRFD, NAVFAC DM 7.2: select free-draining granular backfill
            %           limits fines (<= 12-15%) & PI (<= 6) to prevent hydrostatic & lateral swell pressure;
            %           semi-pervious fill (fines <= 25%, PI <= 15) requires weep holes & geotextile filter drains.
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
            % [REF] USBR Earth Manual; US EPA (EPA/600/R-93/182); Daniel (1993) & Benson:
            %       Compacted impervious liners/cores target lab k <= 1e-7 cm/s using clayey soils (CL, CH, GC, SC)
            %       with >= 20-30% fines (25% screening midpoint), knead-compacted wet of OMC to disperse clay fabric.
            %       Note: CH excels in low k for pond liners, but earth dam cores require extra shrinkage/shear checks.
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
    % [PH-CODE] NSCP 2015 Sec. 303.4 & 303.9: Liquefaction study warranted if BOTH shallow GWT (<= 2 m)
    %           AND unconsolidated saturated sandy alluvium (SPT N < 15) are present.
    isLiquefactionSand = ismember(sym, {'SW', 'SP', 'SM', 'SP-SM', 'SW-SM', 'SC-SM'});
    if strcmp(targetProject, 'Shallow Building Foundation') && isLiquefactionSand
        liqNote = 'NSCP 2015 Sec. 303.4: verify groundwater depth (<= 2 m) and SPT N-value (N < 15) to assess liquefaction susceptibility in sandy soils.';
        reason  = sprintf('%s %s', reason, liqNote);
    end

    % [PH-CODE] Scope boundary per NSCP 2015 Sec. 303.1 & DPWH DGCS Vol. 2C Ch. 4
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
