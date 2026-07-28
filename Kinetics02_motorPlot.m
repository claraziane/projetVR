clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures

subjPrefix = 'VR';
subjN      = 25;

Game        = {'BSnS'; 'BSwS'; 'RW'};
Condition   = {'TapSP'; 'TapST'; 'TapDT'};
Comparison  = {'pre'; 'post'};

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

% Preallocate matrix
imiCV        = nan(subjN,length(Condition)*length(Comparison),length(Game));
imiMedian    = nan(subjN,length(Condition)*length(Comparison),length(Game));
cadence      = nan(subjN,length(Condition)*length(Comparison),length(Game));
deltaCV      = nan(subjN,length(Condition),length(Game));
deltaIMI     = nan(subjN,length(Condition),length(Game));
deltaCadence = nan(subjN,length(Condition),length(Game));

for iGame = 1:length(Game)
iPlot = 1;

    for iCondition = 1:length(Condition)

        for iSubject =[2:7 9:subjN]

            % Identify subject
            if iSubject < 10
                subjString = [subjPrefix '0' num2str(iSubject)];
            else
                subjString = [subjPrefix num2str(iSubject)];
            end

            % Find participant's line in demographic table
            for iLine = 1:size(dataDemog,1)
                if strcmpi(dataDemog.ID{iLine}, subjString)
                    subjline = iLine;
                    break;
                end
            end

            % Find game assigned
            Group = dataDemog.Group(iLine);
            Group = char(Group);

            if strcmpi(Group, Game{iGame})

                % Load data
                pathImport = [pathData 'Processed/' subjString '/'];
                load([pathImport 'Events.mat']);

                for iCompare = 1:length(Comparison)
                    condName = [Comparison{iCompare} Condition{iCondition}];

                    imiCV(iSubject, iPlot+iCompare-1, iGame)     = Events.(condName).imiCV;
                    imiMedian(iSubject, iPlot+iCompare-1, iGame) = nanmedian(Events.(condName).IMI);
                    cadence(iSubject, iPlot+iCompare-1, iGame)   = Events.(condName).Cadence;

                    if iCompare == 2
                        deltaCV(iSubject, iCondition, iGame)      = Events.(condName).imiCV          - imiCV(iSubject,   iPlot+iCompare-2, iGame);
                        deltaIMI(iSubject, iCondition, iGame)     = nanmedian(Events.(condName).IMI) - imiMedian(iSubject, iPlot+iCompare-2, iGame);
                        deltaCadence(iSubject, iCondition, iGame) = Events.(condName).Cadence        - cadence(iSubject, iPlot+iCompare-2, iGame);
                    end

                end % End Comparisons

            end

            if iSubject == subjN
                iPlot = iPlot + 2;
            end

        end

    end

end

% Plot
plotScatter(reshape(imiCV, size(imiCV,1), [], 1), Comparison, [Condition; Condition; Condition], 'Coefficient of Variation_{Inter-Movement Interval}');
plotScatter(reshape(imiMedian, size(imiMedian,1), [], 1), Comparison, [Condition; Condition; Condition], 'Inter-Movement Interval (ms)');
plotScatter(reshape(cadence, size(cadence,1), [], 1), Comparison, [Condition; Condition; Condition], 'Cadence (movements per minute)');

plotScatter(reshape(deltaCV, size(deltaCV,1), [], 1), [], [Condition; Condition; Condition], '\Delta_{Coefficient of Variation}', 3);
plotScatter(reshape(deltaIMI, size(deltaIMI,1), [], 1), [], [Condition; Condition; Condition], '\Delta_{Inter-Movement Interval} (ms)', 3);
plotScatter(reshape(deltaCadence, size(deltaCadence,1), [], 1), [], [Condition; Condition; Condition], '\Delta_{Cadence} (movements per minute)', 3);



% Save
saveas(figure(1), [pathResults 'Behavioural/fig_mvtCV.png'])
saveas(figure(2), [pathResults 'Behavioural/fig_mvtIMI.png'])
saveas(figure(3), [pathResults 'Behavioural/fig_mvtCadence.png'])

saveas(figure(4), [pathResults 'Behavioural/fig_deltaCV.png'])
saveas(figure(5), [pathResults 'Behavioural/fig_deltaIMI.png'])
saveas(figure(6), [pathResults 'Behavioural/fig_deltaCadence.png'])

close all;