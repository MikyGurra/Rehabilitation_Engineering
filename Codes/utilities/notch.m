% %Filter Designer (FD.m)
%     FS = input('Sampling Frequency: ');
%     F0 = input('Notch Frequency: ');
%     FG = input('Frequency to Set Gain: ');
%     FGAINdB = input['Gain (dB) at ' num2str(FG) 'Hz: '];

function [a b]= iir_notch(fs, f0)

fn = fs/2;              %#Nyquist frequency
freqRatio = f0/fn;      %#ratio of notch freq. to Nyquist freq.

notchWidth = 0.01;       %#width of the notch
zeros = [exp( sqrt(-1)*pi*freqRatio ), exp( -sqrt(-1)*pi*freqRatio )];
poles = (1-notchWidth) * zeros;
% figure;
% zplane(zeros.', poles.');

b = poly( zeros ); %# Get moving average filter coefficients
a = poly( poles ); %# Get autoregressive filter coefficients

%figure;
%freqz(b,a,32000,fs)