%script to  read acquisition setup information
%from the xml file created using the acquisition software
%version >1.61
%
%uses the XMLparser toolbox
%http://www.artefact.tk/software/matlab/xml/
%
%input:
%       xml_filename:   xml filename to read
%
%output:
%
%   session_info:   structure storing the general information
%                   about the experimental session.
%                   the structure contains the following fields:
%                       abstract: the abstract name
%                       protocol_code: the protocol code
%                       date: the date and hour of abstract creation
%                       place: the place where the session was conducted
%                       comments: general comments
%   sbj_info:       structure storing the patient information
%                   the structure contains the following fields:
%                       id: patient unique identifier. ex: '24'
%                       family_name: ex: 'Uccelli'
%                       first_name: ex: 'Adriana'
%                       sex: 'F' or 'M'
%                       birth_date: ex: '1982-10-19 00:00:00'
%                       weight: ex: '50'
%                       height: ex: '168'
%                       registration_date: ex: '2006-11-10 00:00:00'
%                       pathology: 'none'
%                        comments: 'none'
%
%   board_info      structure storing the information
%                   about the settings of the acquisition board
%                   the structure contains the following fields:
%                       fsamp:  sampling frequency (in Hz)
%                       ad_bits: number of bits of A/D converter
%
%   setup_info: structure storing the information
%               about the setup used to acquire the signals
%               the structure contains the following fields:
%                  nchs: number of acquired channels. ex: 128
%                  ad_bits: number of bits of A/D converter
%                  narrays: number of arrays used in the setup
%                  array: vector with the characteristics of each array
%                         each element of this vector is a structure
%                         with the following fields:
%                            array_first_ch: first channel of the
%                               amplifier the array is connected to.
%                            muscle_code: code of the muscle where
%                               the array is placed. ex: 'UT'
%                            muscle_name: name of the muscle where
%                               the array is placed. ex: 'Upper trapezius'
%                            side: body side where the array is
%                               placed ('L', 'R' or '-')
%                            array: description of the array. ex:
%                               '12 el. Grid row - 8 mm IED'
%                            nchannels: number of channels used for
%                               the array
%
%       sig_info:       cell  array. One cell for each signal recorded
%                       during the experimental session {sig}
%                       Each cell contains a structure
%                       The following fields are present:
%
%                           filename:   signal filename
%                           length:     length of the signal in seconds
%                           gain:       vector with one entry for each array
%                                       containing the gain used to acquire the
%                                       signal
%                           feedback:   structure with the info about the
%                                       force feedback
%                           comments:   comments to the signal
%                           mode:       'mono' for monopolar
%                                       'sd'    for single differential
%author: Marco Gazzoni
%date: 20070219
%last update: 20070601
%               corrected a bug if only one array is used in the setup
%             20071218
%               added information on monopolar or sd detection mode
%
% Copyright (C) 27/10/2006 LISiN Politecnico di Torino (lisin@polito.it)
% All rights reserved

function [session_info sbj_info board_info setup_info sig_info]= load_xml(xml_filename)

outStruct  = xml2struct(xml_filename);
   setup_info= outStruct.root.setup;
    sig_info= outStruct.root.signal;

%obtain the information about the subject
session_info.abstract= outStruct.root.abstract.Text;
session_info.protocol_code= outStruct.root.protocol_code.Text;
session_info.date= outStruct.root.time.Text;
session_info.place= outStruct.root.place.Text;
session_info.comments= outStruct.root.comments.Text;

sbj_info= outStruct.root.patient;
board_info.fsamp= str2num(outStruct.root.board.fsample.Text);
board_info.ad_bits= str2num(outStruct.root.board.ad_bits.Text);

%obtain the number of acquired signals

%obtain the number of acuired signals in the session
try
nsigs= length(outStruct.root.signal);
catch
    keyboard
end
if(nsigs==1)
    signals{1}= outStruct.root.signal;
else
    signals= outStruct.root.signal;
end

%read the setup
%number of sensors:
%narrays= length(s.setup.ordering);
setup_info.nchs= str2num(outStruct.root.board.channels.Text);
%setup_info.ad_bits= str2num(s.board.ad_bits);
narrays=0; 
for i_ch=1:length(outStruct.root.setup.channel)
    if(isfield(outStruct.root.setup.channel{i_ch}, 'side'))
        narrays= narrays+1;
    end
end
setup_info.narrays= narrays;
index_ch= 1;
if(narrays==1)
    %obtain the first channel for the current array
    array_first_ch= str2num(outStruct.root.setup.channel{index_ch}.number.Text);
    setup_info.array(1).array_first_ch= array_first_ch;
    setup_info.array(1).muscle_code= outStruct.root.setup.channel{index_ch}.muscle.code.Text;
    setup_info.array(1).muscle_name= outStruct.root.setup.channel{index_ch}.muscle.name.Text;
    setup_info.array(1).side= outStruct.root.setup.channel{index_ch}.side.Text;
    setup_info.array(1).array= outStruct.root.setup.channel{index_ch}.sensor.name.Text;
    setup_info.array(1).nchannels= str2num(outStruct.root.setup.channel{index_ch}.sensor.channels.Text);
    index_ch= index_ch+setup_info.array.nchannels;
else
    for array=1:narrays
        %obtain the first channel for the current array
        array_first_ch= str2num(outStruct.root.setup.channel{index_ch}.number.Text);
        setup_info.array(array).array_first_ch= array_first_ch;
        setup_info.array(array).muscle_code= outStruct.root.setup.channel{index_ch}.muscle.code.Text;
        setup_info.array(array).muscle_name= outStruct.root.setup.channel{index_ch}.muscle.name.Text;
        setup_info.array(array).side= outStruct.root.setup.channel{index_ch}.side.Text;
        setup_info.array(array).array= outStruct.root.setup.channel{index_ch}.sensor.name.Text;
        setup_info.array(array).nchannels= str2num(outStruct.root.setup.channel{index_ch}.sensor.channels.Text);
        index_ch= index_ch+setup_info.array(array).nchannels;
    end
end

sig_info= cell(1);
s.signal= cell(1);
%cycle on the signals
for sig=1:nsigs
    %load the signal
    sig_info{sig}.filename= signals{sig}.file_name.Text;
    sig_info{sig}.length= str2num(signals{sig}.duration.Text);
    sig_info{sig}.comments= signals{sig}.comments.Text;
%/    sig_info{sig}.feedback=signals{sig}.feedback.Text;
    if(signals{sig}.mode.Text=='0')
        sig_info{sig}.mode= 'mono';
    else
        sig_info{sig}.mode= 'sd';
    end
%     if(s.signal.mode=='0')
%         sig_info.mode= 'mono';
%     else
%         sig_info.mode= 'sd';
%     end
    %obtain the gains used for the different detection systems
    if(narrays==1)
            g= signals{sig}.gain;
            sig_info{sig}.gain(1)= str2num(g.Text);
    else
        for array=1:narrays
            g= signals{sig}.gain{array}.Text;
            sig_info{sig}.gain(array)= str2num(g);
%            sig_info.gain(array)= str2num(g{1});
        end
    end
end




