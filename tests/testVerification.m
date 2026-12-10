% TESTVERIFICATION Automated test suite verifying +core and +io modules.
%   Run via: run('tests/testVerification.m')
addpath(fileparts(fileparts(mfilename('fullpath'))));
clc;
fprintf('=== Running SoilClassifierApp Verification Tests ===\n\n');

% Test 1: Sand with Silt Benchmark (SP-SM / A-2-4)
p1 = io.loadPreset('Sand with Silt (SP-SM)');
g1 = core.computeGradation(p1.sieveTable.Opening_mm, p1.sieveTable.Retained_g, p1.pan_g);
a1 = core.computeAtterberg(p1.llTable.Blows, p1.llTable.WaterContent, p1.plTable.WaterContent);
u1 = core.classifyUSCS(g1, a1);
h1 = core.classifyAASHTO(g1, a1);
d1 = core.evaluateSuitability(u1, h1, g1, a1, 'Highway Subgrade');

assert(strcmp(u1.symbol, 'SP-SM'), 'Expected SP-SM');
assert(strcmp(h1.group, 'A-2-4'), 'Expected A-2-4');
assert(contains(d1.rating, 'SUITABLE'), 'Expected SUITABLE for Highway Subgrade');
fprintf('[PASS] Test 1: SP-SM / A-2-4 Benchmark -> %s | %s | %s\n', u1.symbol, h1.fullCode, d1.rating);

% Test 2: High-Plasticity Clay (CH / A-7-6)
p2 = io.loadPreset('High-Plasticity Clay (CH)');
g2 = core.computeGradation(p2.sieveTable.Opening_mm, p2.sieveTable.Retained_g, p2.pan_g);
a2 = core.computeAtterberg(p2.llTable.Blows, p2.llTable.WaterContent, p2.plTable.WaterContent);
u2 = core.classifyUSCS(g2, a2);
h2 = core.classifyAASHTO(g2, a2);
d2 = core.evaluateSuitability(u2, h2, g2, a2, 'Earth Dam / Pond Liner');

assert(strcmp(u2.symbol, 'CH'), 'Expected CH');
assert(strcmp(h2.group, 'A-7-6'), 'Expected A-7-6');
assert(contains(d2.rating, 'SUITABLE'), 'Expected SUITABLE for Pond Liner');
fprintf('[PASS] Test 2: CH / A-7-6 Benchmark -> %s | %s | %s\n', u2.symbol, h2.fullCode, d2.rating);

% Test 3: Well-Graded Gravel (GW / A-1-a)
p3 = io.loadPreset('Well-Graded Gravel (GW)');
g3 = core.computeGradation(p3.sieveTable.Opening_mm, p3.sieveTable.Retained_g, p3.pan_g);
a3 = core.computeAtterberg(p3.llTable.Blows, p3.llTable.WaterContent, p3.plTable.WaterContent);
u3 = core.classifyUSCS(g3, a3);
h3 = core.classifyAASHTO(g3, a3);
assert(strcmp(u3.symbol, 'GW'), 'Expected GW');
assert(strcmp(h3.group, 'A-1-a'), 'Expected A-1-a');
fprintf('[PASS] Test 3: GW / A-1-a Benchmark -> %s | %s\n', u3.symbol, h3.fullCode);

% Test 4: Defensive Error Trapping (Negative Sieve Weight)
errorCaught = false;
try
    core.computeGradation([4.75; 0.075], [-10; 50], 0);
catch
    errorCaught = true;
end
assert(errorCaught, 'Negative weight should throw an error');
fprintf('[PASS] Test 4: Negative sieve weight blocked cleanly.\n');

% Test 5: Batch CSV Import (data/sample_soil_batch.csv)
projectRoot = fileparts(fileparts(mfilename('fullpath')));
csvPath = fullfile(projectRoot, 'data', 'sample_soil_batch.csv');
assert(isfile(csvPath), 'Missing data/sample_soil_batch.csv');
[tblHwy, rawSamples] = io.importBatchCSV(csvPath, 'Highway Subgrade');
assert(height(tblHwy) == 3, 'Expected 3 rows from sample_soil_batch.csv');
assert(isequal(tblHwy.SampleID, ["Sample-01"; "Sample-02"; "Sample-03"]), 'Expected Sample-01..03 IDs');
assert(isequal(tblHwy.USCS, ["SP-SM"; "CH"; "GW"]), 'Expected SP-SM, CH, GW classifications');
assert(~isfield(rawSamples, 'boreholeID') && ~isfield(rawSamples, 'depth_m'), ...
    'Batch rawSamples should not carry boreholeID or depth_m fields');
