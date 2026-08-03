clear all;
close all;
clc;

% Declare paths
pathData    = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/');
pathResults = ('/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/Results/All/');
addpath('/Users/claraziane/Documents/Académique/Informatique/projectFig/'); %Functions for figures
addpath('/Users/claraziane/Documents/Académique/Informatique/Toolbox/CircStat2012a/');
addpath '/Users/claraziane/Documents/Académique/Informatique/projetDT'

Participants = {'VR02'; 'VR03'; 'VR04'; 'VR05'; 'VR06'; 'VR07'; 'VR09';...
    'VR10'; 'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15'; 'VR16'; 'VR17'; 'VR18'; 'VR19';...
    'VR20'; 'VR21'; 'VR22'; 'VR23'; 'VR24'; 'VR25'};

Game        = {'BSnS'; 'BSwS'; 'RW'};
Conditions  = {'Pre'; 'Post'};

figTitles   = {'BSnS';  'BSwS'; 'RW'};

xLabels = {'Appreciation'; 'Time Passage'; 'Difficulty'};
varX    = {'Appreciation'; 'Time'; 'Difficulty'};

yLabels = {'Flexibility (errors)'; 'Flexibility (ms)'; 'Inhibition (errors)'; 'Inhibition (ms)'; 'Working Memory (errors)'; 'Working Memory (omissions)'}';
varY    = {'FV3_ERR0'; 'FV3_MDN0'; 'GO2_ERR0'; 'GO2_MDN0'; 'WM3_ERR0'; 'WM3_OMI0'};

corrType = 'Spearman';

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

iFig = 1;
for iX = 1:length(varX)
    xLabel = (xLabels{iX});

    % Preallocate matrix
    dataX = nan(length(Participants), length(Game));


    for iY = 1:length(varY)
        yLabel = (yLabels{iY});

        % Preallocate matrix
        dataY = nan(length(Participants), length(Conditions), length(Game));

        for iGame = 1:length(Game)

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
                    load([pathData 'Processed/' Participants{iParticipant} '/dataCogRaw.mat'])

                    % X data
                    DATA = readtable([pathData 'RAW/' Participants{iParticipant} '/Expe/game.xlsx']);

                    % Find variable's line in game table
                    for iLine = 1:size(DATA,1)
                        if strcmpi(DATA.Var1{iLine}, varX{iX})
                            varLine = iLine;
                            break;
                        end
                    end
                    dataX(iParticipant, iGame) = DATA.Var2(varLine);

                    for iCondition = 1:length(Conditions)

                        dataY(iParticipant,iCondition, iGame) = dataCogRaw.(Conditions{iCondition}).(varY{iY});

                    end

                end

            end

            % Remove outliers
            [dataY(:,:,iGame)] = removeOutliers(dataY(:,:,iGame));

        end

        % Compute delta perf
        deltaY = dataY(:,2,:) - dataY(:,1,:);

        % Plot
        [corrType] = plotCorrel(reshape(dataX, size(dataX,1),[],1), reshape(deltaY, size(deltaY,1),[],1), xLabel, yLabel, figTitles, corrType, 3);
        saveas(figure(iFig), [pathResults 'Game/' corrType '/fig_' varX{iX} 'vs' varY{iY} '_noOutliers.png']);


        iFig = iFig+1;
    end

end