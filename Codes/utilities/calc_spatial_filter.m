%function calc_spatial_filter(signal, sp)
%
%Calc the specified spatial filter for the signals recorded with the textile matrix used in the IIT pilot protocols
%starting form the signal stored in the .sig files (monopolar)
%
%Input:
%
%   sig
%
%   sp: string specifying the spatial filter to calculate
%
%Output:
%
%   sp_sig: spatially filtered signal
%
%
%author: Marco Gazzoni
%date: 21052012
%last update:
function sp_sig= calc_spatial_filter(sig, sp, N_ROWS, N_COLS)

%Reorganize the acquired channel in a cell array {row,col}
%each cell contains the channel samples
for i_col=1:N_COLS
    for i_row=1:N_ROWS
        MONO{i_row, i_col}= sig((i_col-1)*N_ROWS+i_row,:);
    end
end

switch upper(sp)
    case {'MONO'}
        sp_sig= MONO;
    case 'LSD'
        %Calc the longitudinal single differential
        sig= diff(sig);
        for i_col=1:N_COLS
            for i_row=1:N_ROWS-1
                SD{i_row, i_col}= sig((i_col-1)*N_ROWS+i_row,:);
            end
        end
        sp_sig= SD;
    case 'TSD'
        for i_col=1:N_COLS-1
            for i_row=1:N_ROWS
                TSD{i_row, i_col}=  MONO{i_row, i_col}-MONO{i_row, i_col+1};
            end
        end
        sp_sig= TSD;
    case 'LP'
        for i_col=2:N_COLS-1
            for i_row=2:N_ROWS-1
                LP{i_row-1, i_col-1}=  -4*MONO{i_row, i_col}+ ...
                    MONO{i_row-1, i_col}+ MONO{i_row, i_col-1} + ...
                    MONO{i_row, i_col+1}+MONO{i_row+1, i_col};
            end
        end
        sp_sig= LP;
    otherwise
        disp('Unknown method.')
end


