function tests = testBatchParameterColumns
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'src')));
folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.TestData.folder = folder.Folder;
end

function testDefaultColumnForFirstPreset(testCase)
cfg = table("Window","movAvgWin","latent",300, ...
    'VariableNames',{'Name','Variable','Type','Default'});
opts = util.parseParam_for_batch(1,[],writeConfig(testCase,cfg));
testCase.verifyEqual(opts.movAvgWin,300);
end

function testExplicitPresetAndValueTakePrecedence(testCase)
cfg = table("Window","movAvgWin","latent",300,250,100, ...
    'VariableNames',{'Name','Variable','Type','Default','Value','Preset1'});
path = writeConfig(testCase,cfg);
opts = util.parseParam_for_batch(1,[],path);
testCase.verifyEqual(opts.movAvgWin,100);
cfg.Preset1 = [];
opts = util.parseParam_for_batch(1,[],writeConfig(testCase,cfg));
testCase.verifyEqual(opts.movAvgWin,250);
end

function testDefaultDoesNotReplaceMissingNumberedPreset(testCase)
cfg = table("Window","movAvgWin","latent",300, ...
    'VariableNames',{'Name','Variable','Type','Default'});
path = writeConfig(testCase,cfg);
testCase.verifyError(@() util.parseParam_for_batch(2,[],path), ...
    'util:parseParam_for_batch:MissingPreset');
end

function path = writeConfig(testCase,cfg)
path = fullfile(testCase.TestData.folder,'parameters.csv');
writetable(cfg,path);
end
