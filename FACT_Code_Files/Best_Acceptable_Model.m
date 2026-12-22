
clc
clear
close all

load("E:\Compound_Flooding\Data\New_Result\Okha\NSMCFFA_CCF_Okha.mat",'DIC_PR1_average','DIC_QR1_average','DIC_TWL1_average')

load("E:\Compound_Flooding\Data\New_Result_EEMD\Mangalore\EEMD_NSMCFFA_CCF_Mangalore.mat",'DIC_PR1_average','DIC_QR1_average','DIC_TWL1_average')

load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\EEMD_NSMCFFA_CCF_Chennai.mat")


DIC_PR = DIC_PR1_average(:);
n = numel(DIC_PR);
Model = (1:n)';

% 🔥 Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_PR = table(Model, DIC_PR, NumCov, ...
    'VariableNames', {'Model', 'DIC_PR','NumCov'});

if n == 1
    T_PR.Diff = 0;
else
    % Compute ΔDIC
    minDIC = min(T_PR.DIC_PR);
    T_PR.Diff = T_PR.DIC_PR - minDIC;

    % Acceptable models
    T_PR = T_PR(T_PR.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    min_cov = min(T_PR.NumCov);

    % Step 2: simplest models
    simple_models = T_PR(T_PR.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    [~, idx] = min(simple_models.DIC_PR);
    Best_Model_PR = simple_models.Model(idx);

    % Optional sorting
    T_PR = sortrows(T_PR, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (PR) = %d\n', Best_Model_PR);

writetable(T_PR, 'Paradip_Best_model.xlsx', 'Sheet', 'PR');

Best_Covariate_PR = combinations{Best_Model_PR};






DIC_Q = DIC_QR1_average(:);
n = numel(DIC_Q);
Model = (1:n)';

% 🔥 Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_Q = table(Model, DIC_Q, NumCov, ...
    'VariableNames', {'Model', 'DIC_Q','NumCov'});

if n == 1
    T_Q.Diff = 0;
else
    % Compute ΔDIC
    minDIC = min(T_Q.DIC_Q);
    T_Q.Diff = T_Q.DIC_Q - minDIC;

    % Acceptable models
    T_Q = T_Q(T_Q.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: find minimum number of covariates among acceptable models
    min_cov = min(T_Q.NumCov);

    % Step 2: select only those simplest models
    simple_models = T_Q(T_Q.NumCov == min_cov, :);

    % Step 3: among them → choose minimum DIC
    [~, idx] = min(simple_models.DIC_Q);
    Best_Model_QR = simple_models.Model(idx);

    % Optional sorting for display
    T_Q = sortrows(T_Q, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (QR) = %d\n', Best_Model_QR);

writetable(T_Q, 'Paradip_Best_model.xlsx', 'Sheet', 'QR');

Best_Covariate_QR = combinations{Best_Model_QR};




DIC_SL = DIC_TWL1_average(:);
n = numel(DIC_SL);
Model = (1:n)';

%  Automatically compute number of covariates
NumCov = cellfun(@length, combinations(:));

T_SL = table(Model, DIC_SL, NumCov, ...
    'VariableNames', {'Model', 'DIC_SL','NumCov'});

if n == 1
    T_SL.Diff = 0;
else
    % Compute ΔDIC
    minDIC = min(T_SL.DIC_SL);
    T_SL.Diff = T_SL.DIC_SL - minDIC;

    % Acceptable models
    T_SL = T_SL(T_SL.Diff <= 2, :);

    % --- TRUE PARSIMONY RULE ---

    % Step 1: minimum number of covariates
    min_cov = min(T_SL.NumCov);

    % Step 2: simplest models
    simple_models = T_SL(T_SL.NumCov == min_cov, :);

    % Step 3: minimum DIC among simplest
    [~, idx] = min(simple_models.DIC_SL);
    Best_Model_TWL = simple_models.Model(idx);

    % Optional sorting
    T_SL = sortrows(T_SL, {'NumCov','Diff'});
end

fprintf('Best parsimonious model (TWL) = %d\n', Best_Model_TWL);

writetable(T_SL, 'Paradip_Best_model.xlsx', 'Sheet', 'TWL');

Best_Covariate_TWL = combinations{Best_Model_TWL};





























%% ====== Precipitation (P) ======

DIC = DIC_PR1_average(:);     % Ensure column vector
n = numel(DIC);
Model = (1:n)';                % Model numbers
T_P = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_P.Diff = 0;
else
    minDIC = min(T_P.DIC);
    T_P.Diff = T_P.DIC - minDIC;
    T_P = T_P(T_P.Diff <= 2, :);
    T_P = sortrows(T_P, 'Diff');
end

writetable(T_P, 'Okha_Best_model.xlsx', 'Sheet', 'P');


DIC = DIC_PR1_average(:);
n = numel(DIC);
Model = (1:n)';

T_P = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_P.Diff = 0;
else
    minDIC = min(T_P.DIC);
    T_P.Diff = T_P.DIC - minDIC;

    % Acceptable models (ΔDIC ≤ 2)
    T_P = T_P(T_P.Diff <= 2, :);

    % Priority assignment
    priority = 2*ones(height(T_P),1);   % default priority
    priority(T_P.Model >= 1 & T_P.Model <= 6) = 1; %41

    T_P.Priority = priority;

    % Sort by priority first, then Diff
    T_P = sortrows(T_P, {'Priority','Diff'});
end

% Best acceptable model
Best_Model = T_P.Model(1);

fprintf('Best acceptable model = %d\n', Best_Model);

writetable(T_P, 'Okha_Best_model.xlsx', 'Sheet', 'Q');


%% ====== Discharge (Q) ======

DIC = DIC_QR1_average(:);
n = numel(DIC);
Model = (1:n)';
T_Q = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_Q.Diff = 0;
else
    minDIC = min(T_Q.DIC);
    T_Q.Diff = T_Q.DIC - minDIC;
    T_Q = T_Q(T_Q.Diff <= 2, :);
    T_Q = sortrows(T_Q, 'Diff');
end

writetable(T_Q, 'Okha_Best_model.xlsx', 'Sheet', 'Q');

DIC = DIC_QR1_average(:);
n = numel(DIC);
Model = (1:n)';

T_Q = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_Q.Diff = 0;
else
    minDIC = min(T_Q.DIC);
    T_Q.Diff = T_Q.DIC - minDIC;

    % Acceptable models (ΔDIC ≤ 2)
    T_Q = T_Q(T_Q.Diff <= 2, :);

    % Priority assignment
    priority = 2*ones(height(T_Q),1);   % default priority
    priority(T_Q.Model >= 1 & T_Q.Model <= 6) = 1; %41

    T_Q.Priority = priority;

    % Sort by priority first, then Diff
    T_Q = sortrows(T_Q, {'Priority','Diff'});
end

% Best acceptable model
Best_Model = T_Q.Model(1);

fprintf('Best acceptable model = %d\n', Best_Model);

writetable(T_Q, 'Okha_Best_model.xlsx', 'Sheet', 'Q');

%% ====== Total Water Level (SL) ======

DIC = DIC_TWL1_average(:);
n = numel(DIC);
Model = (1:n)';
T_SL = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_SL.Diff = 0;
else
    minDIC = min(T_SL.DIC);
    T_SL.Diff = T_SL.DIC - minDIC;
    T_SL = T_SL(T_SL.Diff <= 2, :);
    T_SL = sortrows(T_SL, 'Diff');
end

writetable(T_SL, 'Okha_Best_model.xlsx', 'Sheet', 'SL');


DIC = DIC_TWL1_average(:);
n = numel(DIC);
Model = (1:n)';

T_SL = table(Model, DIC, 'VariableNames', {'Model', 'DIC'});

if n == 1
    T_SL.Diff = 0;
else
    minDIC = min(T_SL.DIC);
    T_SL.Diff = T_SL.DIC - minDIC;

    % Acceptable models (ΔDIC ≤ 2)
    T_SL = T_SL(T_SL.Diff <= 2, :);

    % Priority assignment
    priority = 2*ones(height(T_SL),1);   % default priority
    priority(T_SL.Model >= 1 & T_SL.Model <= 6) = 1;  %41 for 6 covariate ; 

    T_SL.Priority = priority;

    % Sort by priority first, then Diff
    T_SL = sortrows(T_SL, {'Priority','Diff'});
end

% Best acceptable model
Best_Model = T_SL.Model(1);

fprintf('Best acceptable model = %d\n', Best_Model);

writetable(T_SL, 'Okha_Best_model.xlsx', 'Sheet', 'Q');


