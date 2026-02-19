% function sig = reorganize_ch_for_textile_mat(s_in)
%
% Rearranges the channels of sEMG signal taken with textile sleeve and
% amplifier (EMG-USB,  LISiN – OTbioelettronica)
% Without reorganization the channels result in this order:
% 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 | 32  … 17 | 48 … 33 | … | 112 … 105
% After reorganization
% 1…16 | 17 … 32 | 33 … 48 | … | 105 … 112
%
% Function corrects also hardware problem of reversed channels (50 and 53).
%
% Input:
%     s_in= signal to be reorganized
%
% Output:
%     sig= reorganized signal

% author: Marco Gazzoni, Nicolo' Celadon
% date: 08052012
%
% last update:

function sig = reorganize_ch_for_textile_mat(s_in, setup_info)

%The textile matrix used has some uncorrect connections.
%The following code correct the problem

i=[50 53];
i_new= [53 50];
s_in(i,:)= s_in(i_new,:);

n_connectors=7;     %Textile sleeve has 7 connectors, each has 16 Ch.
for i_connector=1:n_connectors
    ch_to_flip= [(i_connector-1)*16+1:i_connector*16];
    sig(ch_to_flip,:)= flipud(s_in(ch_to_flip,:));
end

for i_array= 1: length(setup_info.array)
    if(isempty(findstr(setup_info.array(i_array).array, 'el.')))
        for ch=setup_info.array(i_array).array_first_ch:setup_info.array(i_array).array_first_ch+setup_info.array(i_array).nchannels-1  %skip the angle channel
           sig(ch,:) = s_in(ch,:);
        end
    end
end
