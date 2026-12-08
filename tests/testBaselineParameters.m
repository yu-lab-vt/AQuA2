function tests = testBaselineParameters
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'src')));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'cfg')));
testCase.TestData.bias = load(fullfile(root,'cfg','F0_biasMatrix.mat'));
end

function testLargeWindowUsesConfiguredBias(testCase)
table = testCase.TestData.bias;
row = find(table.windowSizes == 300);
column = find(table.cuts == 800);
testCase.verifyEqual(pre.obtainBias(300,800),table.biasMatrix(row,column), ...
    'AbsTol',1e-12);
testCase.verifyNotEqual(pre.obtainBias(300,800),pre.obtainBias(100,800));
end

function testMaximumSegmentLength(testCase)
table = testCase.TestData.bias;
row = find(table.windowSizes == 300);
testCase.verifyEqual(pre.obtainBias(300,10000),table.biasMatrix(row,end), ...
    'AbsTol',1e-12);
end

function testUnsupportedBiasLookupFails(testCase)
testCase.verifyError(@() pre.obtainBias(1100,2000), ...
    'pre:obtainBias:UnsupportedParameters');
testCase.verifyError(@() pre.obtainBias(300,10001), ...
    'pre:obtainBias:UnsupportedParameters');
testCase.verifyError(@() pre.obtainBias(NaN,100), ...
    'pre:obtainBias:InvalidParameters');
testCase.verifyEqual(pre.obtainBias(300,30),0);
end

function testShortMoviePreservesConfiguredSegmentLength(testCase)
movie = ones(2,2,1,30,'single');
opts = struct('cut',60,'movAvgWin',10,'smoXY',0);
[actual,actualOpts] = pre.baselineRemoveAndNoiseEstimation( ...
    movie,opts,true(2,2),1,[]);
opts.cut = 30;
[expected,~] = pre.baselineRemoveAndNoiseEstimation( ...
    movie,opts,true(2,2),1,[]);
testCase.verifyEqual(actualOpts.cut,60);
testCase.verifyEqual(actual,expected);
end

function testShortCFUCurveUsesMovieLength(testCase)
curve = 2 + sin((1:120)/10);
[~,actual] = cfu.computeCFUCurves({1},curve,25,200);
[~,expected] = cfu.computeCFUCurves({1},curve,25,120);
testCase.verifyEqual(actual,expected,'AbsTol',1e-12);
end
