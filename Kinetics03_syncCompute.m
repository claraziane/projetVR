clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/Processed/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures

subjPrefix = 'VR';
subjN      = 25;

Conditions   = {'preTapST';   'preTapDT'; 'postTapST';  'postTapDT'};

for iSubject = [2:7 9:subjN]

    % Identify subject
    if iSubject < 10
        subjString = [subjPrefix '0' num2str(iSubject)];
    else
        subjString = [subjPrefix num2str(iSubject)];
    end
    pathExport = [pathData subjString '/'];

    % Load behavioural data
    load([pathData subjString '/Events.mat']);

    for iCondition = 1:length(Conditions)

        % Extract acquisition frequency
        sampFreq  = Events.([Conditions{iCondition}]).sampFreq;

        % Extracting beat onsets
        beatOnset = [];
        beatOnset = Events.([Conditions{iCondition}]).beatOnsets;
        beatOnset = (beatOnset / sampFreq) * 1000; % Convert to ms
        IOI = mean(diff(beatOnset));
        
        % Extracting mvt onsets
        mvtOnset = [];
        mvtOnset = Events.([Conditions{iCondition}]).mvtOnsets(2:end-1);
        mvtOnset = (mvtOnset / sampFreq) * 1000; % Convert to ms
        mvtOnset(isnan(mvtOnset)) = [];

        %% Estimating period-matching accuracy (i.e., extent to which step tempo matches stimulus tempo) using IBI deviation

        % Matching step onsets to closest beat
        beatMatched = [];
        for iMvt = 1:length(mvtOnset)
            [minValue matchIndex] = min(abs(beatOnset-mvtOnset(iMvt)));
            beatMatched(iMvt,1) = beatOnset(matchIndex);
        end

        % Calculating intertap interval
        mvtInterval = [];
        mvtInterval = diff(mvtOnset);

        % Calculating interbeat interval
        racInterval = [];
        racInterval = diff(beatMatched);

        % Calculating IBI deviation
        IBI = [];
        IBI = nanmean(abs(mvtInterval - racInterval))/nanmean(racInterval);

        %% Estimating phase-matching accuracy (i.e., the difference between step onset times and beat onset times) using circular asynchronies
        asynchrony           = [];
        asynchronyNormalized = [];
        asynchronyCircular   = [];
        asynchronyRad        = [];

        asynchrony           = mvtOnset - beatMatched;
        asynchronyNormalized = asynchrony(1:end-1)./mvtInterval;
        asynchronyCircular   = asynchronyNormalized * 360;
        asynchronyRad        = asynchronyCircular * pi/180;
        asynchronyMean       = circ_mean(asynchronyRad(~isnan(asynchronyRad)), [], 1);
        %             figure; scatter(1,asynchronyCircular)

        % Calculating circular variance
        [varianceCircular varianceAngular] = circ_var(asynchronyRad(~isnan(asynchronyRad)));

        % Calculating phase angles (error measure of synchronization based on the phase difference between two oscillators)
        phaseAngle     = [];
        phaseAngle     = 360*(asynchrony/IOI);

        phaseError     = [];
        phaseError     = abs(phaseAngle);

        phaseErrorRad  = [];
        phaseErrorRad  = deg2rad(phaseError);
        phaseErrorMean = circ_mean(phaseErrorRad(~isnan(phaseErrorRad)), [], 1);

        phaseRad       = [];
        phaseRad       = deg2rad(phaseAngle);
        phaseRadMean   = circ_mean(phaseRad(~isnan(phaseRad)), [], 1);

        % Calculating resultant vector length (expresses the stability of the relative phase angles over time)
        resultantLength = circ_r(phaseRad(~isnan(phaseRad)), [], [], 1);
        Logit           = log(resultantLength ./ (1-resultantLength)); % Logit transformation
 
        % Running Rayleigh's test (a not-significant test means participant failed to synchronize)
        [pRayleigh]     = circ_rtest(phaseRad(~isnan(phaseRad)));

        % Storing results in structure
        dataSync.([Conditions{iCondition}]).IBIDeviation = IBI;
        dataSync.([Conditions{iCondition}]).Asynchrony = asynchrony;
        dataSync.([Conditions{iCondition}]).circularAsynchrony = asynchronyCircular;
        dataSync.([Conditions{iCondition}]).asynchronyMean = asynchronyMean;
        dataSync.([Conditions{iCondition}]).circularVariance = varianceCircular;
        dataSync.([Conditions{iCondition}]).pRayleigh = pRayleigh;
        dataSync.([Conditions{iCondition}]).phaseAngle = phaseAngle;
        dataSync.([Conditions{iCondition}]).phaseRad = phaseRad;
        dataSync.([Conditions{iCondition}]).phaseError = phaseError;
        dataSync.([Conditions{iCondition}]).phaseErrorMean = phaseErrorMean;
        dataSync.([Conditions{iCondition}]).phaseRadMean = phaseRadMean;
        dataSync.([Conditions{iCondition}]).phaseDegMean = rad2deg(phaseRadMean);
        dataSync.([Conditions{iCondition}]).resultantLength = resultantLength;
        dataSync.([Conditions{iCondition}]).Logit = Logit;

    end
      
    % Save results
    save([pathExport 'dataSync.mat'], 'dataSync');
    clear dataSync

end