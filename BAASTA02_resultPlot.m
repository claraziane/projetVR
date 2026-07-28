clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures

Participants = {'VR02'; 'VR03'; 'VR04'; 'VR05'; 'VR06'; 'VR07'; 'VR09';...
                'VR10'; 'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15'; 'VR16'; 'VR17'; 'VR18'; 'VR19';...
                'VR20'}; %; 'VR21'; 'VR22'; 'VR23'; 'VR24'; 'VR25'

Game        = {'BSnS'; 'BSwS'; 'RW'};
Comparisons = {'Pre'; 'Post'};

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

% Preallocate matrix
BAT          = nan(length(Participants),length(Comparisons), length(Game));
vectorDir    = nan(length(Participants),length(Comparisons), length(Game));
vectorLength = nan(length(Participants),length(Comparisons), length(Game));
BTI          = nan(length(Participants),length(Comparisons), length(Game));

for iGame = 1:length(Game)
    iPlot = 1;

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
                load([pathImport 'resultsBAASTA.mat']);

                for iCompare = 1:length(Comparisons)

                    % Resultant vector lengths
                    BAT(iParticipant, iPlot+iCompare-1, iGame)          = resultsBAASTA.(Comparisons{iCompare}).BAT;
                    vectorDir(iParticipant, iPlot+iCompare-1, iGame)    = resultsBAASTA.(Comparisons{iCompare}).pacedTap.vectorDir;
                    vectorLength(iParticipant, iPlot+iCompare-1, iGame) = log(resultsBAASTA.(Comparisons{iCompare}).pacedTap.vectorLength ./ (1 - resultsBAASTA.(Comparisons{iCompare}).pacedTap.vectorLength));
                    BTI(iParticipant, iPlot+iCompare-1, iGame)          = resultsBAASTA.(Comparisons{iCompare}).BTI;

                end % End Comparisons

            end

            if iParticipant == length(Participants)
                iPlot = iPlot + 2;
            end

        end

end

%% Plot
plotScatter(reshape(BAT, size(BAT,1), [], 1), Comparisons, Game, 'BAT (d'')');
plotScatter(reshape(vectorDir, size(vectorDir,1), [], 1), Comparisons, Game, 'Synchronization Accuracy (°)');
plotScatter(reshape(vectorLength, size(vectorLength,1), [], 1), Comparisons, Game, 'Synchronization Consistency (logit)');
plotScatter(reshape(BTI, size(BTI,1), [], 1), Comparisons, Game, 'BTI (mean z-scores)');

% Save
saveas(figure(1), [pathResults 'BAASTA/fig_BAT.png'])
saveas(figure(2), [pathResults 'BAASTA/fig_syncAccuracy.png'])
saveas(figure(3), [pathResults 'BAASTA/fig_syncConsistency.png'])
saveas(figure(4), [pathResults 'BAASTA/fig_BTI.png'])

close all;