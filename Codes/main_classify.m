% Script to test the Knn performances with signals
% acquired with non shifted and shifted electrodes
% Input:
%    sp_filt: specify the spatial filter
%               MONO:   monopolar
%               LSD:    longitudinal spatial filter
%               TSD:    transversal spatial filter
%               LP:     laplacian
%   flag_cycles: specify the extraction of specific cycles
%               ext_flex_cycles: extract flexo-extension cycle
%    f_cut:  cutoff frequency for envelope estimation
%    f_debug: flag that enable begug mode
%
% Example
%    main_classify('LSD', 'ext_flex_cycles', 5, 0);

% Output:
%   none%
%
% author: Marco Gazzoni
% date: 20251129
% Last update: 20260127 - Camilla Dona (s338964) and Michele Gurra (s341858)

function main_classify(sp_filt, flag_cycles, fcut, f_debug)

close all

global util_path
global result_path

% Generates random results with the same seed
rng(1);

%Specify the path for the protocol
currdir = cd('.\input\');
define_params
load params
cd(currdir);

currdir = cd([signal_path '\' emg_path]);
%specify the session
%obtain the sessions in the pilot
session_folders = dir();
cd(currdir);

n_sessions = length(session_folders);

currdir = cd('.\utilities\uipickfiles');
in = uipickfiles('FilterSpec', [signal_path '\' emg_path '\']);
cd(currdir)


%Cycle on the sessions
for i_session =1:n_sessions
    if( strcmp(session_folders(i_session).name,'.') || strcmp(session_folders(i_session).name,'..'))
        continue
    end

    if(isempty(cell2mat(strfind(in, session_folders(i_session).name))))
        continue
    end

    %obtain xml filename
    session_folder= session_folders(i_session).name;   %folder that contain the nsig signals
    currdir= cd([data_path '\' session_folder]);
    mat_dir= dir('*');
    mat_dir= mat_dir(end);
    mat_filenames= dir([data_path '\' session_folder '\' mat_dir.name '\*.mat']);
    n_sigs= length(mat_filenames);
    cd(currdir);

    %Select the indices of the channels to be extracted
    idx_row = 4;
    idx_cols = [1, 5, 9, 13];
    idx_row_shifted = 4;
    idx_cols_shifted = [1, 7, 11, 14];

    %Initialize the matrices and the classes associated to the Test Set in
    %standard conditions and in shifted conditions
    TS = [];
    TS_shifted = [];
    Class_TS = [];

    %Cycle on the signals (tasks)
    for i_sig= 1:n_sigs
        %Load the information about the cycles and the estimated envelopes
        load([data_path '\' session_folder '\' mat_dir.name '\' mat_filenames(i_sig).name]);
        %Extract movement label
        label = get_movement_label(sig_comment);
        %Extract the selected channels 
        all_env = Cycles_norm_in_time.env;
        env = all_env(idx_row,idx_cols);
        env_shifted = all_env(idx_row_shifted,idx_cols_shifted);
        env = permute(cat(3, env{:}),[3, 2, 1]); % channels x samples x repetitions 
        env_shifted = permute(cat(3, env_shifted{:}),[3, 2, 1]); % channels x samples x repetitions 
        %Normalize the signals to the maximum vpp of the specific task
        vpp = Cycles_norm_in_time.env_vpp;
        env = env./vpp;
        env_shifted = env_shifted./vpp;
        %Extract the two movements which compose the task and rearrange
        %them on the third dimensions (e.g. for wrist_ext_flex: 
        %first_n_repetitions=wrist_ext, last_n_repetions=wrist_flex)
        env1 = env(:,1:550,:);
        env2 = env(:,551:end,:);
        env = cat(3, env1, env2);
        env1_shifted = env_shifted(:,1:550,:);
        env2_shifted = env_shifted(:,551:end,:);
        env_shifted = cat(3, env1_shifted, env2_shifted);
        %Initialize the Feat matrix for the two cases (shifted and non shifted electrodes)
        %and the Class vector for each task
        Feat = [];
        Feat_shifted = [];
        Class = [];
        disp(['Feature extraction for signal ' mat_filenames(i_sig).name])

        %Iterate on the movement cycles (n_cycs=2*movement cycles after the rearrangement)
        n_cycs = size(env,3);
        for i_cyc = 1:n_cycs
            sigs = env(:,:,i_cyc);
            sigs_shifted = env_shifted(:,:,i_cyc);
            %Features extraction performed by the feature_extractor
            %function for every movement of every repetition
            feat_vals = feature_extractor(sigs);
            feat_vals_shifted = feature_extractor(sigs_shifted);
            %Add the estimated features to the Feat matrices
            Feat = [Feat, feat_vals];
            Feat_shifted = [Feat_shifted, feat_vals_shifted];
            %Extract the class associated to the feature vector 
            %starting from the extracted label
            if contains(label,'abd_add')
                parts = strsplit(label, '_');
                if i_cyc<=n_cycs/2
                    class = strjoin([parts(1:2), {'abd'}], '_');
                else
                    class = strjoin([parts(1:2), {'add'}], '_');
                end
            elseif contains(label,'flex_ext')
                parts = strsplit(label, '_');
                if i_cyc<=n_cycs/2
                    class = strjoin([parts(1:2), {'ext'}], '_');
                else
                    class = strjoin([parts(1:2), {'flex'}], '_');
                end
            end
            %Add the class of the movement to the Class matrix
            Class = [Class; {class}];

        end
        
        %Assign the features to the TS (last 2/3 of the repetitions)
        n_TRS = round((n_cycs/2)*2/3);
        TS = [TS,Feat(:,n_TRS+1:n_cycs/2),Feat(:,n_TRS+n_cycs/2+1:end)];
        TS_shifted = [TS_shifted,Feat_shifted(:,n_TRS+1:n_cycs/2),Feat_shifted(:,n_TRS+n_cycs/2+1:end)];
        Class_TS = [Class_TS;Class(n_TRS+1:n_cycs/2);Class(n_TRS+n_cycs/2+1:end)];

    end

    %Specifiy the path for the results
    res_dir = '..\results\';
    %Load the mean and std values of the TRS to apply standardization
    load([res_dir 'Mu.mat']);
    load([res_dir 'Sigma.mat']);
    %Rearrange the Test Sets as n_inputs x n_features matrices
    TS = TS';
    TS = (TS-Mu)./Sigma;
    TS_shifted = TS_shifted';
    TS_shifted = (TS_shifted-Mu)./Sigma;

    %Specify the order of the movements for the confusion matrices
    custom_order = { ...
    'metacarpus_wrist_ext', ...
    'metacarpus_wrist_flex', ...
    'metacarpus_wrist_abd', ...
    'metacarpus_wrist_add', ...
    'index_PROX_ext', 'index_PROX_flex', ...
    'middle_PROX_ext', 'middle_PROX_flex', ...
    'ring_PROX_ext', 'ring_PROX_flex', ...
    'little_PROX_ext', 'little_PROX_flex' ...
    };
    %Convert to categorical variables the classes and rearrange them as the
    %specified order
    Class_TS = categorical(Class_TS);
    Class_TS = reordercats(Class_TS, custom_order);
    %Shuffle randomly the inputs (rows) of the Test Sets
    idx_TS = randperm(size(TS,1)); 
    TS = TS(idx_TS, :); 
    TS_shifted = TS_shifted(idx_TS, :);
    Class_TS = Class_TS(idx_TS);

    %Load the trained KNN model
    load([res_dir 'KNN_Model.mat']);
    %Predict the predicted classes of the Test Sets
    Pred_TS = predict(knnModel, TS);
    Pred_TS_shifted = predict(knnModel, TS_shifted);
    %Compute confusion matrices and metrics for non shifted electrodes TS
    CM_TS = confusionmat(Class_TS, Pred_TS);
    accuracy_TS = sum(diag(CM_TS))/sum(CM_TS(:));
    perClassAccuracy_TS = diag(CM_TS)./sum(CM_TS, 2);
    balancedAccuracy_TS = mean(perClassAccuracy_TS);
    disp(['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%'])
    %fprintf('TS Accuracy: %.4f\n',accuracy_TS);
    fprintf('TS Balanced Accuracy: %.4f\n',balancedAccuracy_TS);
    class_TS = categories(Class_TS); 
    T_TS = table(class_TS, perClassAccuracy_TS);
    disp(T_TS)
    %Compute confusion matrices and metrics for shifted electrodes TS
    CM_TS_shifted = confusionmat(Class_TS, Pred_TS_shifted);
    accuracy_TS_shifted = sum(diag(CM_TS_shifted))/sum(CM_TS_shifted(:));
    perClassAccuracy_TS_shifted = diag(CM_TS_shifted)./sum(CM_TS_shifted, 2);
    balancedAccuracy_TS_shifted = mean(perClassAccuracy_TS_shifted);
    disp(['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%'])
    %fprintf('Shifted Electrodes TS Accuracy: %.4f\n',accuracy_TS_shifted);
    fprintf('Shifted Electrodes TS Balanced Accuracy: %.4f\n',balancedAccuracy_TS_shifted);
    class_TS = categories(Class_TS); 
    T_TS_shifted = table(class_TS, perClassAccuracy_TS_shifted);
    disp(T_TS_shifted)
    % Plot non shifted electrodes TS confusion matrix
    %figure
    %cc_ts = confusionchart(Class_TS, Pred_TS);
    %cc_ts.Title = 'Test Set Confusion Matrix';
    %sortClasses(cc_ts, custom_order); 
    %Plot shifted electrodes TS confusion matrix
    %figure
    %cc_ts = confusionchart(Class_TS, Pred_TS_shifted);
    %cc_ts.Title = 'Shifted Test Set Confusion Matrix';
    %sortClasses(cc_ts, custom_order); 

end

end


