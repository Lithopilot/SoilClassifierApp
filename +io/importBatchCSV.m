function [resultsTable, rawSamples] = importBatchCSV(csvFilePath, targetProject)
% IMPORTBATCHCSV Reads a multi-sample CSV file and classifies all rows at once.
%   [resultsTable, rawSamples] = io.importBatchCSV(csvFilePath, targetProject)
%   Parses optional Depth_m column or SampleID depth suffix (e.g. BH-01_3.0m)
%   and passes depth_m to core.evaluateSuitability.
%   Maintained by: Kael Chiong (Backend & QA Lead)

    if nargin < 2 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end

    if ~isfile(csvFilePath)
        error('BatchIO:FileNotFound', 'Selected CSV file does not exist.');
    end

    raw = readtable(csvFilePath, 'TextType', 'string');
    nRows = height(raw);
    if nRows == 0
        error('BatchIO:EmptyFile', 'The selected CSV file contains no sample rows.');
    end

    sieveNames = {
        '3.00 in'; '2.50 in'; '2.00 in'; '1.50 in'; '1.00 in'; '0.75 in';
        '0.50 in'; '0.38 in'; 'No. 4';   'No. 8';   'No. 10';  'No. 16';
        'No. 30';  'No. 40';  'No. 45';  'No. 60';  'No. 100'; 'No. 200'
    };

    opening_mm = [75; 63; 50; 37.5; 25; 19; 12.5; 9.5; 4.75; 2.36; 2.0; 1.18; 0.6; 0.425; 0.355; 0.25; 0.15; 0.075];
    sieveCols  = {'S_75', 'S_63', 'S_50', 'S_37_5', 'S_25', 'S_19', ...
                  'S_12_5', 'S_9_5', 'S_4_75', 'S_2_36', 'S_2_0', 'S_1_18', ...
                  'S_0_6', 'S_0_425', 'S_0_355', 'S_0_25', 'S_0_15', 'S_0_075'};

    depthColIdx = find(strcmpi(raw.Properties.VariableNames, 'Depth_m'), 1);

    SampleID    = strings(nRows, 1);
    USCS        = strings(nRows, 1);
    SoilName    = strings(nRows, 1);
    AASHTO      = strings(nRows, 1);
    LL_pct      = nan(nRows, 1);
    PI_pct      = nan(nRows, 1);
    Suitability = strings(nRows, 1);
    Roller      = strings(nRows, 1);

    rawSamples = repmat(struct( ...
        'SampleID',   "", ...
        'depth_m',    NaN, ...
        'sieveTable', table(), ...
        'pan_g',      0, ...
        'llTable',    table(), ...
        'plTable',    table(), ...
        'grad',       struct(), ...
        'att',        struct(), ...
        'uscs',       struct(), ...
        'aash',       struct(), ...
        'adv',        struct()), nRows, 1);

    for r = 1:nRows
        SampleID(r) = strtrim(string(raw.SampleID(r)));

        depth_m = NaN;
        if ~isempty(depthColIdx)
            depth_m = extractNum(raw.(raw.Properties.VariableNames{depthColIdx}), r);
        end
        if isnan(depth_m) || depth_m < 0
            depth_m = parseDepthFromSampleID(SampleID(r));
        end

        retained = zeros(numel(sieveCols), 1);
        for c = 1:numel(sieveCols)
            retained(c) = extractNum(raw.(sieveCols{c}), r);
        end
        pan_g = extractNum(raw.Pan_g, r);

        llBlows = [extractNum(raw.LL_N1, r); extractNum(raw.LL_N2, r); extractNum(raw.LL_N3, r)];
        llWater = [extractNum(raw.LL_W1, r); extractNum(raw.LL_W2, r); extractNum(raw.LL_W3, r)];
        plWater = [extractNum(raw.PL_W1, r); extractNum(raw.PL_W2, r)];

        grad = core.computeGradation(opening_mm, retained, pan_g);
        att  = core.computeAtterberg(llBlows, llWater, plWater);
        uscs = core.classifyUSCS(grad, att);
        aash = core.classifyAASHTO(grad, att);
        adv  = core.evaluateSuitability(uscs, aash, grad, att, targetProject, depth_m);

        USCS(r)        = uscs.symbol;
        SoilName(r)    = uscs.name;
        AASHTO(r)      = aash.fullCode;
        if att.isNonPlastic && isempty(att.llBlows)
            LL_pct(r) = NaN;
            PI_pct(r) = NaN;
        else
            LL_pct(r) = round(att.LL, 2);
            PI_pct(r) = round(att.PI, 2);
        end
        Suitability(r) = adv.rating;
        Roller(r)      = adv.rollerType;

        validLL = ~isnan(llBlows) & ~isnan(llWater) & (llBlows > 0) & (llWater > 0);
        validPL = ~isnan(plWater) & (plWater > 0);

        rawSamples(r).SampleID   = SampleID(r);
        rawSamples(r).depth_m    = depth_m;
        rawSamples(r).sieveTable = table(sieveNames, opening_mm, retained, ...
            'VariableNames', {'Sieve', 'Opening_mm', 'Retained_g'});
        rawSamples(r).pan_g      = pan_g;
        rawSamples(r).llTable    = table(llBlows(validLL), llWater(validLL), ...
            'VariableNames', {'Blows', 'WaterContent'});
        rawSamples(r).plTable    = table(plWater(validPL), ...
            'VariableNames', {'WaterContent'});
        rawSamples(r).grad       = grad;
        rawSamples(r).att        = att;
        rawSamples(r).uscs       = uscs;
        rawSamples(r).aash       = aash;
        rawSamples(r).adv        = adv;
    end

    resultsTable = table(SampleID, USCS, SoilName, AASHTO, LL_pct, PI_pct, Suitability, Roller);
end

function d = parseDepthFromSampleID(sampleID)
    % PARSEDEPTHFROMSAMPLEID Extract numeric depth (m) from suffixes like '_3.0m' or '_12m'.
    tok = regexp(char(sampleID), '(?:^|[_\-\s])(\d+(?:\.\d+)?)\s*m(?=$|[^A-Za-z0-9])', 'tokens', 'once');
    if isempty(tok)
        d = NaN;
    else
        d = str2double(tok{1});
    end
end

function val = extractNum(col, rowIdx)
    % EXTRACTNUM Safely convert numeric, cell, or string table entries to double.
    if iscell(col)
        entry = col{rowIdx};
    else
        entry = col(rowIdx);
    end

    if isnumeric(entry)
        val = double(entry);
    elseif isstring(entry) || ischar(entry)
        txt = strtrim(char(entry));
        if isempty(txt)
            val = NaN;
        else
            val = str2double(txt);
        end
    else
        val = NaN;
    end
end
