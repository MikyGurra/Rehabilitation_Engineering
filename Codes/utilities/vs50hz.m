function [y_out, noise]=vs50hz(x_in,fs,fn);
%
%function [y_out, noise]=vs50hz(x_in,fs,fn);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Filtro adattativo per eliminare i 50Hz dal segnale SEMG        %
%% Versione con riferimento generato artificialmente e modificato %
%% tramite retroazione per seguire l'interferenza                 %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% x_in segnale da filtrare
% fs frequenza di campionamento
% fn frequenza dell'interferenza
%
% y_out segnale filtrato
% noise rumore stimato
	
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Definisco i parametri del filtro %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% fn ----> Frequenza del rumore (50 Hz)
% coef ---> Stabilisce velocità di convergenza e accuratezza del filtro
% peso ---> Vettore di servizio per generare il riferimento artificiale
% amp ---> Ampiezza stimata dell'interferenza di rete
% l_r ---> Lunghezza del segmento per il calcolo di amp
% coef=.. di seguito viene stimato

peso=[2*cos(2*pi*fn/fs) -1].';
amp=0;
l_r=1*floor(fs/fn);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Definisco i vettori che conterranno l'uscita, %
% il riferimento e i segnali ausiliari          %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Creo i vettori che conterranno il segnale filtrato e il rumore eliminato
% y_out ---> Segnale filtrato
% noise ---> Rumore eliminato
durata=length(x_in);
y_out=zeros(1,durata+1);
noise=zeros(1,durata);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Eseguo l'algoritmo per il filtraggio adattativo %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

for cont=1:durata,
   
   if cont>l_r
      %Aggiorno il segnale filtrato
      ref=ref_ad*peso;
      y_out(cont+1)=x_in(cont)-ref;
      
      %Aggiorno il riferimento
      ref_ad(2)=ref_ad(1);
      %ref_ad(1)=ref;
      ref_ad(1)=coef*sign(y_out(cont+1)-y_out(cont))+ref;
      
      %Aggiorno il vettore del rumore eliminato
      noise(cont)=ref;
   else
      % Calcolo il valore di amp
      amp=amp+x_in(cont)^2;
      if cont==l_r
         amp=2*sqrt(amp/l_r);
         
         %Imposto il vettore utilizzato per generare il riferimento
         ref_ad=amp*sin(2*pi*fn*[2 1]/fs);
         
         % Imposto il valore del coefficiente di convergenza
         coef=amp/200;
         %coef=amp/10;
      end
      % Lascio inalterata l'uscita
      y_out(cont+1)=x_in(cont);
   end
end


y_out=y_out(2:end);