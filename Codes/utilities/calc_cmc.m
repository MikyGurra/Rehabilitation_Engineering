%calc the coefficient of multiple correlation (CMC) 
%
%Input: 
%   data:   matrix (n_cycs x n_samps)
%
%Author: Marco Gazzoni
%Date: 20080311

function [Rcmc CV]= calc_cmc(data)

%calc the coefficient of multiple correlation
[n_cycles n_samps]= size(data);

% Determine maximum and minimum values of data.

%Cycle on the samples
%keyboard
tmean= nanmean(data);       %Calc mean
tstd= std(data);            %Calc standard deviation

% tciupper= tmean+1.96*tstd;  %determine upper limit of 95%CI
% tcilower= tmean-1.96*tstd;  %determine lower limit of 95%CI

tcv= abs(tstd./tmean*100); %determine the coefficient of variation

% for i_sample = 1:n_samps
%    tcv(i_sample) = abs(tstd(i_sample)/tmean(i_sample)*100); %determine the coefficient of variation
% end
% tciupper=tciupper';
% tcilower=tcilower';

%keyboard
%Determine the grand mean
grandmean=nanmean(nanmean(data));

% Calculate the coefficient of multiple correlation and the coefficient of variation
% MSE=0;
% for i_sample = 1:n_samps
%    for i_cycle = 1:n_cycles
%       tdev(i_cycle,i_sample)=(data(i_cycle,i_sample)-tmean(i_sample))^2;
%    end
%    MSE = MSE + sum(tdev(1:n_cycles,i_sample));
% end
temp= (data-repmat(tmean,[n_cycles 1])).^2;
MSE= sum(sum(temp(find(isfinite(temp))))); 
MSE = MSE/(n_samps*(n_cycles-1));
% MST = 0;
% for i_sample = 1:n_samps
%    for i_cycle = 1:n_cycles
%       inddev(i_cycle,i_sample) = (data(i_cycle,i_sample)-grandmean)^2;
%    end
%    MST = MST + sum(inddev(1:n_cycles,i_sample));
% end
temp= (data-grandmean).^2;
MST= sum(sum(temp(find(isfinite(temp)))));
MST = MST/(n_samps*n_cycles-1);
Rsquare = 1-MSE/MST;
Rcmc = sqrt(Rsquare);
CV = mean(tcv);

% % Display the averaged curve with the 95% confidence interval band.
% plot(tciupper,'b:');
% hold on
% plot(tcilower,'g:');
% plot(tmean, 'r');
% title('The averaged curve with the 95% confidence interval band.');
% hold off

% Display results of analysis.
% fprintf('\n');
% fprintf('%s\n', '*************************************************************');
% fprintf('%s\n', 'RESULTS OF ANALYSIS:');
% fprintf('\n');
% fprintf('%s\n', 'Please see figure.');
% fprintf('\n');
% fprintf('%s', 'The coefficient of multiple correlation is ');
% fprintf('%1.4f', Rcmc);
% fprintf('%s\n', '.');
% fprintf('%s', 'The mean coefficient of variation is ');
% fprintf('%3.4f', CV);
% fprintf('%s\n', '%.');
% fprintf('%s\n', '*************************************************************');
% fprintf('\n');
