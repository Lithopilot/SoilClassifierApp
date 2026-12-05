function preset = loadPreset(presetName)
% LOADPRESET Returns ready-to-use laboratory test data and field metadata
%   for all 7 built-in soil classification presets.
%   Maintained by: Kael Chiong (Backend & QA Lead)

    sieveNames = {
        '3.00 in'; '2.50 in'; '2.00 in'; '1.50 in'; '1.00 in'; '0.75 in';
        '0.50 in'; '0.38 in'; 'No. 4';   'No. 8';   'No. 10';  'No. 16';
        'No. 30';  'No. 40';  'No. 45';  'No. 60';  'No. 100'; 'No. 200'
    };

    opening_mm = [
        75.000; 63.000; 50.000; 37.500; 25.000; 19.000;
        12.500;  9.500;  4.750;  2.360;  2.000;  1.180;
         0.600;  0.425;  0.355;  0.250;  0.150;  0.075
    ];

    switch char(presetName)
        case 'Sand with Silt (SP-SM)'
            retained_g    = [0; 0; 0; 5; 15; 30; 40; 80; 100; 0; 120; 220; 0; 20; 10; 0; 0; 81];
            pan_g         = 79.0;
            llBlows       = [13; 19; 26; 38];
            llWater       = [36.80; 34.90; 33.60; 31.80];
            plWater       = [25.21; 24.87; 24.95];
            fieldFeel     = "Gritty sandy texture with minor silty fines that drain moderately well and show slight cohesion when damp.";
            commonUse     = "Common roadbed and engineered structural fill when compacted near optimum moisture content.";
            typicalSource = "Alluvial terrace / river-deposited silty sand";

        case 'High-Plasticity Clay (CH)'
            retained_g    = [0; 0; 0; 0; 0; 0; 0; 0; 5; 5; 10; 10; 15; 20; 15; 25; 45; 100];
            pan_g         = 350.0;
            llBlows       = [14; 21; 28; 36];
            llWater       = [64.50; 60.20; 57.10; 54.40];
            plWater       = [26.80; 27.40; 27.10];
            fieldFeel     = "Very smooth, sticky, and plastic when wet; rolls into long tough threads and dries into hard clods.";
            commonUse     = "Impervious core or pond liner material, but a major shrink-swell hazard under roads and shallow footings.";
            typicalSource = "Lacustrine / marine expansive clay deposit";

        case 'Well-Graded Gravel (GW)'
            retained_g    = [0; 25; 60; 95; 120; 110; 90; 75; 85; 55; 40; 35; 25; 20; 10; 10; 10; 5];
            pan_g         = 10.0;
            llBlows       = [];
            llWater       = [];
            plWater       = [];
            fieldFeel     = "Clean, interlocking angular-to-subrounded gravel and sand mixture with negligible fines and instant drainage.";
            commonUse     = "High-capacity highway base course, retaining wall drainage backfill, and competent foundation bearing stratum.";
            typicalSource = "Alluvial riverbed / crushed quarry aggregate";

        case 'Lean Clay (CL)'
            retained_g    = [0; 0; 0; 0; 0; 0; 0; 0; 5; 5; 10; 10; 15; 20; 15; 25; 30; 45];
            pan_g         = 420.0;
            llBlows       = [14; 20; 27; 36];
            llWater       = [38.60; 37.00; 35.60; 34.40];
            plWater       = [17.85; 18.10; 18.05];
            fieldFeel     = "Smooth, moderately sticky cohesive soil that forms a 3 mm ribbon cleanly and dries to medium-high dry strength.";
            commonUse     = "Widely used for compacted earthen embankments and pond liners, though sensitive to moisture and consolidation settlement.";
            typicalSource = "Floodplain / glacial till low-plasticity clay";

        case 'Low-Plasticity Silt (ML)'
            retained_g    = [0; 0; 0; 0; 0; 0; 0; 0; 0; 5; 5; 10; 10; 15; 15; 20; 30; 40];
            pan_g         = 450.0;
            llBlows       = [13; 19; 26; 37];
            llWater       = [36.40; 35.00; 33.85; 32.55];
            plWater       = [27.90; 28.15; 27.95];
            fieldFeel     = "Flour-like when dry with low dry strength; shows quick dilatancy (wet sheen on shaking) and weak thread toughness.";
            commonUse     = "Prone to frost heave, liquefaction, and pumping under traffic; requires strict moisture control or stabilization.";
            typicalSource = "Aeolian loess / overbank floodplain silt";

        case 'Clayey Sand (SC)'
            retained_g    = [0; 0; 0; 0; 0; 10; 15; 20; 35; 45; 55; 80; 95; 85; 50; 54; 45; 35];
            pan_g         = 176.0;
            llBlows       = [13; 20; 28; 38];
            llWater       = [41.10; 39.10; 37.45; 36.00];
            plWater       = [19.85; 20.15; 20.00];
            fieldFeel     = "Coarse gritty sand grains bound together by plastic clay fines; stains fingers and drains very slowly.";
            commonUse     = "Good semi-impervious embankment or pond liner borrow when compacted, but poor free-draining wall backfill.";
            typicalSource = "Residual weathered sandstone / colluvial slope deposit";

        case 'Silty Clay (CL-ML)'
            retained_g    = [0; 0; 0; 0; 0; 0; 0; 0; 5; 5; 10; 15; 20; 25; 20; 30; 35; 45];
            pan_g         = 390.0;
            llBlows       = [14; 20; 27; 36];
            llWater       = [25.75; 24.70; 23.75; 22.90];
            plWater       = [18.40; 18.60; 18.50];
            fieldFeel     = "Slightly gritty-to-silky fine soil with weak plasticity; plots inside the borderline hatched zone above the A-Line.";
            commonUse     = "Borderline subgrade or semi-pervious embankment fill requiring careful OMC compaction and drainage control.";
            typicalSource = "Alluvial silty clay / weathered shale residuum";

        otherwise
            error('Preset:Unknown', 'Unknown sample preset: %s', presetName);
    end

    preset.sieveTable    = table(sieveNames, opening_mm, retained_g, ...
        'VariableNames', {'Sieve', 'Opening_mm', 'Retained_g'});
    preset.pan_g         = pan_g;
    preset.llTable       = table(llBlows, llWater, 'VariableNames', {'Blows', 'WaterContent'});
    preset.plTable       = table(plWater, 'VariableNames', {'WaterContent'});
    preset.fieldFeel     = fieldFeel;
    preset.commonUse     = commonUse;
    preset.typicalSource = typicalSource;
end
