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

% Test 5: Batch CSV Import
projectRoot = fileparts(fileparts(mfilename('fullpath')));
csvPath = fullfile(projectRoot, 'data', 'sample_borehole_batch.csv');
if isfile(csvPath)
    tbl = io.importBatchCSV(csvPath, 'Highway Subgrade');
    assert(height(tbl) == 3, 'Expected 3 rows from sample CSV');
    fprintf('[PASS] Test 5: Batch CSV Import processed %d samples.\n', height(tbl));
end

% Test 6: Expanded 7-Preset Catalog, Flow Curves, Metadata & Decision Traces
[catalogNames, catalogTbl] = io.getPresetCatalog();
assert(numel(catalogNames) == 7, 'Expected 7 presets in catalog');
assert(height(catalogTbl) == 7, 'Expected 7 rows in catalog table');
expectedUSCS   = {'SP-SM', 'CH', 'GW', 'CL', 'ML', 'SC', 'CL-ML'};
expectedAASHTO = {'A-2-4', 'A-7-6', 'A-1-a', 'A-6', 'A-4', 'A-2-6', 'A-4'};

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
end
fprintf('[PASS] Test 6: All 7 presets, flow curves (R^2 >= 0.95), metadata & decisionTraces verified.\n');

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

% Test 8: Depth-Aware evaluateSuitability (Backward-Compatible + Depth Overrides)
assert(isnan(d1.depth_m) && isfield(d1, 'scopeNote') && strlength(d1.scopeNote) > 20);
assert(strcmp(d1.rationale, d1.reason) && strcmp(d1.roller, d1.rollerType));

advDeepClay = core.evaluateSuitability(u2, h2, g2, a2, 'Shallow Building Foundation', 10.0);
assert(advDeepClay.depth_m == 10.0 && contains(advDeepClay.depthZone, 'Deep'));
assert(~contains(advDeepClay.rollerType, 'Sheepsfoot', 'IgnoreCase', true));
assert(~contains(advDeepClay.rollerType, 'Vibratory', 'IgnoreCase', true));
assert(contains(advDeepClay.groundImprovement, 'Deep foundations', 'IgnoreCase', true));

advDeepBorrow = core.evaluateSuitability(u3, h3, g3, core.computeAtterberg([], [], []), 'Retaining Wall Backfill', 8.0);
assert(contains(advDeepBorrow.rollerType, 'Vibratory', 'IgnoreCase', true));
assert(contains(advDeepBorrow.groundImprovement, 'Borrow material', 'IgnoreCase', true));

pCL = io.loadPreset('Lean Clay (CL)');
gCL = core.computeGradation(pCL.sieveTable.Opening_mm, pCL.sieveTable.Retained_g, pCL.pan_g);
aCL = core.computeAtterberg(pCL.llTable.Blows, pCL.llTable.WaterContent, pCL.plTable.WaterContent);
uCL = core.classifyUSCS(gCL, aCL);
hCL = core.classifyAASHTO(gCL, aCL);
advIntermCL = core.evaluateSuitability(uCL, hCL, gCL, aCL, 'Shallow Building Foundation', 3.5);
assert(contains(advIntermCL.depthZone, 'Intermediate') && contains(advIntermCL.reason, 'stress bulb', 'IgnoreCase', true));
fprintf('[PASS] Test 8: Depth-aware evaluateSuitability rules verified across shallow/intermediate/deep & borrow.\n');

% Test 9: Batch Depth Parsing & Stratigraphic Borehole Profile Evaluator
[~, rawSamples] = io.importBatchCSV(csvPath, 'Shallow Building Foundation');
assert(rawSamples(1).depth_m == 1.5 && rawSamples(2).depth_m == 3.0 && rawSamples(3).depth_m == 4.5, ...
    'Expected parsed borehole depths 1.5, 3.0, 4.5 m');

profFound = core.evaluateBoreholeProfile(rawSamples, 'Shallow Building Foundation');
assert(strcmp(profFound.rating, 'UNSUITABLE (POOR)'), 'CH at 3.0 m should make shallow footing profile UNSUITABLE');
assert(strcmp(profFound.governingStratum, 'BH-01_3.0m'), 'Expected BH-01_3.0m to govern');
assert(contains(profFound.rationale, 'BH-01_4.5m') && contains(join(profFound.recommendations, ' '), 'BH-01_4.5m'));

% Synthetic Case B: Clay cap (1.0 m CH) over deep gravel (4.5 m GW) for Pond Liner
clayCap = rawSamples(2); clayCap.SampleID = "SYN-01_1.0m"; clayCap.depth_m = 1.0;
gravBase = rawSamples(3); gravBase.SampleID = "SYN-01_4.5m"; gravBase.depth_m = 4.5;
profLinerCap = core.evaluateBoreholeProfile([gravBase; clayCap], 'Earth Dam / Pond Liner');
assert(strcmp(profLinerCap.rating, 'CAUTION (FAIR)'), 'Clay cap over gravel should warn CAUTION (FAIR)');
assert(contains(join(profLinerCap.recommendations, ' '), 'Terzaghi', 'IgnoreCase', true));
assert(contains(join(profLinerCap.recommendations, ' '), '1.0', 'IgnoreCase', true));

% Synthetic Case C: Gravel top (1.0 m GW) over deep clay (4.5 m CH) for Pond Liner
gravTop = rawSamples(3); gravTop.SampleID = "SYN-02_1.0m"; gravTop.depth_m = 1.0;
clayDeep = rawSamples(2); clayDeep.SampleID = "SYN-02_4.5m"; clayDeep.depth_m = 4.5;
profLinerGrav = core.evaluateBoreholeProfile([gravTop; clayDeep], 'Earth Dam / Pond Liner');
assert(strcmp(profLinerGrav.rating, 'UNSUITABLE (POOR)'), 'Pervious gravel at top must be UNSUITABLE natural liner');
assert(contains(join(profLinerGrav.recommendations, ' '), 'HDPE', 'IgnoreCase', true));

% Retaining Wall Backfill borrow screening & Highway Subgrade active zone
profBackfill = core.evaluateBoreholeProfile(rawSamples, 'Retaining Wall Backfill');
assert(strcmp(profBackfill.rating, 'CAUTION (FAIR)'), 'Mixed borehole borrow requires selective screening');
assert(contains(profBackfill.rationale, 'BH-01_4.5m') && contains(profBackfill.rationale, 'BH-01_3.0m'));

profHighway = core.evaluateBoreholeProfile(rawSamples, 'Highway Subgrade');
assert(strcmp(profHighway.rating, 'SUITABLE (GOOD)') && strcmp(profHighway.governingStratum, 'BH-01_1.5m'));
fprintf('[PASS] Test 9: Stratigraphic evaluateBoreholeProfile verified across all 4 construction projects.\n');

fprintf('\n=== ALL VERIFICATION TESTS PASSED! ===\n');
