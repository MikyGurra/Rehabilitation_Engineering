%function kin_channel= identify_joint_channels(comment, kin_ch_corresp)
%
%Identify on the basis of the comment to the signal
%the channels corresponding to the joints involved in the
%movement
%Actually only one joint at once is managed 
%
%Input:
%
%Output:
%
function kin_channel= identify_joint_channels(comment, kin_ch_corresp)

%Extract the information about the performed task
task= parse_comment(comment);
%Identify the channels from the glove storing the angles of the
%joints mainly involved in the movement
kin_channel= [];
for i_m=1:length(task.movement)
    for i_j=1:length(task.joint)
        for i_s=1:length(task.segment)
            kin_channel= [kin_channel kin_ch_corresp.(task.segment{i_s}).(task.joint{i_j}).(task.movement{i_m})];
        end
    end
end


%Manages some specific conditions
if(strfind(comment, 'open'))
    kin_channel=12;
end

if(strfind(comment, 'COUNT'))
    kin_channel=12;
end

if(strcmp(task.segment, 'thumb'))
    kin_channel=5;        %PROX joint of thumb is not good, choose MED
                          %joint
end

if(strcmp(task.segment, 'index'))
    kin_channel=9;        %PROX joint of index is not good, choose MED
                          %joint
end

if(strcmp(task.segment, 'little'))
    kin_channel=20;        %MED joint of little is not good, choose PROX
                          %joint
end

if(length(kin_channel)>1)
    kin_channel=kin_channel(2);
end
