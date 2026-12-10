function uscs = classifyUSCS(grad, att)
% CLASSIFYUSCS Classifies soil according to Unified Soil Classification System (ASTM D2487)
%   and records a step-by-step pedagogical decisionTrace.

    fines  = grad.finesPct;
    gravel = grad.gravelPct;
    sand   = grad.sandPct;
    Cu     = grad.Cu;
    Cc     = grad.Cc;
    LL     = att.LL;
    PI     = att.PI;

    aLine = 0.73 * (LL - 20.0);
    inDualZone = (PI >= 4.0) && (PI <= 7.0) && (PI >= aLine);

    traceSteps = strings(0, 1);

    if fines < 50.0
        % ================= COARSE-GRAINED SOIL =================
        soilType = 'Coarse-Grained';
        traceSteps(end+1, 1) = sprintf('1. Fines = %.1f%% (< 50%% threshold) -> Coarse-Grained soil.', fines);

        if gravel > sand
            % --- GRAVELS ---
            traceSteps(end+1, 1) = sprintf('2. Gravel = %.1f%% > Sand = %.1f%% -> Gravel fraction governs (G*).', gravel, sand);
            isWellGraded = (~isnan(Cu) && Cu >= 4.0) && (~isnan(Cc) && Cc >= 1.0 && Cc <= 3.0);

            if fines < 5.0
                if isWellGraded
                    sym = 'GW'; name = 'Well-graded gravel';
                    gradNote = 'meets well-graded criteria (Cu >= 4 and 1 <= Cc <= 3)';
                else
                    sym = 'GP'; name = 'Poorly graded gravel';
                    gradNote = 'does not meet well-graded criteria (requires Cu >= 4 and 1 <= Cc <= 3)';
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (< 5%%) -> Clean gravel; check gradation coefficients.', fines);
                traceSteps(end+1, 1) = sprintf('4. Cu = %s, Cc = %s -> %s.', fmtNum(Cu), fmtNum(Cc), gradNote);
            elseif fines <= 12.0
                firstPart = 'GP';
                if isWellGraded, firstPart = 'GW'; end
                if inDualZone
                    secondPart = 'GC';
                    qual = 'with silty clay';
                elseif PI >= aLine && PI > 7.0
                    secondPart = 'GC';
                    qual = 'with clay';
                else
                    secondPart = 'GM';
                    qual = 'with silt';
                end
                sym = [firstPart '-' secondPart];
                if strcmp(firstPart, 'GW')
                    name = ['Well-graded gravel ' qual];
                else
                    name = ['Poorly graded gravel ' qual];
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (5%% to 12%%) -> Dual symbol required.', fines);
                traceSteps(end+1, 1) = sprintf('4. Gradation (Cu = %s, Cc = %s) gives %s; fines check (PI = %.1f%% vs. A-Line %.1f%%) gives %s.', ...
                    fmtNum(Cu), fmtNum(Cc), firstPart, PI, aLine, secondPart);
            else
                if inDualZone
                    sym = 'GC-GM'; name = 'Silty, clayey gravel';
                    plastNote = 'plots inside CL-ML hatched zone (4 <= PI <= 7 above A-Line)';
                elseif PI >= aLine && PI > 7.0
                    sym = 'GC'; name = 'Clayey gravel';
                    plastNote = 'plots above A-Line with PI > 7% (clayey fines)';
                else
                    sym = 'GM'; name = 'Silty gravel';
                    plastNote = 'plots below A-Line or PI < 4% (silty fines)';
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (> 12%%) -> Fines plasticity governs secondary symbol.', fines);
                traceSteps(end+1, 1) = sprintf('4. Atterberg limits (LL = %.1f%%, PI = %.1f%%, A-Line = %.1f%%): %s.', LL, PI, aLine, plastNote);
            end
        else
            % --- SANDS ---
            traceSteps(end+1, 1) = sprintf('2. Sand = %.1f%% >= Gravel = %.1f%% -> Sand fraction governs (S*).', sand, gravel);
            isWellGraded = (~isnan(Cu) && Cu >= 6.0) && (~isnan(Cc) && Cc >= 1.0 && Cc <= 3.0);

            if fines < 5.0
                if isWellGraded
                    sym = 'SW'; name = 'Well-graded sand';
                    gradNote = 'meets well-graded criteria (Cu >= 6 and 1 <= Cc <= 3)';
                else
                    sym = 'SP'; name = 'Poorly graded sand';
                    gradNote = 'does not meet well-graded criteria (requires Cu >= 6 and 1 <= Cc <= 3)';
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (< 5%%) -> Clean sand; check gradation coefficients.', fines);
                traceSteps(end+1, 1) = sprintf('4. Cu = %s, Cc = %s -> %s.', fmtNum(Cu), fmtNum(Cc), gradNote);
            elseif fines <= 12.0
                firstPart = 'SP';
                if isWellGraded, firstPart = 'SW'; end
                if inDualZone
                    secondPart = 'SC';
                    qual = 'with silty clay';
                elseif PI >= aLine && PI > 7.0
                    secondPart = 'SC';
                    qual = 'with clay';
                else
                    secondPart = 'SM';
                    qual = 'with silt';
                end
                sym = [firstPart '-' secondPart];
                if strcmp(firstPart, 'SW')
                    name = ['Well-graded sand ' qual];
                else
                    name = ['Poorly graded sand ' qual];
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (5%% to 12%%) -> Dual symbol required.', fines);
                traceSteps(end+1, 1) = sprintf('4. Gradation (Cu = %s, Cc = %s) gives %s; fines check (PI = %.1f%% vs. A-Line %.1f%%) gives %s.', ...
                    fmtNum(Cu), fmtNum(Cc), firstPart, PI, aLine, secondPart);
            else
                if inDualZone
                    sym = 'SC-SM'; name = 'Silty, clayey sand';
                    plastNote = 'plots inside CL-ML hatched zone (4 <= PI <= 7 above A-Line)';
                elseif PI >= aLine && PI > 7.0
                    sym = 'SC'; name = 'Clayey sand';
                    plastNote = 'plots above A-Line with PI > 7% (clayey fines)';
                else
                    sym = 'SM'; name = 'Silty sand';
                    plastNote = 'plots below A-Line or PI < 4% (silty fines)';
                end
                traceSteps(end+1, 1) = sprintf('3. Fines = %.1f%% (> 12%%) -> Fines plasticity governs secondary symbol.', fines);
                traceSteps(end+1, 1) = sprintf('4. Atterberg limits (LL = %.1f%%, PI = %.1f%%, A-Line = %.1f%%): %s.', LL, PI, aLine, plastNote);
            end
        end
    else
        % ================= FINE-GRAINED SOIL =================
        soilType = 'Fine-Grained';
        traceSteps(end+1, 1) = sprintf('1. Fines = %.1f%% (>= 50%% threshold) -> Fine-Grained soil.', fines);

        if LL < 50.0
            traceSteps(end+1, 1) = sprintf('2. Liquid Limit LL = %.1f%% (< 50%%) -> Low-plasticity region (*L).', LL);
            if inDualZone
                sym = 'CL-ML'; name = 'Silty clay';
                plastNote = sprintf('PI = %.1f%% falls in hatched zone (4 <= PI <= 7 and >= A-Line %.1f%%)', PI, aLine);
            elseif PI >= aLine && PI > 7.0
                sym = 'CL'; name = 'Lean clay';
                plastNote = sprintf('PI = %.1f%% >= A-Line (%.1f%%) and PI > 7%%', PI, aLine);
            else
                sym = 'ML'; name = 'Silt';
                plastNote = sprintf('PI = %.1f%% plots below A-Line (%.1f%%) or below PI = 4%%', PI, aLine);
            end
            traceSteps(end+1, 1) = sprintf('3. A-Line check (PI_A = 0.73*(LL - 20) = %.1f%%): %s.', aLine, plastNote);
        else
            traceSteps(end+1, 1) = sprintf('2. Liquid Limit LL = %.1f%% (>= 50%%) -> High-plasticity region (*H).', LL);
            if PI >= aLine
                sym = 'CH'; name = 'Fat clay';
                plastNote = sprintf('PI = %.1f%% >= A-Line (%.1f%%)', PI, aLine);
            else
                sym = 'MH'; name = 'Elastic silt';
                plastNote = sprintf('PI = %.1f%% < A-Line (%.1f%%)', PI, aLine);
            end
            traceSteps(end+1, 1) = sprintf('3. A-Line check (PI_A = 0.73*(LL - 20) = %.1f%%): %s.', aLine, plastNote);
        end
    end

    nextIdx = numel(traceSteps) + 1;
    traceSteps(nextIdx, 1) = sprintf('%d. Final USCS classification: %s (%s).', nextIdx, sym, name);

    uscs.symbol        = string(sym);
    uscs.name          = string(name);
    uscs.soilType      = string(soilType);
    uscs.decisionTrace = traceSteps;
end

function s = fmtNum(val)
    if isempty(val) || isnan(val)
        s = 'N/A';
    else
        s = sprintf('%.2f', val);
    end
end
