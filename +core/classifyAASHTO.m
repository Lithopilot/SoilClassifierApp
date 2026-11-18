function aash = classifyAASHTO(grad, att)
% CLASSIFYAASHTO Classifies soil per AASHTO M 145 and computes Group Index (GI).

    p10  = grad.passNo10;
    p40  = grad.passNo40;
    p200 = grad.passNo200;
    LL   = att.LL;
    PI   = att.PI;

    if p200 <= 35.0
        % ================= GRANULAR MATERIALS =================
        if p10 <= 50.0 && p40 <= 30.0 && p200 <= 15.0 && PI <= 6.0
            grp = 'A-1-a';
            desc = 'Stone fragments, gravel and sand';
        elseif p40 <= 50.0 && p200 <= 25.0 && PI <= 6.0
            grp = 'A-1-b';
            desc = 'Gravel and coarse sand';
        elseif p40 > 50.0 && p200 <= 10.0 && PI == 0
            grp = 'A-3';
            desc = 'Fine sand';
        elseif LL <= 40.0 && PI <= 10.0
            grp = 'A-2-4';
            desc = 'Silty or clayey gravel and sand';
        elseif LL > 40.0 && PI <= 10.0
            grp = 'A-2-5';
            desc = 'Silty or clayey gravel and sand (high LL)';
        elseif LL <= 40.0 && PI > 10.0
            grp = 'A-2-6';
            desc = 'Clayey gravel and sand';
        else
            grp = 'A-2-7';
            desc = 'Clayey gravel and sand (high LL)';
        end
    else
        % ================= SILT-CLAY MATERIALS =================
        if LL <= 40.0 && PI <= 10.0
            grp = 'A-4';
            desc = 'Silty soils';
        elseif LL > 40.0 && PI <= 10.0
            grp = 'A-5';
            desc = 'Elastic silty soils';
        elseif LL <= 40.0 && PI > 10.0
            grp = 'A-6';
            desc = 'Clayey soils';
        else
            if PI <= (LL - 30.0)
                grp = 'A-7-5';
                desc = 'Moderate-plasticity clayey soils';
            else
                grp = 'A-7-6';
                desc = 'High-plasticity clayey soils';
            end
        end
    end

    % Group Index (GI) Calculation per AASHTO M 145
    if ismember(grp, {'A-1-a', 'A-1-b', 'A-3', 'A-2-4', 'A-2-5'})
        GI = 0;
    elseif ismember(grp, {'A-2-6', 'A-2-7'})
        GI = round(0.01 * (p200 - 15.0) * (PI - 10.0));
        GI = max(0, GI);
    else
        term1 = (p200 - 35.0) * (0.2 + 0.005 * (LL - 40.0));
        term2 = 0.01 * (p200 - 15.0) * (PI - 10.0);
        GI = round(term1 + term2);
        GI = max(0, GI);
    end

    aash.group      = string(grp);
    aash.groupIndex = GI;
    aash.fullCode   = sprintf('%s (%d)', grp, GI);
    aash.desc       = string(desc);
end