assert(contains(tblHwy.Suitability(1), 'SUITABLE') && contains(tblHwy.Suitability(2), 'UNSUITABLE') && ...
    contains(tblHwy.Suitability(3), 'SUITABLE'));

tblPond = io.importBatchCSV(csvPath, 'Earth Dam / Pond Liner');
assert(contains(tblPond.Suitability(1), 'UNSUITABLE') && contains(tblPond.Suitability(2), 'SUITABLE') && ...
    contains(tblPond.Suitability(3), 'UNSUITABLE'));
fprintf('[PASS] Test 5: Batch CSV Import processed %d samples cleanly across project switches.\n', height(tblHwy));

% Test 6: Expanded 12-Preset Catalog, Flow Curves, Metadata & Decision Traces
[catalogNames, catalogTbl] = io.getPresetCatalog();
assert(numel(catalogNames) == 12, 'Expected 12 presets in catalog');
assert(height(catalogTbl) == 12, 'Expected 12 rows in catalog table');
expectedUSCS   = {'SP-SM', 'CH', 'GW', 'CL', 'ML', 'SC', 'CL-ML', 'SW', 'SP', 'SM', 'GC', 'MH'};
expectedAASHTO = {'A-2-4', 'A-7-6', 'A-1-a', 'A-6', 'A-4', 'A-2-6', 'A-4', 'A-1-b', 'A-3', 'A-2-4', 'A-2-6', 'A-7-5'};

for k = 1:numel(catalogNames)
    pk = io.loadPreset(catalogNames{k});
    assert(isfield(pk, 'fieldFeel') && strlength(pk.fieldFeel) > 10, 'Missing fieldFeel');
    assert(isfield(pk, 'commonUse') && strlength(pk.commonUse) > 10, 'Missing commonUse');
    assert(isfield(pk, 'typicalSource') && strlength(pk.typicalSource) > 5, 'Missing typicalSource');

    gk = core.computeGradation(pk.sieveTable.Opening_mm, pk.sieveTable.Retained_g, pk.pan_g);
    ak = core.computeAtterberg(pk.llTable.Blows, pk.llTable.WaterContent, pk.plTable.WaterContent);
    assert(~ak.isDirectOverride, 'Lab trial preset should have isDirectOverride = false');
    if ~isempty(pk.llTable.Blows)
        assert(ak.slope < 0, 'Preset %s must have downward LL flow curve', catalogNames{k});
        assert(ak.R2 >= 0.95, 'Preset %s must have R^2 >= 0.95 (got %.4f)', catalogNames{k}, ak.R2);
    end

    uk = core.classifyUSCS(gk, ak);
    hk = core.classifyAASHTO(gk, ak);
    assert(strcmp(uk.symbol, expectedUSCS{k}), 'Preset %s expected USCS %s, got %s', catalogNames{k}, expectedUSCS{k}, uk.symbol);
    assert(strcmp(hk.group, expectedAASHTO{k}), 'Preset %s expected AASHTO %s, got %s', catalogNames{k}, expectedAASHTO{k}, hk.group);
    assert(isfield(uk, 'decisionTrace') && numel(uk.decisionTrace) >= 4, 'Missing USCS decisionTrace');
    assert(isfield(hk, 'decisionTrace') && numel(hk.decisionTrace) >= 4, 'Missing AASHTO decisionTrace');

    if strcmp(catalogNames{k}, 'Poorly-Graded Sand (SP)')
        advSP = core.evaluateSuitability(uk, hk, gk, ak, 'Shallow Building Foundation');
        assert(contains(advSP.drainage, 'Hazen'), 'Uniform SP preset should trigger Hazen k estimate');
        assert(contains(advSP.reason, 'NSCP 2015 Sec. 303.4'), 'SP preset under Foundation should flag NSCP 303.4');
    end
end
fprintf('[PASS] Test 6: All 12 presets, flow curves (R^2 >= 0.95), Hazen/NSCP triggers, metadata & decisionTraces verified.\n');

% Test 7: Direct Atterberg Override Helper (+core/buildDirectAtterberg.m)
attDirect = core.buildDirectAtterberg(42.0, 20.0, false);
assert(attDirect.LL == 42.0 && attDirect.PL == 20.0 && attDirect.PI == 22.0);
assert(attDirect.isDirectOverride && ~attDirect.isNonPlastic && isnan(attDirect.R2) && isnan(attDirect.slope));
attNP = core.buildDirectAtterberg(0, 0, true);
assert(attNP.isDirectOverride && attNP.isNonPlastic && attNP.PI == 0);

