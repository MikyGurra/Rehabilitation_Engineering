function feat_vals = feature_extractor(sigs)

% Function performing the feature extraction on the selected channels
%
% Input:
%    sigs: channels x samples matrix
%
% Output:
%   feat_vals: (channels x features) x 1 vector containing the feature
%   values
%
% Author: Camilla Dona (s338964) and Michele Gurra (s341858)
% date: 20261027

% 3 temporal features were chosen for this project: 
% Mean Absolute Value (MAV), Waveform Length (WL), Slope Sign Changes (SSC)

%Calculate the MAV for every channel
MAV = mean(sigs,2);

%Compute the difference vector for every channel
d_sig = diff(sigs,1,2);

%Calculate the WL and SSC for every channel
WL = sum(abs(d_sig),2);
SSC = sum((d_sig(:,1:end-1).* d_sig(:,2:end))<0,2);

%Concatenate the features to obtain a 12x1 output vector 
feat_vals = [MAV;WL;SSC];

end