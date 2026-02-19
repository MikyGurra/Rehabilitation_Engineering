%load the raw signals
%Return the raw signal in uV filtered in the band specified in the inputs
%
%Input:
%   sig_path:       path of the file .sig
%   board_info:     structure storing the information
%                   about the settings of the acquisition board
%                   Returned by load_xml.
%                   Refers to the help of load_xml for details
%   setup_info:     structure storing the information
%                   about the setup used to acquire the signals
%                   Returned by load_xml.
%                   Refers to the help of load_xml for details
%   sig_info:       structure returned by load_xml.
%                   refers to the help of load_xml for details
%   epoch_length:   length of the signal epoch to load
%                   if not specified, the whole signal is loaded
%   EMG_cut_low:    low cutoff frequency
%   EMG_cut_high:   high cutoff frequency
%
%   flag_filt:      flag used to specify if the filtered signal must be
%                   read
%                   string
%                   empty string if the original signals must be read
%                   the string appended to fhe original signal filename if
%                   the filtered signal must be read
%
%Output:
%
%   sig:            signal samples (in uV)
%                   cell array with one cell for each array used
%                   to acquire the signals
%                   Each cell contains the signals detected by an array
%                   (matrix NCHSxNSAMPS where
%                       NCHS: number of channels in the array
%                       NSAMPS: number of acquired samples)
%
% Author: Marco Gazzoni
% Date: 20070319
%
%Last update:
%   20070320:   added the epoch_length input parameter
%               the signal epoch is loaded within this function
%   20120417:   added the flag_filt input parameter
%
% Copyright (C) 27/10/2006 LISiN Politecnico di Torino (lisin@polito.it)
% All rights reserved

function sig= load_signal_with_bandpass(sig_path, board_info, setup_info, sig_info, epoch_length, EMG_cut_low, EMG_cut_high, flag_filt)% EMG_cut_low, EMG_cut_high,

%if the epoch length is not specified
if (nargin < 5)
    epoch_length= sig_info.length;
end
if(nargin < 6)
    filename= sig_info.filename;
else
    filename= [sig_info.filename(1:end-4) '_filt.sig'];
end

%load the signal
try
    h= fopen([ sig_path '\' filename]);
    sig= fread(h, [setup_info.nchs board_info.fsamp*epoch_length], 'short');
catch
    keyboard
end
fclose(h);

NFFT=1024;

% Band pass filtering
%% coefficienti per il filtraggio passabanda EMG 20 Hz - 400 Hz
[Be,Ae] = butter (5, [EMG_cut_low/board_info.fsamp*2 EMG_cut_high/board_info.fsamp*2]); % EMG band pass filter
for i_array= 1: length(setup_info.array)
    if(~isempty(findstr(setup_info.array(i_array).array, 'el.')))
        for ch=setup_info.array(i_array).array_first_ch:setup_info.array(i_array).array_first_ch+setup_info.array(i_array).nchannels-1  %skip the angle channel
            sig(ch,:)= filtfilt(Be,Ae,sig(ch,:));
        end
    end
end

%% changes the signal from arbitrary units to uV
sig=sig.*0.5*1e6/(sig_info.gain(1)*2^12);


