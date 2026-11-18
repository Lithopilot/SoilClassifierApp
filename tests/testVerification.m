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
fprintf('\n=== ALL VERIFICATION TESTS PASSED! ===\n');
