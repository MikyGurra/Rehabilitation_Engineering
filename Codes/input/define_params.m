%scrip to define parameter values
%a param.mat file is saved in the current directory
%and it must be loaded by the procesing scripts
%
%authors: Marco Gazzoni, Nicolò Celadon
%date: 23042012
%
%last update: 04052012
%
% Copyright (C) 27/10/2006 LISiN Politecnico di Torino (lisin@polito.it)
% All rights reserved

function define_params

global util_path
global data_path

clear all

curr_path= cd;
protocol_path= [curr_path '\..\..\..\'];
%path where the signals are stored relative to the current directory )
signal_path= [protocol_path '\signals\'];
% %path where the kinematic signals are stored relative to the current directory
% signal_path_kin= [protocol_path '\signals\Kinematic'];
emg_path= '\EMG\measures\';
kin_path= 'Kinematic\';

%path with the input parameters
input_path= [protocol_path '\processing\scripts\input\'];
%path with the utility scripts
util_path= [protocol_path '\processing\scripts\utilities\'];
%path with the result
data_path=[protocol_path '\processing\data\'];

%obtain the list of the directories corresponding to the experimental
%sessions
% dirs= dir(signal_path);
% for idir=3:length(dirs)
%     session_codes(idir-2,:)= dirs(idir).name;
% end
% clear dirs

%Characteristics of the matrix
N_ROWS= 8;
N_COLS= 14;


%dynamic range in V (-2.5:2.5)
DYNAMIC= 5;
%nuber of bits in the analog to digital converter
AD_BITS= 12;
%cut_off frequency for EMG filtering
EMG_cut_low= 25;
EMG_cut_high= 450;

fingers= {'thumb'; 'index'; 'middle'; 'ring'; 'small'};
fingers= {'index'; 'middle'; 'ring'; 'small'};
joints= {'PROX'; 'MED'; 'DIST'};

%correspondence between segment/joint/movement and glove channel
%angluar signal is organized in columns.
%First column contains the time stamp.
%Second column contains an increasing index of the number of samples.
%Third column contains the first angular channel. The others columns, since
%24th, have the same correspondance with angular channels.
kin_ch_corresp.thumb.PROX.abd_add=3;
kin_ch_corresp.thumb.PROX.flex_ext= 4;
kin_ch_corresp.thumb.MED.flex_ext= 5;
kin_ch_corresp.thumb.DIST.flex_ext= 6;

kin_ch_corresp.index.PROX.abd_add= 7;
kin_ch_corresp.index.PROX.flex_ext= 8;
kin_ch_corresp.index.MED.flex_ext= 9;
kin_ch_corresp.index.DIST.flex_ext= 10;

kin_ch_corresp.middle.PROX.abd_add= 11;
kin_ch_corresp.middle.PROX.flex_ext= 12;
kin_ch_corresp.middle.MED.flex_ext= 13;
kin_ch_corresp.middle.DIST.flex_ext= 14;

kin_ch_corresp.ring.PROX.abd_add= 15;
kin_ch_corresp.ring.PROX.flex_ext= 16;
kin_ch_corresp.ring.MED.flex_ext= 17;
kin_ch_corresp.ring.DIST.flex_ext= 18;

kin_ch_corresp.little.PROX.abd_add= 19;
kin_ch_corresp.little.PROX.flex_ext= 20;
kin_ch_corresp.little.MED.flex_ext= 21;
kin_ch_corresp.little.DIST.flex_ext= 22;

kin_ch_corresp.metacarpus.wrist.flex_ext= 23;
kin_ch_corresp.metacarpus.wrist.abd_add= 24;

%number of samples for the normalization in time of the cycles
ns_resamp= 500;

%<comments> segment: fingers; joint: CMC MCP PIP DIP; movement: flex_ext; hand in neutral position </comments>
%Esempio di accesso alla variabile
%kin_ch_corresp.(nome_segmento).(nome_joint).(nome_mov)

%Subjects that must be removed in the final analysis
sbj_to_discart= {'PeFr'; 'CeNi'; 'ChFa'};
sbj_to_discart= {'PeFr'; 'ChFa'};
% epoch_length_for_params= 0.50; %epoch length for EMG parameter estimation (in s)
%
% str_muscles= {'Br'; 'TM'}
% %fields of the structure param with the results of the processing
% symb= ['s'; 'o'; 'v'; '^'];

%Define the channels with broken connections
%inizialize tab like zeros [n_rows x n_cols] matrix
bad_ch_tab=zeros(8,14);
%channel with broken connection
broken_ch_row=[2 8 2 3 4 6 6 8 1 4 5];
broken_ch_col=[1 1 2 2 2 2 6 6 7 9 9]  ;

for n=1:length(broken_ch_row)
    bad_ch_tab(broken_ch_row(n), broken_ch_col(n))=1;
end

%define the bad channels for the subjects (manually checked)
bad_ch.AlFa= cell(16,1);
bad_ch.AlFa{1}= [];
bad_ch.ArPa= cell(16,1);
bad_ch.ArPa{1}= [5 13];
bad_ch.ArPa{4}= [8 13];
bad_ch.ArPa{5}= [8 13];
bad_ch.ArPa{6}= [8 3];
bad_ch.ArPa{16}= [8 3; 8 13];
bad_ch.BaAl= cell(16,1);
bad_ch.BaAl{1}= [8 11];
for i=1:16
    bad_ch.GaMa{i}= [4 9];
    bad_ch.GaMa{i}= [5 9];
end
bad_ch.mome= cell(16,1);
for i=1:16
    bad_ch.mome{i}= [8 3];
end
bad_ch.PaMa= cell(16,1);
bad_ch.PaMa{1}= [6 13; 5 14];
bad_ch.PaMa{9}= [8 12; 7 14];
bad_ch.RoSt= cell(16,1);
for i= [1 2 3 5 6 8 13 16]
    bad_ch.RoSt{i}= [8 13];
end

save params