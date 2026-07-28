clear;
close all;
clc;

% Declare paths
pathData      = '/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/RAW/';
pathProcessed = '/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/Processed/';

Participants = {'VR02'; 'VR03'; 'VR04'; 'VR05'; 'VR06'; 'VR07'; 'VR09';...
                'VR10'; 'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15'; 'VR16'; 'VR17'; 'VR18'; 'VR19';...
                'VR20'; 'VR21'; 'VR22'; 'VR23'; 'VR24'; 'VR25'};

Time   = {'Pre'; 'Post'};
Tests  = {'Flexibility'; 'Inhibition'; 'workingMemory'};
Scores = {'FV3_ERR0'; 'FV3_MDN0'; 'GO2_ERR0'; 'GO2_MDN0'; 'WM3_ERR0'; 'WM3_OMI0'};

% Preallocate matrix
dataTap = nan(length(Participants), length(Scores), length(Time));

%% Extract TAP scores
for iParticipant = 1:length(Participants)

    % Path to store result structures
    pathParticipant = [pathProcessed Participants{iParticipant} '/'];


    for iTime = 1:length(Time)

        % Path to store result structures
        pathParticipant = [pathProcessed Participants{iParticipant} '/'];

        % Load data
        tableTAP = readtable([pathData Participants{iParticipant} '/TAP/TAP_' Time{iTime} '.csv']);

        % If data was exported in French, replace commas with dots
        for iVar = [10:20 23:71 74:size(tableTAP,2)]
            if iscell(tableTAP{1,iVar})
                commaLoc = cell2mat(strfind(tableTAP{1,iVar}, ','));
                if commaLoc > 0
                    tableTAP{1,iVar}{1,1}(commaLoc) = '.';
                end
            end
        end

        for iScore = 1:length(Scores)
            if iscell(tableTAP.(Scores{iScore}))
                dataTap(iParticipant, iScore, iTime) = str2double(cell2mat(tableTAP.(Scores{iScore})));
            else
                dataTap(iParticipant, iScore, iTime) = tableTAP.(Scores{iScore});
            end
            dataCogRaw.(Time{iTime}).(Scores{iScore}) = dataTap(iParticipant, iScore, iTime);
        end
        clear tableTAP

    end

    % Save raw data
    save([pathParticipant 'dataCogRaw'], 'dataCogRaw');
    clear dataCogRaw

end

%% Z-score transform
for iTime = 1:length(Time)
    for iScore = 1:length(Scores)
        dataTap(:, iScore, iTime) = zscore(dataTap(:, iScore, iTime));

    end
end

for iParticipant = 1:length(Participants)

    % Path to store result structures
    pathParticipant = [pathProcessed Participants{iParticipant} '/'];

    for iTime = 1:length(Time)

        iTest = 1;
        for iScore = 1:2:length(Scores)
            dataCog.(Time{iTime}).(Tests{iTest}) = (dataTap(iParticipant,iScore,iTime) + dataTap(iParticipant,iScore+1,iTime)) / 2;
            iTest = iTest+1;
        end

    end
    save([pathParticipant 'dataCog'], 'dataCog');
    clear dataCog


end

%% Amedeo's method
% for iParticipant = 1:length(Participants)
% 
%     % Path to store result structures
%     pathParticipant = [pathProcessed Participants{iParticipant} '/'];
% 
%     for iTime = 1:length(Time)
% 
%         iTest = 1;
%         for iScore = 1:2:length(Scores)
%             if iScore <4
%                 dataCog.(Time{iTime}).(Tests{iTest}) = (dataTap(iParticipant,iScore,iTime)+1) * dataTap(iParticipant,iScore+1,iTime);
%             else
%                 dataCog.(Time{iTime}).(Tests{iTest}) = dataTap(iParticipant,iScore,iTime) + dataTap(iParticipant,iScore+1,iTime) ;
%             end
%             iTest = iTest+1;
%         end
% 
%     end
%     save([pathParticipant 'dataCog'], 'dataCog');
%     clear dataCog
% 
% 
% end