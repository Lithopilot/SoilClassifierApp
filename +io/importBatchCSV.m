function resultsTable = importBatchCSV(csvFilePath, targetProject)
% IMPORTBATCHCSV Reads a multi-sample CSV file and classifies all rows at once.
%   Maintained by: Kael Chiong (Backend & QA Lead)

    if nargin < 2 || isempty(targetProject)
        targetProject = 'Highway Subgrade';
    end

    if ~isfile(csvFilePath)
        error('BatchIO:FileNotFound', 'Selected CSV file does not exist.');
    end

    raw = readtable(csvFilePath);
    nRows = height(raw);
    if nRows == 0
        error('BatchIO:EmptyFile', 'The selected CSV file contains no sample rows.');
    end

    opening_mm = [75; 63; 50; 37.5; 25; 19; 12.5; 9.5; 4.75; 2.36; 2.0; 1.18; 0.6; 0.425; 0.355; 0.25; 0.15; 0.075];

    SampleID    = strings(nRows, 1);
    USCS        = strings(nRows, 1);
    SoilName    = strings(nRows, 1);
    AASHTO      = strings(nRows, 1);
    LL_pct      = zeros(nRows, 1);
    PI_pct      = zeros(nRows, 1);
    Suitability = strings(nRows, 1);
    Roller      = strings(nRows, 1);

    for r = 1:nRows
        SampleID(r) = string(raw.SampleID(r));
        retained = [
            raw.S_75(r); raw.S_63(r); raw.S_50(r); raw.S_37_5(r); raw.S_25(r); raw.S_19(r);
            raw.S_12_5(r); raw.S_9_5(r); raw.S_4_75(r); raw.S_2_36(r); raw.S_2_0(r); raw.S_1_18(r);
            raw.S_0_6(r); raw.S_0_425(r); raw.S_0_355(r); raw.S_0_25(r); raw.S_0_15(r); raw.S_0_075(r)
        ];
        pan_g = raw.Pan_g(r);

        llBlows = [raw.LL_N1(r); raw.LL_N2(r); raw.LL_N3(r)];
        llWater = [raw.LL_W1(r); raw.LL_W2(r); raw.LL_W3(r)];
        plWater = [raw.PL_W1(r); raw.PL_W2(r)];

        grad = core.computeGradation(opening_mm, retained, pan_g);
        att  = core.computeAtterberg(llBlows, llWater, plWater);
        uscs = core.classifyUSCS(grad, att);
        aash = core.classifyAASHTO(grad, att);
        adv  = core.evaluateSuitability(uscs, aash, grad, att, targetProject);

        USCS(r)        = uscs.symbol;
        SoilName(r)    = uscs.name;
        AASHTO(r)      = aash.fullCode;
        LL_pct(r)      = round(att.LL, 2);
        PI_pct(r)      = round(att.PI, 2);
        Suitability(r) = adv.rating;
        Roller(r)      = adv.rollerType;
    end

    resultsTable = table(SampleID, USCS, SoilName, AASHTO, LL_pct, PI_pct, Suitability, Roller);
end
