clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures

subjPrefix = 'VR';
subjN      = 24;

Game        = {'BSnS'; 'BSwS'; 'RW'};
Condition   = {'TapSP'; 'TapST'; 'TapDT'};
Comparison  = {'pre'; 'post'};

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

for iGame = 1:length(Game)
    i = 0;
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
                i = i+1;

                % Preallocate matrix
                if i == 1
                    imiCV.(Group)     = nan(subjN,length(Condition)*length(Comparison));
                    imiMedian.(Group) = nan(subjN,length(Condition)*length(Comparison));
                    cadence.(Group)   = nan(subjN,length(Condition)*length(Comparison));

                    deltaCV.(Group)      = nan(subjN,length(Condition));
                    deltaIMI.(Group)     = nan(subjN,length(Condition));
                    deltaCadence.(Group) = nan(subjN,length(Condition));
                end

                % Load data
                pathImport = [pathData 'Processed/' subjString '/'];
                load([pathImport 'Events.mat']);

                for iCompare = 1:length(Comparison)
                    condName = [Comparison{iCompare} Condition{iCondition}];

                    imiCV.(Group)(iSubject, iPlot+iCompare-1)     = Events.(condName).imiCV;
                    imiMedian.(Group)(iSubject, iPlot+iCompare-1) = nanmedian(Events.(condName).IMI);
                    cadence.(Group)(iSubject, iPlot+iCompare-1)   = Events.(condName).Cadence;

                    if iCompare == 2
                        deltaCV.(Group)(iSubject, iCondition)      = Events.(condName).imiCV          - imiCV.(Group)(iSubject,   iPlot+iCompare-2);
                        deltaIMI.(Group)(iSubject, iCondition)     = nanmedian(Events.(condName).IMI) - imiMedian.(Group)(iSubject, iPlot+iCompare-2);
                        deltaCadence.(Group)(iSubject, iCondition) = Events.(condName).Cadence        - cadence.(Group)(iSubject, iPlot+iCompare-2);
                    end

                end % End Comparisons

            end

            if iSubject == subjN
                iPlot = iPlot + 2;
            end

        end

    end

    % Plot
    plotScatter(imiCV.(Game{iGame}), Comparison, Condition, 'Coefficient of Variation_{Inter-Movement Interval}');
    plotScatter(imiMedian.(Game{iGame}), Comparison, Condition, 'Inter-Movement Interval (ms)');
    plotScatter(cadence.(Game{iGame}), Comparison, Condition, 'Cadence (movements per minute)');

    plotScatter(deltaCV.(Game{iGame}), [], Condition, '\Delta_{Coefficient of Variation}');
    plotScatter(deltaIMI.(Game{iGame}), [], Condition, '\Delta_{Inter-Movement Interval} (ms)');
    plotScatter(deltaCadence.(Game{iGame}), [], Condition, '\Delta_{Cadence} (movements per minute)');

end




%     % Save
%     saveas(figure(1), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_mvtCV.png'])
%     saveas(figure(2), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_mvtIMI.png'])
%     saveas(figure(3), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_mvtCadence.png'])
%
%     saveas(figure(4), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_deltaCV.png'])
%     saveas(figure(5), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_deltaIMI.png'])
%     saveas(figure(6), [pathResults '/All/' Sessions{iSession} '/Behavioural/fig_deltaCadence.png'])
%
    close all;
