%function [ajs rch sig]= align_acquisition(sta, sig, calib, fsamp, lcom)

%Conversion of angular displacement in degrees.

%Find the start and end of the movement on the signals recorded
%with the EMG-USB and glove, and take the segnal some ms  before the
%first threshold crossing and after the last threshold crossing.

%Resamples the signal by adding to the left and right signal flipped so as
%not to introduce discontinuities

%Find the delay between the two signals used to syncronize

%input:
%   sta: joint signal from glove to be aligned.
%   sig: signals acquired during the experimental session with EMG-USB
%   calib: calibration file to convert the angular displacement in degrees.
%   fsamp: sampling frequency for resampling kinematic signal
%   lcom: comment line that describe the experimental session

%output
%   ajs: aligned joint signals.
%   rch: reference channel taken with EMG-USB
%   sig: signals EMG-USB


%Author: Marco Gazzoni, Nicolò Celadon
%Date: 24042012
%
%Last update: 04052012

function [ajs rch sig]= align_acquisition(sta, sig, kin_channel, calib, fsamp, lcom)



%extract kinematic channel from .sig file
rch=sig(121,:);
% EMG band pass filter
[Be,Ae] = butter (4, [2.5/fsamp*2]);
rch= filtfilt(Be,Ae,rch);
%Arranged in row the file sta (signal to be aligned)
if length(sta(1,:))<length(sta(:,1))
    sta=sta';
end

% Conversion of angular displacement in degrees.
for i_ch=3:24           %2:23 channel of interest in kinematic file
    sta(i_ch,:)= (sta(i_ch,:)-min(sta(i_ch,:)))/(max(sta(i_ch,:))-min(sta(i_ch,:)));
    sta(i_ch,:)=sta(i_ch,:)*(calib(i_ch-2,3)-calib(i_ch-2,2))+calib(i_ch-2,2);
    %Degrees conversion for EMG-USB kinematic channel
    if(i_ch==kin_channel)
        rch= (rch-min(rch))/(max(rch)-min(rch));
        rch=rch*(calib(i_ch-2,3)-calib(i_ch-2 ,2))+calib(i_ch-2 ,2);
    end
end

%Find the start and end of the movement on the signals recorded
%with the EMG-USB and glove.
%The crossing of 50 degree threshold is used
%For vEMGUSB signal
voffset= (max(rch)+min(rch))/2*1.25;
voffset= max(rch)*2/3;
v_ist=diff(sign(rch-voffset));
up= find(v_ist==2);
down= find(v_ist==-2);
try
%Check if the hand opening/closing at the beginning
%and at the end are missed
if(up(1)<0.25*length(v_ist))
    i_emgusb_start= up(1);
else
    i_emgusb_start= 1;
end
if(down(end)>0.75*length(v_ist))
    i_emgusb_end= down(end);
else
    i_emgusb_end= length(v_ist);
end
catch
    keyboard
end
sig= sig(:,i_emgusb_start:i_emgusb_end);
rch= rch(i_emgusb_start:i_emgusb_end);

%for glove hardware

ch=12;
voffset= (max(sta(ch,:))+min(sta(ch,:)))/2;
voffset= max(sta(ch,:))*2/3;
v_ist=diff(sign(sta(ch,:)-voffset));
up= find((v_ist)==2);
down= find((v_ist)==-2);
%Check if the hand opening/closing at the beginning
%and at the end are missed
if(up(1)<0.25*length(v_ist))
    i_glove_start= up(1);
else
    i_glove_start= 1;
end
if(down(end)<0.75*length(v_ist))
    i_glove_end= down(end);
else
    i_glove_end= length(v_ist);
end
sta= sta(:,i_glove_start:i_glove_end);

[ajs fs] = resample_with_timestamp(sta, fsamp);


% % ----------------------------
% % Plot aligned signals
% % ----------------------------
% 
% hold off
% screen_size = get(0, 'ScreenSize');
% f1 = figure(1);
% set(f1, 'Position', [0 0 screen_size(3) screen_size(4) ] );
% t_emg= ([1:length(rch(1:end))])/fsamp;
% plot(t_emg, rch, 'r');
% hold on
% t_glove= [1:length(ajs(ch,:))]/fsamp;
% plot(t_glove, ajs(ch,:), 'k')
% xlabel('tplime [s]','FontSize', 12)
% ylabel('angular displacement [deg]','FontSize', 12)
% title(lcom, 'FontSize', 14)
% legend('EMG_USB', 'Glove','Location','SouthWestOutside')
% 
% pause(0.5)

