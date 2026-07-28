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
Comparisons = {'Pre'; 'Post'};

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

% Preallocate matrix
Flexibility    = nan(length(Participants),length(Comparisons), length(Game));
Inhibition     = nan(length(Participants),length(Comparisons), length(Game));
workingMemory  = nan(length(Participants),length(Comparisons), length(Game));
flexErros      = nan(length(Participants),length(Comparisons), length(Game));
flexTime       = nan(length(Participants),length(Comparisons), length(Game));
inhibErrors    = nan(length(Participants),length(Comparisons), length(Game));
inhibTime      = nan(length(Participants),length(Comparisons), length(Game));
wmErrors       = nan(length(Participants),length(Comparisons), length(Game));
wmOmissions    = nan(length(Participants),length(Comparisons), length(Game));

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
                load([pathImport 'dataCog.mat']);
                load([pathImport 'dataCogRaw.mat']);

                for iCompare = 1:length(Comparisons)

                    % Resultant vector lengths
                    Flexibility(iParticipant, iPlot+iCompare-1, iGame)   = dataCog.(Comparisons{iCompare}).Flexibility;
                    Inhibition(iParticipant, iPlot+iCompare-1, iGame)    = dataCog.(Comparisons{iCompare}).Inhibition;
                    workingMemory(iParticipant, iPlot+iCompare-1, iGame) = dataCog.(Comparisons{iCompare}).workingMemory;

                    flexErros(iParticipant, iPlot+iCompare-1, iGame)   = dataCogRaw.(Comparisons{iCompare}).FV3_ERR0;
                    flexTime(iParticipant, iPlot+iCompare-1, iGame)    = dataCogRaw.(Comparisons{iCompare}).FV3_MDN0;
                    inhibErrors(iParticipant, iPlot+iCompare-1, iGame) = dataCogRaw.(Comparisons{iCompare}).GO2_ERR0;
                    inhibTime(iParticipant, iPlot+iCompare-1, iGame)   = dataCogRaw.(Comparisons{iCompare}).GO2_MDN0;
                    wmErrors(iParticipant, iPlot+iCompare-1, iGame)    = dataCogRaw.(Comparisons{iCompare}).WM3_ERR0;
                    wmOmissions(iParticipant, iPlot+iCompare-1, iGame) = dataCogRaw.(Comparisons{iCompare}).WM3_OMI0;

                end % End Comparisons

            end

            if iParticipant == length(Participants)
                iPlot = iPlot + 2;
            end

        end

end

%% Plot
plotScatter(reshape(Flexibility, size(Flexibility,1), [], 1), Comparisons, Game, 'Flexibility (mean z-scores)');
plotScatter(reshape(Inhibition, size(Inhibition,1), [], 1), Comparisons, Game, 'Inhibition (mean z-scores)');
plotScatter(reshape(workingMemory, size(workingMemory,1), [], 1), Comparisons, Game, 'Working Memory (mean z-scores)');

plotScatter(reshape(flexErros, size(flexErros,1), [], 1), Comparisons, Game, 'Flexibility Errors');
plotScatter(reshape(flexTime, size(flexTime,1), [], 1), Comparisons, Game, 'Flexibility Reaction Time (ms)');
plotScatter(reshape(inhibErrors, size(inhibErrors,1), [], 1), Comparisons, Game, 'Inhibition Errors');
plotScatter(reshape(inhibTime, size(inhibTime,1), [], 1), Comparisons, Game, 'Inhibition Reaction Time (ms)');
plotScatter(reshape(wmErrors, size(wmErrors,1), [], 1), Comparisons, Game, 'Working Memory Errors');
plotScatter(reshape(wmOmissions, size(wmOmissions,1), [], 1), Comparisons, Game, 'Working Memory Omissions');

% Save
saveas(figure(1), [pathResults 'Cognition/fig_Flexibility.png'])
saveas(figure(2), [pathResults 'Cognition/fig_Inhibition.png'])
saveas(figure(3), [pathResults 'Cognition/fig_workingMemory.png'])
saveas(figure(4), [pathResults 'Cognition/fig_flexibilityErrors.png'])
saveas(figure(5), [pathResults 'Cognition/fig_flexibilityTime.png'])
saveas(figure(6), [pathResults 'Cognition/fig_inhibitionErrors.png'])
saveas(figure(7), [pathResults 'Cognition/fig_inhibitionTime.png'])
saveas(figure(8), [pathResults 'Cognition/fig_workingMemoryErrors.png'])
saveas(figure(9), [pathResults 'Cognition/fig_workingMemoryOmissions.png'])

close all;