badPI = false;
try
    core.buildDirectAtterberg(25.0, 30.0, false);
catch
    badPI = true;
end
assert(badPI, 'PL > LL should throw an error in buildDirectAtterberg');

badNeg = false;
try
    core.buildDirectAtterberg(-5.0, 10.0, false);
catch
    badNeg = true;
end
assert(badNeg, 'Negative LL should throw an error in buildDirectAtterberg');
fprintf('[PASS] Test 7: core.buildDirectAtterberg valid, NP & error-trapping checks passed.\n');

% Test 8: Single-Sample Suitability Engine Across All 4 Projects
assert(isfield(d1, 'scopeNote') && strlength(d1.scopeNote) > 20);
assert(strcmp(d1.rationale, d1.reason) && strcmp(d1.roller, d1.rollerType));
assert(~isfield(d1, 'depthZone') && ~isfield(d1, 'exceedsProjectDepth'));

advFoundClay = core.evaluateSuitability(u2, h2, g2, a2, 'Shallow Building Foundation');
assert(strcmp(advFoundClay.rating, 'UNSUITABLE (POOR)'));
assert(contains(advFoundClay.rollerType, 'Sheepsfoot', 'IgnoreCase', true));
assert(contains(advFoundClay.swellHazard, 'High Expansive', 'IgnoreCase', true));

advBackfillGW = core.evaluateSuitability(u3, h3, g3, a3, 'Retaining Wall Backfill');
assert(strcmp(advBackfillGW.rating, 'SUITABLE (GOOD)'));
assert(contains(advBackfillGW.rollerType, 'Vibratory', 'IgnoreCase', true));
assert(contains(advBackfillGW.compactionAdvice, '200 mm', 'IgnoreCase', true));

pCL = io.loadPreset('Lean Clay (CL)');
gCL = core.computeGradation(pCL.sieveTable.Opening_mm, pCL.sieveTable.Retained_g, pCL.pan_g);
aCL = core.computeAtterberg(pCL.llTable.Blows, pCL.llTable.WaterContent, pCL.plTable.WaterContent);
uCL = core.classifyUSCS(gCL, aCL);
hCL = core.classifyAASHTO(gCL, aCL);
advFoundCL = core.evaluateSuitability(uCL, hCL, gCL, aCL, 'Shallow Building Foundation');
assert(strcmp(advFoundCL.rating, 'CAUTION (FAIR)') && contains(advFoundCL.reason, 'SPT', 'IgnoreCase', true));
fprintf('[PASS] Test 8: Single-sample evaluateSuitability verified across all 4 construction projects.\n');

% Test 9: Philippine Engineering Rules & ASTM D2487 / AASHTO M 145 Bugfix Regressions
% 9a. ASTM D2487 Sec. 12.5 Note 10: Poorly-graded sand, 10% fines, LL=20, PL=14 (PI=6, CL-ML) -> SP-SC
gNote10 = core.computeGradation([4.75; 0.6; 0.425; 0.25; 0.075], [0; 0; 2; 88; 0], 10);
aNote10 = core.buildDirectAtterberg(20, 14, false);
uNote10 = core.classifyUSCS(gNote10, aNote10);
assert(strcmp(uNote10.symbol, 'SP-SC') && contains(uNote10.name, 'silty clay', 'IgnoreCase', true), ...
    'ASTM D2487 Note 10 expected SP-SC (with silty clay), got %s (%s)', uNote10.symbol, uNote10.name);

% 9b. ASTM D2487 PI < 4 above A-line in 5-12% fines -> SP-SM
gLowPI = core.computeGradation([4.75; 0.6; 0.425; 0.25; 0.075], [0; 0; 2; 90; 0], 8);
aLowPI = core.buildDirectAtterberg(22, 20, false);
uLowPI = core.classifyUSCS(gLowPI, aLowPI);
assert(strcmp(uLowPI.symbol, 'SP-SM') && contains(uLowPI.name, 'with silt', 'IgnoreCase', true), ...
    'PI < 4 in 5-12%% fines expected SP-SM (with silt), got %s (%s)', uLowPI.symbol, uLowPI.name);

