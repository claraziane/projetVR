clear;
close;
clc;

Conditions   = {'preTapSP'; 'preTapST'; 'preTapDT';...
                'postTapSP'; 'postTapST'; 'postTapDT'}; 

Participants = {'VR01'; 'VR02'; 'VR03'; 'VR04'; 'VR05';...
                'VR06'; 'VR07'; 'VR08'; 'VR09'; 'VR10';...
                'VR11'; 'VR12'; 'VR13'; 'VR14'; 'VR15';...
                'VR16'; 'VR17'; 'VR18'; 'VR19'; 'VR20';...
                'VR21'}; 
Time     = [];

for iParticipant = length(Participants)

    % Import data
    pathImport = (['/Users/claraziane/Library/CloudStorage/OneDrive-UniversitedeMontreal/Projets/projetVR/DATA/Processed/' Participants{iParticipant} '/']);
    load([pathImport 'Events.mat'])

    IMI = nan(1000,6);

    for iCondition = 1:length(Conditions)
        IMI(1:length(Events.(Conditions{iCondition}).IMI),iCondition) = Events.(Conditions{iCondition}).IMI;

    end

end
