%scrip to define parameter values
%a param.mat file is saved in the current directory
%and it must be loaded by the procesing scripts
%
%authors: Marco Gazzoni, Nicolò Celadon
%date: 23042012
%
%last update: 20120908


function define_params_title

clear all

protocol_path= 'g:\marco.gazzoni\bck_lacie_20110110\marco.gazzoni\projects\IIT_torino\protocols\single_fingers_hand_gesture\';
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
result_path=[protocol_path '\processing\results\'];

protocol.task{1}= 'Flexion-extension wrist (pronated)';
protocol.task{2}= 'Flexion-extension wrist (neutral)';
protocol.task{3}= 'Abduction-adduction wrist (pronated)';
protocol.task{4}= 'Abduction-adduction wrist (neutral)';
protocol.task{5}= 'Opening-closing of the hand (pronated)';
protocol.task{6}= 'Opening-closing of the hand (neutral)';
protocol.task{7}= 'Flexion-extension MCP index';
protocol.task{8}= 'Flexion-extension MCP middle';
protocol.task{9}= 'Flexion-extension MCP ring';
protocol.task{10}= 'Flexion-extension MCP little';
protocol.task{11}= 'Flexion-extension PIP index';
protocol.task{12}= 'Flexion-extension PIP middle';
protocol.task{13}= 'Flexion-extension PIP ring';
protocol.task{14}= 'Flexion-extension PIP little';
protocol.task{15}= 'Flexion-extension CMC thumb';
protocol.task{16}= 'Count (neutral)';

save params_title