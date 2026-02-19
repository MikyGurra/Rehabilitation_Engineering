% Script to train the Knn model with signals 
% acquired with electrodes in the correct position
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
%    main_training('LSD', 'ext_flex_cycles', 5, 0);

% Output:
%   none%
%
% author: Marco Gazzoni
% date: 20251129
% Last update: 20260127 - Camilla Dona (s338964) and Michele Gurra (s341858)

function main_training(sp_filt, flag_cycles, fcut, f_debug)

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
for i_session = 1:n_sessions
    if( strcmp(session_folders(i_session).name,'.') || strcmp(session_folders(i_session).name,'..'))
        continue
    end

    if(isempty(cell2mat(strfind(in, session_folders(i_session).name))))
        continue
    end

    %obtain xml filename
    session_folder = session_folders(i_session).name;   %folder that contain the nsig signals
    currdir = cd([data_path '\' session_folder]);
    mat_dir = dir('*');
    mat_dir = mat_dir(end);
    mat_filenames= dir([data_path '\' session_folder '\' mat_dir.name '\*.mat']);
    n_sigs= length(mat_filenames);
    cd(currdir);
    
    %Select the indices of the channels to be extracted
    idx_row = 4;
    idx_cols = [1, 5, 9, 13];

    %Initialize the matrices and the classes associated to Training and
    %Test Set
    TRS = [];
    Class_TRS = [];

    %Cycle on the signals (tasks)
    for i_sig= 1:n_sigs
        %Load the information about the cycles and the estimated envelopes
        load([data_path '\' session_folder '\' mat_dir.name '\' mat_filenames(i_sig).name]);
        %Extract movement label
        label = get_movement_label(sig_comment);
        %Extract the selected channels 
        all_env = Cycles_norm_in_time.env;
        env = all_env(idx_row,idx_cols);
        env = permute(cat(3, env{:}),[3, 2, 1]); % channels x samples x repetitions 
        %Normalize the signals to the maximum vpp of the specific task
        vpp = Cycles_norm_in_time.env_vpp;
        env = env./vpp;
        %Extract the two movements which compose the task and rearrange
        %them on the third dimensions (e.g. for wrist_ext_flex: 
        %first_n_repetitions=wrist_ext, last_n_repetions=wrist_flex)
        env1 = env(:,1:550,:);
        env2 = env(:,551:end,:);
        env = cat(3, env1, env2);
        %Initialize the Feat matrix and the Class vector for each task
        Feat = [];
        Class = [];
        disp(['Feature extraction for signal ' mat_filenames(i_sig).name])

        %Iterate on the movement cycles (n_cycs=2*movement cycles after the rearrangement)
        n_cycs = size(env,3);
        for i_cyc = 1:n_cycs
            sigs = env(:,:,i_cyc);
            %Features extraction performed by the feature_extractor
            %function for every movement of every repetition
            feat_vals = feature_extractor(sigs);
            %Add the estimated features to the Feat matrix
            Feat = [Feat, feat_vals];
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

        %Assign the features to the TRS (first 2/3 of the repetitions)
        n_TRS = round((n_cycs/2)*2/3);
        TRS = [TRS,Feat(:,1:n_TRS),Feat(:,n_cycs/2+1:n_TRS+n_cycs/2)];
        Class_TRS = [Class_TRS;Class(1:n_TRS);Class(n_cycs/2+1:n_TRS+n_cycs/2)];
    end

    %Rearrange the TRS as n_inputs x n_features matrices
    TRS = TRS';
    %Standardize (z-score calculation) the TRS
    Mu = mean(TRS);     
    Sigma = std(TRS);    
    res_dir = '..\results\'; %Create results directory
    if ~exist(res_dir, 'dir')
       mkdir(res_dir);
    end
    %Save mean and std of the features in two .mat files
    save([res_dir 'Mu.mat'],'Mu');
    save([res_dir 'Sigma.mat'],'Sigma');
    TRS = (TRS-Mu)./Sigma;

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
    %Convert the classes to categorical variables and rearrange them as the
    %specified order
    Class_TRS = categorical(Class_TRS);
    Class_TRS = reordercats(Class_TRS, custom_order);
    %Shuffle randomly the inputs (rows) of the TRS and TS
    idx_TRS = randperm(size(TRS,1)); 
    TRS = TRS(idx_TRS, :); 
    Class_TRS = Class_TRS(idx_TRS);  

    %Train the KNN model
    disp(['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%'])
    disp(['kNN training:'])
    %Define the distances-neighbors combination to try and 
    %initialize an accuracy matrix for all the combinations   
    dist = {'euclidean','cityblock','cosine'};
    k = [8:14]; 
    bal_acc = zeros(length(dist), length(k)); 
    %Perform the cross validation using a K-Fold with K subgroups (K=5)
    c = cvpartition(Class_TRS, 'KFold', 5);
    for i_dist = 1:length(dist) 
        for i_length = 1:length(k)
            %Define the KNN model to be validated
            CVMdl = fitcknn(TRS, Class_TRS, ...
                'CVPartition', c, ... 
                'NumNeighbors', k(i_length), ...
                'Distance', dist{i_dist}, ...
                'Standardize', false); 
            preds_cv = kfoldPredict(CVMdl);
            CM_temp = confusionmat(Class_TRS, preds_cv);
            per_class_acc = diag(CM_temp) ./ sum(CM_temp, 2);
            bal_acc(i_dist, i_length) = mean(per_class_acc, 'omitnan');
        end 
    end 
    %Uncomment to check all the accuracies of the
    %distances-neighbors combination
    % disp('Balanced accuracies of all distances-neighbors combination')
    % disp(bal_acc) 
    %Select the best KNN model 
    [max_acc, idx_linear] = max(bal_acc(:));
    [best_dist_idx, best_k_idx] = ind2sub(size(bal_acc), idx_linear);
    k_best = k(best_k_idx);
    dist_best = dist{best_dist_idx};
    disp(['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%'])
    fprintf('Best kNN parameters: k=%d, Distance=%s, Balanced Accuracy=%.4f\n', k_best, dist_best, max_acc);
    %Train the best KNN
    knnModel = fitcknn(TRS, Class_TRS, ...
                'NumNeighbors', k_best, ...
                'Distance', dist_best, ...
                'Standardize', false);
    save([res_dir 'KNN_Model.mat'],'knnModel'); %Save kNN Model in the results directory

    %Compute the predicted classes of the TRS to verify the presence of overfitting
    Pred_TRS = predict(knnModel, TRS);
    %Compute confusion matrices and metrics for the TRS
    CM_TRS = confusionmat(Class_TRS, Pred_TRS);
    accuracy_TRS = sum(diag(CM_TRS))/sum(CM_TRS(:));
    perClassAccuracy_TRS = diag(CM_TRS)./sum(CM_TRS, 2);
    balancedAccuracy_TRS = mean(perClassAccuracy_TRS);
    disp(['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%'])
    %fprintf('TRS Accuracy: %.4f\n',accuracy_TRS);
    fprintf('TRS Balanced Accuracy: %.4f\n',balancedAccuracy_TRS);
    class_TRS = categories(Class_TRS);
    T_TRS = table(class_TRS, perClassAccuracy_TRS);
    disp(T_TRS)
    % Plot TRS confusion matrix
    %figure
    %cc_trs = confusionchart(Class_TRS, Pred_TRS);
    %cc_trs.Title = 'Training Set Confusion Matrix';
    %sortClasses(cc_trs, custom_order);

end

end


