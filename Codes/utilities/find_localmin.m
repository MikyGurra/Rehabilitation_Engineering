function index = Find_localmin(x, plotOpt, color)
% Find_localmax Find local minima of a vector
%	The output is a vector with the indexes of minima positions


if nargin==0, selfdemo; return; end
if nargin<2, plotOpt=0; end

b1 = x(2:end-1)<x(1:end-2);
b2 = x(2:end-1)<x(3:end);
index = 0*x;
index(2:end-1) = (b1 & b2);
%Manage the first sample
if x(1)<x(2), index(1)=1; end
%Manage the last sample
if x(end)<x(end-1), index(end)=1; end

index= find(index);

%Plot the local maxima position if required
if plotOpt,
	time = 1:length(x);
	plot(time, x, color)
    hold on
    plot(time(logical(index)), x(logical(index)), [color '^']);
end

