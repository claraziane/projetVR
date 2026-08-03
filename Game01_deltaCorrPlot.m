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
Conditions  = {'preTapST'; 'preTapDT'; 'postTapST'; 'postTapDT'};

figTitles   = {'TapST__BSnS';  'TapDT__BSnS';  'TapST__BSwS';  'TapDT__BSwS'; 'TapST__RW';  'TapDT__RW'};

xLabels = {'Appreciation'; 'Time Passage'; 'Difficulty'};
varX    = {'Appreciation'; 'Time'; 'Difficulty'};

yLabels = {'Inter-Movement Interval (ms)'; 'Coefficient of Variation_{Inter-Movement Interval}'; 'Synchronization Accuracy (°)'; 'Synchronization Consistency (logit)'}';
varY    = {'IMI'; 'imiCV'; 'phaseDegMean'; 'Logit'};

corrType = 'Spearman';

% Load demographic info
dataDemog = readtable([pathData 'subjectAssignment.xlsx']);

iFig = 1;
for iX = 1:length(varX)
    xLabel = (xLabels{iX});

    % Preallocate matrix
    dataX = nan(length(Participants), length(Conditions), length(Game));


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
                    load([pathData 'Processed/' Participants{iParticipant} '/dataSync.mat'])
                    load([pathData 'Processed/' Participants{iParticipant} '/Events.mat'])

                    % X data
                    DATA = readtable([pathData 'RAW/' Participants{iParticipant} '/Expe/game.xlsx']);

                    % Find variable's line in game table
                    for iLine = 1:size(DATA,1)
                        if strcmpi(DATA.Var1{iLine}, varX{iX})
                            varLine = iLine;
                            break;
                        end
                    end

                    for iCondition = 1:length(Conditions)

                        dataX(iParticipant, iCondition, iGame) = DATA.Var2(varLine);

                        % Y data
                        if strcmpi(varY{iY}, 'IMI')
                            dataY(iParticipant,iCondition, iGame) = nanmedian(Events.(Conditions{iCondition}).(varY{iY}));                   
                        elseif  strcmpi(varY{iY}, 'imiCV')
                            dataY(iParticipant,iCondition, iGame) = Events.(Conditions{iCondition}).(varY{iY});                                               
                        else
                            dataY(iParticipant,iCondition, iGame) = dataSync.(Conditions{iCondition}).(varY{iY});
                        end

                    end

                end

            end

            % Remove outliers
            [dataY(:,:,iGame)] = removeOutliers(dataY(:,:,iGame));

        end

        % Compute delta perf
        deltaY = dataY(:,size(dataY,2)/2+1:end,:) - dataY(:,1:size(dataY,2)/2,:);
        dataX(:,1:2,:) = [];

        % Plot
        [corrType] = plotCorrel(reshape(dataX, size(dataX,1),[],1), reshape(deltaY, size(deltaY,1),[],1), xLabel, yLabel, figTitles, corrType, 3);
        saveas(figure(iFig), [pathResults 'Game/' corrType '/fig_' varX{iX} 'vs' varY{iY} '_noOutliers.png']);


        iFig = iFig+1;
    end

end