% 9c. ASTM D2487 Sec. 11.1 CL exactly on A-line (LL=40, PI=14.6) -> CL
gOnA = core.computeGradation([4.75; 0.075], [0; 35], 65);
aOnA = core.buildDirectAtterberg(40, 25.4, false);
uOnA = core.classifyUSCS(gOnA, aOnA);
assert(strcmp(uOnA.symbol, 'CL'), 'Fine soil exactly on A-line (LL=40, PI=14.6) must classify as CL, got %s', uOnA.symbol);

% 9d. AASHTO M 145 Sec. 7.1.6 NP GI = 0 guard on silt-clay soil
aNPSilt = core.buildDirectAtterberg(0, 0, true);
hNPSilt = core.classifyAASHTO(gOnA, aNPSilt);
assert(strcmp(hNPSilt.group, 'A-4') && hNPSilt.groupIndex == 0, 'NP silt-clay must have GI = 0');

% 9e. DPWH Blue Book Item 104.2 Unsuitable Material (LL > 80 or PI > 55) & Selected Borrow
aUnsuit = core.buildDirectAtterberg(85, 25, false);
uUnsuit = core.classifyUSCS(gOnA, aUnsuit);
hUnsuit = core.classifyAASHTO(gOnA, aUnsuit);
advDPWHBad = core.evaluateSuitability(uUnsuit, hUnsuit, gOnA, aUnsuit, 'Highway Subgrade');
assert(strcmp(advDPWHBad.rating, 'UNSUITABLE (POOR)') && contains(advDPWHBad.reason, 'Item 104.2'));

advDPWHGood = core.evaluateSuitability(u3, h3, g3, a3, 'Highway Subgrade');
assert(strcmp(advDPWHGood.rating, 'SUITABLE (GOOD)') && contains(advDPWHGood.reason, 'Selected Borrow'));

% 9f. NSCP 2015 Sec. 303.4 liquefaction caution on sandy foundation soil
advLiq = core.evaluateSuitability(u1, h1, g1, a1, 'Shallow Building Foundation');
assert(contains(advLiq.reason, 'NSCP 2015 Sec. 303.4') && contains(advLiq.reason, 'N < 15'));

% 9g. Hazen k restricted to uniform clean sands (Cu <= 5, fines < 5%)
gWellSand = core.computeGradation([4.75; 2.0; 0.85; 0.425; 0.15; 0.075], [5; 25; 25; 25; 17; 1], 2);
aNP = core.buildDirectAtterberg(0, 0, true);
uWellSand = core.classifyUSCS(gWellSand, aNP);
hWellSand = core.classifyAASHTO(gWellSand, aNP);
advWellSand = core.evaluateSuitability(uWellSand, hWellSand, gWellSand, aNP, 'Highway Subgrade');
assert(gWellSand.Cu > 5.0 && ~contains(advWellSand.drainage, 'Hazen'), ...
    'Clean sand with Cu > 5 should fall back to USCS k range, got: %s', advWellSand.drainage);

gUnifSand = core.computeGradation([4.75; 0.6; 0.425; 0.25; 0.15; 0.075], [0; 10; 40; 35; 12; 1], 2);
uUnifSand = core.classifyUSCS(gUnifSand, aNP);
hUnifSand = core.classifyAASHTO(gUnifSand, aNP);
advUnifSand = core.evaluateSuitability(uUnifSand, hUnifSand, gUnifSand, aNP, 'Highway Subgrade');
assert(gUnifSand.Cu <= 5.0 && contains(advUnifSand.drainage, 'Hazen'), ...
    'Uniform clean sand (Cu <= 5, fines < 5%%) should use Hazen k, got: %s', advUnifSand.drainage);
fprintf('[PASS] Test 9: ASTM D2487/AASHTO fixes, DPWH Item 104.2, NSCP 303.4 & Hazen guard verified.\n');

% Test 10: BSCE Probset Benchmarks (SC-Numericals & Besavilla)
% Ex. 3.1: No.4=100, No.10=93.2, No.40=81, No.200=60.2; LL=41.2, PL=15.5 -> A-7-6 (12)
gEx31 = gradFromPassing([4.75; 2.0; 0.425; 0.075], [100; 93.2; 81; 60.2]);
aEx31 = core.buildDirectAtterberg(41.2, 15.5, false);
hEx31 = core.classifyAASHTO(gEx31, aEx31);
assert(strcmp(hEx31.fullCode, 'A-7-6 (12)'), 'Ex. 3.1 expected A-7-6 (12), got %s', hEx31.fullCode);

