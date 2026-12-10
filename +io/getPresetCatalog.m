function [presetNames, catalogTable] = getPresetCatalog()
% GETPRESETCATALOG Returns the ordered list of all built-in soil presets
%   and an optional metadata summary table for UI cards/tooltips.
%   Maintained by: Kael Chiong (Backend & QA Lead)

    presetNames = {
        'Sand with Silt (SP-SM)';
        'High-Plasticity Clay (CH)';
        'Well-Graded Gravel (GW)';
        'Lean Clay (CL)';
        'Low-Plasticity Silt (ML)';
        'Clayey Sand (SC)';
        'Silty Clay (CL-ML)';
        'Well-Graded Sand (SW)';
        'Poorly-Graded Sand (SP)';
        'Silty Sand (SM)';
        'Clayey Gravel (GC)';
        'Elastic Silt (MH)'
    };

    if nargout > 1
        n = numel(presetNames);
        PresetName    = strings(n, 1);
        TypicalSource = strings(n, 1);
        FieldFeel     = strings(n, 1);
        CommonUse     = strings(n, 1);

        for k = 1:n
            p = io.loadPreset(presetNames{k});
            PresetName(k)    = string(presetNames{k});
            TypicalSource(k) = p.typicalSource;
            FieldFeel(k)     = p.fieldFeel;
            CommonUse(k)     = p.commonUse;
        end

        catalogTable = table(PresetName, TypicalSource, FieldFeel, CommonUse);
    end
end
