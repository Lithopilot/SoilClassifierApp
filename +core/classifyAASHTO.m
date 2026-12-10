function aash = classifyAASHTO(grad, att)
% CLASSIFYAASHTO Classifies soil per AASHTO M 145, computes Group Index (GI),
%   and records a step-by-step pedagogical decisionTrace.

    p10  = grad.passNo10;
    p40  = grad.passNo40;
    p200 = grad.passNo200;
    LL   = att.LL;
    PI   = att.PI;

    traceSteps = strings(0, 1);

    if p200 <= 35.0
        % ================= GRANULAR MATERIALS =================
        traceSteps(end+1, 1) = sprintf('1. Passing No. 200 = %.1f%% (<= 35%% threshold) -> Granular Material (A-1 / A-2 / A-3).', p200);
        if p10 <= 50.0 && p40 <= 30.0 && p200 <= 15.0 && PI <= 6.0
            grp = 'A-1-a';
            desc = 'Stone fragments, gravel and sand';
            screenNote = sprintf('Passing No.10 = %.1f%% (<=50%%), No.40 = %.1f%% (<=30%%), No.200 = %.1f%% (<=15%%), PI = %.1f%% (<=6%%) -> A-1-a.', p10, p40, p200, PI);
        elseif p40 <= 50.0 && p200 <= 25.0 && PI <= 6.0
            grp = 'A-1-b';
            desc = 'Gravel and coarse sand';
            screenNote = sprintf('Passing No.40 = %.1f%% (<=50%%), No.200 = %.1f%% (<=25%%), PI = %.1f%% (<=6%%) -> A-1-b.', p40, p200, PI);
        elseif p40 > 50.0 && p200 <= 10.0 && PI == 0
            grp = 'A-3';
            desc = 'Fine sand';
            screenNote = sprintf('Passing No.40 = %.1f%% (>50%%), No.200 = %.1f%% (<=10%%), Non-Plastic (PI = 0%%) -> A-3.', p40, p200);
        elseif LL <= 40.0 && PI <= 10.0
            grp = 'A-2-4';
            desc = 'Silty or clayey gravel and sand';
            screenNote = sprintf('A-2 subgroup with LL = %.1f%% (<=40%%) and PI = %.1f%% (<=10%%) -> A-2-4.', LL, PI);
        elseif LL > 40.0 && PI <= 10.0
            grp = 'A-2-5';
            desc = 'Silty or clayey gravel and sand (high LL)';
            screenNote = sprintf('A-2 subgroup with LL = %.1f%% (>40%%) and PI = %.1f%% (<=10%%) -> A-2-5.', LL, PI);
        elseif LL <= 40.0 && PI > 10.0
            grp = 'A-2-6';
            desc = 'Clayey gravel and sand';
            screenNote = sprintf('A-2 subgroup with LL = %.1f%% (<=40%%) and PI = %.1f%% (>10%%) -> A-2-6.', LL, PI);
        else
            grp = 'A-2-7';
            desc = 'Clayey gravel and sand (high LL)';
            screenNote = sprintf('A-2 subgroup with LL = %.1f%% (>40%%) and PI = %.1f%% (>10%%) -> A-2-7.', LL, PI);
        end
    else
        % ================= SILT-CLAY MATERIALS =================
        traceSteps(end+1, 1) = sprintf('1. Passing No. 200 = %.1f%% (> 35%% threshold) -> Silt-Clay Material (A-4 to A-7).', p200);
        if LL <= 40.0 && PI <= 10.0
            grp = 'A-4';
            desc = 'Silty soils';
            screenNote = sprintf('LL = %.1f%% (<=40%%) and PI = %.1f%% (<=10%%) -> A-4.', LL, PI);
        elseif LL > 40.0 && PI <= 10.0
            grp = 'A-5';
            desc = 'Elastic silty soils';
            screenNote = sprintf('LL = %.1f%% (>40%%) and PI = %.1f%% (<=10%%) -> A-5.', LL, PI);
        elseif LL <= 40.0 && PI > 10.0
            grp = 'A-6';
            desc = 'Clayey soils';
            screenNote = sprintf('LL = %.1f%% (<=40%%) and PI = %.1f%% (>10%%) -> A-6.', LL, PI);
        else
            if PI <= (LL - 30.0)
                grp = 'A-7-5';
                desc = 'Moderate-plasticity clayey soils';
                screenNote = sprintf('LL = %.1f%% (>40%%), PI = %.1f%% (>10%%), and PI <= LL - 30 (%.1f%%) -> A-7-5.', LL, PI, LL - 30.0);
            else
                grp = 'A-7-6';
                desc = 'High-plasticity clayey soils';
                screenNote = sprintf('LL = %.1f%% (>40%%), PI = %.1f%% (>10%%), and PI > LL - 30 (%.1f%%) -> A-7-6.', LL, PI, LL - 30.0);
            end
        end
    end
    traceSteps(end+1, 1) = ['2. Subgroup screening: ' screenNote];

    % Group Index (GI) Calculation per AASHTO M 145
    isNPNoLL = isfield(att, 'isNonPlastic') && att.isNonPlastic && ...
        (~isfield(att, 'llBlows') || isempty(att.llBlows));
    if ismember(grp, {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'}) || isNPNoLL
        GI = 0;
        if isNPNoLL && ~ismember(grp, {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'})
            giNote = 'Non-Plastic soil without LL carries GI = 0 per AASHTO M 145 Sec. 7.1.6.';
        else
            giNote = sprintf('Group %s carries fixed Group Index GI = 0.', grp);
        end
    elseif ismember(grp, {'A-2-6', 'A-2-7'})
        GI = round(0.01 * (p200 - 15.0) * (PI - 10.0));
        GI = max(0, GI);
        giNote = sprintf('Partial GI = max(0, round(0.01*(%.1f - 15)*(%.1f - 10))) = %d.', p200, PI, GI);
    else
        term1 = (p200 - 35.0) * (0.2 + 0.005 * (LL - 40.0));
        term2 = 0.01 * (p200 - 15.0) * (PI - 10.0);
        GI = round(term1 + term2);
        GI = max(0, GI);
        giNote = sprintf('Full GI = max(0, round((%.1f - 35)*(0.2 + 0.005*(%.1f - 40)) + 0.01*(%.1f - 15)*(%.1f - 10))) = %d.', ...
            p200, LL, p200, PI, GI);
    end
    traceSteps(end+1, 1) = ['3. Group Index (GI): ' giNote];
    traceSteps(end+1, 1) = sprintf('4. Final AASHTO classification: %s (%d) - %s.', grp, GI, desc);

    aash.group         = string(grp);
    aash.groupIndex    = GI;
    aash.fullCode      = sprintf('%s (%d)', grp, GI);
    aash.desc          = string(desc);
    aash.decisionTrace = traceSteps;
end
