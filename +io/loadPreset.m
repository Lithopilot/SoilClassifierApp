function preset = loadPreset(presetName)
% LOADPRESET Returns ready-to-use laboratory test data for demo presets.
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
            retained_g = [0; 0; 0; 5; 15; 30; 40; 80; 100; 0; 120; 220; 0; 20; 10; 0; 0; 81];
            pan_g      = 79.0;
            llBlows    = [13; 19; 26; 38];
            llWater    = [36.80; 34.90; 33.60; 31.80];
            plWater    = [25.21; 24.87; 24.95];

        case 'High-Plasticity Clay (CH)'
            retained_g = [0; 0; 0; 0; 0; 0; 0; 0; 5; 5; 10; 10; 15; 20; 15; 25; 45; 100];
            pan_g      = 350.0;
            llBlows    = [14; 21; 28; 36];
            llWater    = [64.50; 60.20; 57.10; 54.40];
            plWater    = [26.80; 27.40; 27.10];

        case 'Well-Graded Gravel (GW)'
            retained_g = [0; 25; 60; 95; 120; 110; 90; 75; 85; 55; 40; 35; 25; 20; 10; 10; 10; 5];
            pan_g      = 10.0;
            llBlows    = [];
            llWater    = [];
            plWater    = [];

        otherwise
            error('Preset:Unknown', 'Unknown sample preset: %s', presetName);
    end

    preset.sieveTable = table(sieveNames, opening_mm, retained_g, ...
        'VariableNames', {'Sieve', 'Opening_mm', 'Retained_g'});
    preset.pan_g      = pan_g;
    preset.llTable    = table(llBlows, llWater, 'VariableNames', {'Blows', 'WaterContent'});
    preset.plTable    = table(plWater, 'VariableNames', {'WaterContent'});
end
