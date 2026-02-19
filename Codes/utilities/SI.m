function [y AvSpt_] = SI(x,N,fs,M,fi,dfi,II,Arm,wname);

%###################################################
% ANC RLS Normalizzato
%###################################################
%###################################################
%
% Titolo : RLS_norm.m
% Autore : G.Girau
% Data   : Dicembre 05
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% y = SI(x,N,fs,M,fi,Arm,wname);
% Rimuove il disturbo di rete tramite interpolazione spettrale 
%
% x      : segnale d'ingresso (nel dominio temporale)
% N      : Lunghezza del vettore x
% fs     : frequenza di campionamento
% M      : ampiezza della finestra temporale (epoca) per il calcolo 
%          dello spettro interpolato (default : M = N)
% fi     : frequenza del disturbo da rimuovere (50Hz)
% dfi    : semi-ampiezza dell'intervallo di interpolazione [fi-dfi,fi+dfi]
% II     : Definisce l'ampiezza degli intervalli su cui è definita la
%        : funzione interpolante ([fi-dfi-II,fi-dfi) e (fi+dfi,fi+dfi+II])
%        % (Valore consigliato per II = 5)
% Arm    : Definisce le armoniche da rimuovere (Ex: Arm = [1 3 5] -> Rimuove
%          le armoniche a frequenza fi, 3fi e 5fi.
% wname  : tipo di finestra per il calcolo dello spettro 
%          (digitare 'help window' per conoscere i tipi di finestra a disposizione. 
%          Per M > 128 si consiglia l'uso di finestre rettangolari (wname =
%          'rectwin'), altrimenti la finestra di Hanning (wname = 'hann'). 
%
%
% Autore: G.Girau
% Ultima revisione: 22/09/05


% Calcolo dello spettro medio su finestre (epoche) di lunghezza M
AvSpt = zeros(1,M); %Average Spectrum

for i= 1:M:N 
    if(i+M-1 <= N)
    AvSpt = AvSpt' + fft(x(i:i+M-1).*feval(wname,M));
    end
end

% Se N non è multiplo di M l'ultima finestra è completata da zeri
LW = rem(N,M);
if LW~= 0
    AvSpt = AvSpt + fft(x(N-LW+1:N).*feval(wname,LW)',M);
end

AvSpt = AvSpt / ceil(N/M); % media 

% Normalizzazione di AvSpt 
AvSpt = N/M*AvSpt;

% Spettro del segnale x su N punti 
X = fft(x.*feval(wname,N));

for i = 1:length(Arm)
    % frequenza dell'armonica considerata
    fi_ = Arm(i)*fi;    

    % Definizione della funzione interpolante: si considerano due intervalli
    % di ampiezza II a sx di fi-dfi e a dx di fi+dfik.     
    k = round(II*N/fs);

    Ninf = round((fi_-dfi)*N/fs)+1;
    Nsup = round((fi_+dfi)*N/fs)+1;

    % Spettro medio definito su N punti
    fM = (0:M-1)/M*fs;
    fN = (0:N-1)/N*fs;
    AvSpt_ = interp1(fM,AvSpt,fN,'linear');
    
    
    % Definizione della funzione interpolante
    Itp = [mean(AvSpt_(Ninf-k:Ninf-1)) mean(AvSpt_(Nsup+1:Nsup+k))];
    
    % Intervallo di interpolazione
    ffN_ = fN(Ninf:Nsup);

    % Interpolazione (Sia ampiezza che fase)
    YY = interp1([fN(Ninf-1) fN(Nsup+1)],Itp,ffN_,'linear');
        
    % Available Interpolation Methods
    % 'nearest' -> Nearest neighbor interpolation
    % 'linear'  -> Linear interpolation (default)
    % 'spline'  -> Cubic spline interpolation
    % 'pchip'   -> Piecewise cubic Hermite interpolation
    % 'cubic'(  -> Same as 'pchip')

    % sostituzione dei valori interpolati nella FFT del segnale 
    % in ingresso (N punti)    
    X(Ninf:Nsup) = YY;
    X(N-Nsup+2:N-Ninf+2) = fliplr(conj(YY));
end

% Trasformazione dello spettro interpolato nel dominio temporale
y = ifft(X);

