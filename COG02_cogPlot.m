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

                for iCompare = 1:length(Comparisons)

                    % Resultant vector lengths
                    Flexibility(iParticipant, iPlot+iCompare-1, iGame)   = dataCog.(Comparisons{iCompare}).Flexibility;
                    Inhibition(iParticipant, iPlot+iCompare-1, iGame)    = dataCog.(Comparisons{iCompare}).Inhibition;
                    workingMemory(iParticipant, iPlot+iCompare-1, iGame) = dataCog.(Comparisons{iCompare}).workingMemory;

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

% Save
saveas(figure(1), [pathResults 'Cognition/fig_Flexibility.png'])
saveas(figure(2), [pathResults 'Cognition/fig_Inhibition.png'])
saveas(figure(3), [pathResults 'Cognition/fig_workingMemory.png'])

close all;