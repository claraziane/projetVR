clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures

Participants = {'VR02'; 'VR03'; 'VR04'; 'VR05'; 'VR06'; 'VR07'; 'VR09';...
                'VR10'; 'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15'; 'VR16'; 'VR17'; 'VR18'; 'VR19';...
                'VR20'; 'VR21'; 'VR22'; 'VR23'; 'VR24'; 'VR25'};

Game        = {'BSnS'; 'BSwS'; 'RW'};
Conditions  = {'TapST'; 'TapDT'};
figLabels   = {'TapST';  'TapDT'; 'TapST';  'TapDT'; 'TapST';  'TapDT'};
Comparisons = {'pre'; 'post'};

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

% Preallocate matrix
rLogit      = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));
rRaw        = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));
IBI         = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));
asyncMean   = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));
asyncCI     = nan(length(Participants), 2, length(Conditions)*length(Comparisons), length(Game));
phaseMean   = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));
phaseCI     = nan(length(Participants), 2, length(Conditions)*length(Comparisons), length(Game));
noSyncPhase = nan(length(Participants),length(Conditions)*length(Comparisons), length(Game));

for iGame = 1:length(Game)
    iPlot = 1;

    for iCondition = 1:length(Conditions)

        for iParticipant = 1:length(Participants)

            % Find participant's line in demographic table
            for iLine = 1:size(dataDemog,1)
                if strcmpi(dataDemog.ID{iLine}, Participants{iParticipant})
                    subjline = iLine;
                    break;
                end
            end

            % Find game assigned
            Group = dataDemog.Group(iLine);
            Group = char(Group);

            if strcmpi(Group, Game{iGame})

                % Load data
                pathImport = [pathData 'Processed/' Participants{iParticipant} '/'];
                load([pathImport 'dataSync.mat']);

                for iCompare = 1:length(Comparisons)
                    condName = [Comparisons{iCompare} Conditions{iCondition}];

                    % Asynchronies
                    Asynchrony = [];
                    Asynchrony = dataSync.(condName).Asynchrony;
                    asyncMean(iParticipant, iPlot+iCompare-1, iGame) = mean(Asynchrony);
                    SEM = std(Asynchrony) / sqrt(length(Asynchrony));
                    t = tinv([0.025 0.975], length(Asynchrony)-1);
                    asyncCI(iParticipant, :, iPlot+iCompare-1, iGame) = mean(Asynchrony) + t * SEM;

                    % Phase angles (in rad)
                    phaseAngle = [];
                    phaseAngle = dataSync.(condName).phaseRad;
                    if dataSync.(condName).pRayleigh >= 0.05  % When participants do not synchronize, accuracy value is replaced by NaN
                        phaseMean(iParticipant, iPlot+iCompare-1, iGame)   = NaN;
                        phaseCI(iParticipant, : , iPlot+iCompare-1, iGame) = NaN;
                    else
                        phaseMean(iParticipant, iPlot+iCompare-1, iGame) = dataSync.(condName).phaseDegMean;
                        SEM = circ_std(phaseAngle) / sqrt(length(phaseAngle));
                        t = tinv([0.025 0.975], length(phaseAngle)-1);
                        phaseCI(iParticipant, : , iPlot+iCompare-1, iGame) = rad2deg(dataSync.(condName).phaseRadMean + t * SEM);
                    end

                    % Resultant vector lengths
                    rLogit(iParticipant, iPlot+iCompare-1, iGame) = dataSync.(condName).Logit;
                    rRaw(iParticipant, iPlot+iCompare-1, iGame)   = dataSync.(condName).resultantLength;

                    % Inter-beat interval deviations
                    IBI(iParticipant, iPlot+iCompare-1, iGame) = dataSync.(condName).IBIDeviation;

                end % End Comparisons

            end

            if iParticipant == length(Participants)
                iPlot = iPlot + 2;
            end

        end

    end

end

% Compute delta perf
deltaR = rLogit(:,2:2:end,:) - rLogit(:,1:2:end-1,:);

%% Plot
plotScatter(reshape(rLogit, size(rLogit,1), [], 1), Comparisons, figLabels, 'Synchronization Consistency (logit)');
plotScatter(reshape(rRaw, size(rRaw,1), [], 1), Comparisons, figLabels, 'Synchronization Consistency');
plotScatter(reshape(phaseMean, size(phaseMean,1), [], 1), Comparisons, figLabels, 'Synchronization Accuracy (°)');
plotScatter(reshape(IBI, size(IBI,1), [], 1), Comparisons, figLabels, 'Interbeat Interval Deviations');
plotScatterCI(reshape(asyncMean, size(asyncMean,1), [], 1), asyncCI, Comparisons, figLabels, 'Asynchronies (ms)');
plotScatterCI(reshape(phaseMean, size(phaseMean,1), [], 1), phaseCI, Comparisons, figLabels, 'Phase Angles (°)');
plotScatter(reshape(deltaR, size(deltaR,1), [], 1), [], figLabels, '\Delta_{Synchronization Consistency} (logit)', 2);

% Save
saveas(figure(1), [pathResults 'Behavioural/fig_syncConsistency_Logit.png'])
saveas(figure(2), [pathResults 'Behavioural/fig_syncConsistency_vectorLength.png'])
saveas(figure(3), [pathResults 'Behavioural/fig_syncAccuracy.png'])
saveas(figure(4), [pathResults 'Behavioural/fig_syncIBI.png'])
saveas(figure(5), [pathResults 'Behavioural/fig_syncAsyncCI.png'])
saveas(figure(6), [pathResults 'Behavioural/fig_syncAccuracyCI.png'])
saveas(figure(7), [pathResults 'Behavioural/fig_deltaConsistency.png'])

close all;