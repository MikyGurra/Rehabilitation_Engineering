

function [out fs]  = resample_with_timestamp(s_in, fs_desired)

if length(s_in(1,:))>length(s_in(:,1))
    s_in=s_in';
end

time=s_in(:,1);
st=s_in(1,1);
en=s_in(end,1);

t_s= en-st;
n_samples= t_s*fs_desired;
uniform_time=linspace(st,en, n_samples);

try
    ts=timeseries(s_in, time);
    res_ts=resample(ts, uniform_time);
    out=res_ts.data;
catch
    keyboard
end
out=(out)';

%Verify if fs is uniform
fs=1./diff(out);

