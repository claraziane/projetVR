clear;
close all;
clc;

addpath '/Users/claraziane/Documents/Académique/Informatique/projectBehavioural'

Participants = {'VR25'}; 
Conditions   = {'preTapSP'; 'preTapST'; 'preTapDT';...
                'postTapSP'; 'postTapST'; 'postTapDT'}; 

for iParticipant = 1:length(Participants)

    for iCondition = 1:length(Conditions)

        % Create path for cleaned data or load preexisting data
        pathExport = (['/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/Processed/' Participants{iParticipant} '/']);
        if ~exist(pathExport, 'dir')
            mkdir(pathExport)
        elseif exist([pathExport 'Events.mat'], 'file')
            load([pathExport 'Events.mat'])
        end

        % Load results from .TXT file as table
        file = (['/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/RAW/' Participants{iParticipant} '/Kinetics/' Conditions{iCondition} '.TXT']);
        Data = readtable(file);

        [startTime] = getTrialStartTime(file);
        endTime     = startTime + (1000*149);

        %% Extract beat-related events
        if strcmpi(Conditions{iCondition}(end-1:end), 'ST') || strcmpi(Conditions{iCondition}(end-1:end), 'DT')
            BPM = getBPM(file);
            IBI = (60/BPM)*1000;
            beatOnsets = ceil([startTime:IBI:endTime])';

            Events.(Conditions{iCondition}).BPM        = BPM;
            Events.(Conditions{iCondition}).beatOnsets = beatOnsets;
            Events.(Conditions{iCondition}).IBI        = IBI;

            % Extract oddball information
            if strcmpi(Conditions{iCondition}(end-1:end), 'DT')
                beats = nan(size(Data,2),1);
                for iCell = 1:size(Data,2)
                    if isa(Data.(strcat('Var', num2str(iCell)))(end), 'cell')
                        beats(iCell,1) = str2double(Data.(strcat('Var', num2str(iCell)))(end));
                    elseif isa(Data.(strcat('Var', num2str(iCell)))(end), 'double')
                        beats(iCell,1) = Data.(strcat('Var', num2str(iCell)))(end);
                    end
                end

                % Only keep beats that were actual played to the participant
                Events.(Conditions{iCondition}).Oddball = beats(1:length(beatOnsets));

            end

        end

        %% Extract movement-related events
        Data = table(Data.Var1, Data.Var2, Data.Var3, Data.Var4, Data.Var5, Data.Var6, Data.Var7,'VariableNames', {'nTap', 'Movement', 'mvtOnset', 'mvtOffset', 'maxForceTime','maxForce', 'missedFrames'});
        
        forceThreshold = 100;
        figure; plot(Data.maxForce), 
            hold on, 
            plot(Data.nTap(Data.maxForce < forceThreshold), Data.maxForce(Data.maxForce < forceThreshold), 'r*');    
            ylabel('Max Force')

        % Extracting mvt onsets
        Onsets = []; 
        Onsets = Data.mvtOnset; %Data.mvtOnset(Data.maxForce>forceThreshold)
        Onsets(Onsets == 0) = NaN;
        Onsets = Onsets(~isnan(Onsets));
        Onsets(Onsets < startTime) = [];
        Onsets(Onsets > endTime) = [];
        Onsets = Onsets(5:end-1);

        IMI = [];
        IMI = diff(Onsets);
        figure; plot(IMI); hold on;
      
        % If mvt misses
        Threshold = 100;
        mvtAdded = sum(IMI < Threshold);
        if mvtAdded >= 1
            addedIndex = find(IMI  < Threshold, length(IMI(IMI < Threshold)));
            plot(addedIndex, IMI(IMI < Threshold), 'r*');
            Onsets(addedIndex+1) = NaN;
            IMI = diff(Onsets);
            figure; plot(IMI);
        end
        IMI = diff(Onsets);
        figure; plot(IMI);

        % Cadence computation
        if isnan(Onsets(end)) 
            Onsets(end) = [];
        end
        cadence = round((60000 / (Onsets(end)-1 - Onsets(1))) * (length(Onsets(~isnan(Onsets)))-1));
       
        % Computing coefficient of variability of inter-mvt intervals
        imiStd = nanstd(IMI);
        imiCV = imiStd/nanmean(IMI);

        mvtFreq = cadence/60;

        Events.(Conditions{iCondition}).mvtOnsets   = Onsets;
        Events.(Conditions{iCondition}).Cadence     = cadence;
        Events.(Conditions{iCondition}).mvtFreq     = mvtFreq;
        Events.(Conditions{iCondition}).IMI         = IMI;
        Events.(Conditions{iCondition}).imiCV       = imiCV;
        Events.(Conditions{iCondition}).sampFreq    = 1000;

        %             Events.(Conditions{iCondition}).mvtOnsets   = NaN;
        %             Events.(Conditions{iCondition}).Cadence     = NaN;
        %             Events.(Conditions{iCondition}).mvtFreq     = NaN;
        %             Events.(Conditions{iCondition}).IMI         = NaN;
        %             Events.(Conditions{iCondition}).imiCV       = NaN;
        %             Events.(Conditions{iCondition}).sampFreq    = 1000;

        % Save structure of processed data
        save([pathExport '/Events'], 'Events');
        clear Data cadence step
        close all;

    end

end