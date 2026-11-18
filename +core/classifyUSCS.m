function uscs = classifyUSCS(grad, att)
% CLASSIFYUSCS Classifies soil according to Unified Soil Classification System (ASTM D2487).

    fines  = grad.finesPct;
    gravel = grad.gravelPct;
    sand   = grad.sandPct;
    Cu     = grad.Cu;
    Cc     = grad.Cc;
    LL     = att.LL;
    PI     = att.PI;

    aLine = 0.73 * (LL - 20.0);
    inDualZone = (PI >= 4.0) && (PI <= 7.0) && (PI >= aLine) && (LL >= 12.0) && (LL <= 29.6);

    if fines < 50.0
        % ================= COARSE-GRAINED SOIL =================
        soilType = 'Coarse-Grained';
        if gravel > sand
            % --- GRAVELS ---
            isWellGraded = (~isnan(Cu) && Cu >= 4.0) && (~isnan(Cc) && Cc >= 1.0 && Cc <= 3.0);
            if fines < 5.0
                if isWellGraded
                    sym = 'GW'; name = 'Well-graded gravel';
                else
                    sym = 'GP'; name = 'Poorly graded gravel';
                end
            elseif fines <= 12.0
                firstPart = 'GP';
                if isWellGraded, firstPart = 'GW'; end
                if inDualZone || PI < aLine
                    secondPart = 'GM';
                    qual = 'with silt';
                else
                    secondPart = 'GC';
                    qual = 'with clay';
                end
                sym = [firstPart '-' secondPart];
                if strcmp(firstPart, 'GW')
                    name = ['Well-graded gravel ' qual];
                else
                    name = ['Poorly graded gravel ' qual];
                end
            else
                if inDualZone
                    sym = 'GC-GM'; name = 'Silty, clayey gravel';
                elseif PI >= aLine && PI > 7.0
                    sym = 'GC'; name = 'Clayey gravel';
                else
                    sym = 'GM'; name = 'Silty gravel';
                end
            end
        else
            % --- SANDS ---
            isWellGraded = (~isnan(Cu) && Cu >= 6.0) && (~isnan(Cc) && Cc >= 1.0 && Cc <= 3.0);
            if fines < 5.0
                if isWellGraded
                    sym = 'SW'; name = 'Well-graded sand';
                else
                    sym = 'SP'; name = 'Poorly graded sand';
                end
            elseif fines <= 12.0
                firstPart = 'SP';
                if isWellGraded, firstPart = 'SW'; end
                if inDualZone || PI < aLine
                    secondPart = 'SM';
                    qual = 'with silt';
                else
                    secondPart = 'SC';
                    qual = 'with clay';
                end
                sym = [firstPart '-' secondPart];
                if strcmp(firstPart, 'SW')
                    name = ['Well-graded sand ' qual];
                else
                    name = ['Poorly graded sand ' qual];
                end
            else
                if inDualZone
                    sym = 'SC-SM'; name = 'Silty, clayey sand';
                elseif PI >= aLine && PI > 7.0
                    sym = 'SC'; name = 'Clayey sand';
                else
                    sym = 'SM'; name = 'Silty sand';
                end
            end
        end
    else
        % ================= FINE-GRAINED SOIL =================
        soilType = 'Fine-Grained';
        if LL < 50.0
            if inDualZone
                sym = 'CL-ML'; name = 'Silty clay';
            elseif PI > aLine && PI > 7.0
                sym = 'CL'; name = 'Lean clay';
            else
                sym = 'ML'; name = 'Silt';
            end
        else
            if PI >= aLine
                sym = 'CH'; name = 'Fat clay';
            else
                sym = 'MH'; name = 'Elastic silt';
            end
        end
    end

    uscs.symbol   = string(sym);
    uscs.name     = string(name);
    uscs.soilType = string(soilType);
end
