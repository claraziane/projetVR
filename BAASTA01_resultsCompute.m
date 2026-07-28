clear;
close all;
clc;

% Declare paths
pathData = '/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/Processed/';

Participants = {'VR02'; 'VR03'; 'VR04'; 'VR05'; 'VR06'; 'VR07'; 'VR09';...
                'VR10'; 'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15'; 'VR16'; 'VR17'; 'VR18'; 'VR19';...
                'VR20'}; %; 'VR21'; 'VR22'; 'VR23'; 'VR24'; 'VR25'

Time   = {'Pre'; 'Post'};

testName      = { 'BAT'; 'pacedTap'}; 
Tests         = {'BAT_medium_dprime'; 'Paced_music_ross_best'};
extensionNameTapping = {'itiCV'; 'itiMean'; 'Async'; 'Rayleigh'; 'asyncSEM'; 'vectorDir'; 'vectorLength'};
ExtensionsPacedTapping = {'_CV_iti';...
                            '_mean_iti';...
                            '_mean_absolute_asynchrony'; ...
                            '_rayleigh';...
                            '_sem_absolute_asynchrony';...
                            '_vector_direction'; ...
                            '_vector_length'};

% Import test scores
Scores = readtable([pathData 'BAASTA_all-scores.csv']);

for iParticipant = 1:length(Participants)

    for iTime = 1:length(Time)

        % Define path to save data structure
        pathParticipant = fullfile(pathData, Participants{iParticipant}, '/');

        % Find participant line in CSV file
        participantLine = Scores.subject;
                                        
        for iLine = 1:length(participantLine)
            if strcmpi([Participants{iParticipant} '_' Time{iTime}], participantLine{iLine})
                participantIndex = iLine;
            end
        end

        for iTest = 1:length(Tests)

            if strcmpi(testName{iTest}, 'BAT')
                resultsBAASTA.([Time{iTime}]).([testName{iTest}]) = Scores.([Tests{iTest}])(participantIndex);
                BAT(iParticipant, iTime) = Scores.([Tests{iTest}])(participantIndex);
            
            elseif strcmpi(testName{iTest}, 'pacedTap')
                iExtension = length(ExtensionsPacedTapping);

                for iVariable = 1:iExtension
                    resultsBAASTA.([Time{iTime}]).([testName{iTest}]).([extensionNameTapping{iVariable}]) = Scores.([Tests{iTest} ExtensionsPacedTapping{iVariable}])(participantIndex);

                    if strcmpi(([Tests{iTest} ExtensionsPacedTapping{iVariable}]), 'Paced_music_ross_best_vector_length')
                        pacedTap(iParticipant, iTime) = Scores.([Tests{iTest} ExtensionsPacedTapping{iVariable}])(participantIndex);
                    end

                end

            end

        end

    end
    % Save results
    save([pathParticipant '/resultsBAASTA.mat'], 'resultsBAASTA');


end

%% Compute Beat Tracking Index

% Z-score transform
for iTime = 1:length(Time)
    zBAT(:,iTime)   = (BAT(:,iTime) - mean(BAT(:,iTime)))/std(BAT(:,iTime));
    zTap(:,iTime)   = (pacedTap(:,iTime) - mean(pacedTap(:,iTime)))/std(pacedTap(:,iTime));

    % Compute beat tracking index
    BTI(:,iTime)  = mean(horzcat(zBAT, zTap),2);

    for iParticipant = 1:length(Participants)
        pathParticipant = fullfile(pathData, Participants{iParticipant}, '/');
        load([pathParticipant '/resultsBAASTA.mat'])
        
        % Store results in structure
        resultsBAASTA.([Time{iTime}]).BTI = BTI(iParticipant,iTime);

        % Save results
        save([pathParticipant '/resultsBAASTA.mat'], 'resultsBAASTA');
                 
    end

end