% Ex. 3.2: 3/8"=100, No.4=76.5, No.10=60, No.40=39.7, No.200=15.2; LL=31.6, PL=12.8 -> SC
gEx32 = gradFromPassing([9.5; 4.75; 2.0; 0.425; 0.075], [100; 76.5; 60; 39.7; 15.2]);
aEx32 = core.buildDirectAtterberg(31.6, 12.8, false);
uEx32 = core.classifyUSCS(gEx32, aEx32);
assert(strcmp(uEx32.symbol, 'SC'), 'Ex. 3.2 expected SC, got %s', uEx32.symbol);

% Ex. 3.3: 1"=100 .. No.4=48, No.10=30, No.40=17, No.100=10, No.200=2; NP -> GW
gEx33 = gradFromPassing([25; 19; 12.5; 9.5; 4.75; 2.0; 0.425; 0.15; 0.075], [100; 85; 68; 61; 48; 30; 17; 10; 2]);
uEx33 = core.classifyUSCS(gEx33, aNP);
assert(strcmp(uEx33.symbol, 'GW'), 'Ex. 3.3 expected GW, got %s', uEx33.symbol);

% Ex. 3.4: No.4=100, No.10=93.2, No.40=81, No.200=60.2; LL=44, PL=18 -> CL
uEx34 = core.classifyUSCS(gEx31, core.buildDirectAtterberg(44, 18, false));
assert(strcmp(uEx34.symbol, 'CL'), 'Ex. 3.4 expected CL, got %s', uEx34.symbol);

% Besavilla Sample A: #4=90, #8=64, #10=58, #20=35, #40=22, #60=15, #100=10, #200=4; NP -> SW
gBesA = gradFromPassing([19; 4.75; 2.36; 2.0; 0.85; 0.425; 0.25; 0.15; 0.075], [100; 90; 64; 58; 35; 22; 15; 10; 4]);
uBesA = core.classifyUSCS(gBesA, aNP);
assert(strcmp(uBesA.symbol, 'SW'), 'Besavilla Sample A expected SW, got %s', uBesA.symbol);

% Besavilla Sample C: #4=100, #40=84, #200=63; LL=47, PL=24 -> CL & A-7-6 (13)
gBesC = gradFromPassing([4.75; 0.425; 0.075], [100; 84; 63]);
aBesC = core.buildDirectAtterberg(47, 24, false);
uBesC = core.classifyUSCS(gBesC, aBesC);
hBesC = core.classifyAASHTO(gBesC, aBesC);
assert(strcmp(uBesC.symbol, 'CL') && strcmp(hBesC.fullCode, 'A-7-6 (13)'), ...
    'Besavilla Sample C expected CL / A-7-6 (13), got %s / %s', uBesC.symbol, hBesC.fullCode);

% Besavilla AASHTO Soil A: #10=92, #40=53, #200=17; LL=35, PL=20 -> A-2-6 (0)
gBesAA = gradFromPassing([4.75; 2.0; 0.425; 0.075], [100; 92; 53; 17]);
hBesAA = core.classifyAASHTO(gBesAA, core.buildDirectAtterberg(35, 20, false));
assert(strcmp(hBesAA.fullCode, 'A-2-6 (0)'), 'Besavilla AASHTO Soil A expected A-2-6 (0), got %s', hBesAA.fullCode);

% Besavilla Sample B: #4=100, #40=51, #200=33; LL=46, PL=29 -> SM & A-2-7 (1)
gBesB = gradFromPassing([4.75; 0.425; 0.075], [100; 51; 33]);
aBesB = core.buildDirectAtterberg(46, 29, false);
uBesB = core.classifyUSCS(gBesB, aBesB);
hBesB = core.classifyAASHTO(gBesB, aBesB);
assert(strcmp(uBesB.symbol, 'SM') && strcmp(hBesB.fullCode, 'A-2-7 (1)'), ...
    'Besavilla Sample B expected SM / A-2-7 (1), got %s / %s', uBesB.symbol, hBesB.fullCode);
fprintf('[PASS] Test 10: BSCE probset regression benchmarks (SC-Numericals & Besavilla) verified.\n');

fprintf('\n=== ALL VERIFICATION TESTS PASSED! ===\n');

function grad = gradFromPassing(openings_mm, pctPass)
    retained = zeros(size(pctPass));
    prev = 100.0;
    for i = 1:numel(pctPass)
        retained(i) = max(0, prev - pctPass(i));
        prev = pctPass(i);
    end
    pan_g = max(0, prev);
    grad = core.computeGradation(openings_mm, retained, pan_g);
end
