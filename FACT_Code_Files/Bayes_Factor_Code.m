clc
clear
close all


load("E:\Compound_Flooding\Data\New_Result_EEMD\Okha\EEMD_NSMCFFA_CCF_Okha.mat")

burn = bur;   % same burn-in as DEMC

stapara  = sta_para_PR(burn+1:end,:);        % stationary posterior
nonpara  = para_PR(burn+1:end,:);            % nonstationary posterior
DATA_vec = PR;                               % observed DATA
Xcov     = Covariate(:, Best_Covariate_PR);  % selected covariates

% Stationary
logML0_PR = logML_Updated( ...
    sta_para_PR, ...
    Covariate(:,1), ...
    PR, ...
    sta_Model_type1, ...
    best_fit_PR);

% Nonstationary
logML1_PR = logML_Updated( ...
    para_PR, ...
    Covariate(:,Best_Covariate_PR), ...
    PR, ...
    Model_type1, ...
    best_fit_PR);

% Bayes factor (log-safe)
logB12   = logML0_PR - logML1_PR;

B12 = exp(logML0_PR - logML1_PR);

if B12 < 1
    disp('➡ Evidence favors NONSTATIONARY model');
else
    disp('➡ Evidence favors STATIONARY model');
end




burn = bur;   % same burn-in as DEMC

stapara  = sta_para_PR(burn+1:end,:);        % stationary posterior
nonpara  = para_PR(burn+1:end,:);            % nonstationary posterior
DATA_vec = PR;                               % observed PR
Xcov     = Covariate(:, Best_Covariate_PR);  % selected covariates

% Stationary
logML0_PR = logML_Updated( ...
    sta_para_PR, ...
    Covariate(:,1), ...
    PR, ...
    sta_Model_type2, ...
    best_fit_PR);

% Nonstationary
logML1_PR = logML_Updated( ...
    para_PR, ...
    Covariate(:,Best_Covariate_PR), ...
    PR, ...
    Model_type2, ...
    best_fit_PR);

% Bayes factor (log-safe)   
logB12   = logML0_PR - logML1_PR;

B12 = exp(logML0_PR - logML1_PR);

if B12 < 1
    disp('➡ Evidence favors NONSTATIONARY model');
else
    disp('➡ Evidence favors STATIONARY model');
end



burn = bur;   % same burn-in as DEMC

stapara  = sta_para_TWL(burn+1:end,:);        % stationary posterior
nonpara  = para_TWL(burn+1:end,:);            % nonstationary posterior
DATA_vec = TWL;                               % observed TWL
Xcov     = Covariate(:, Best_Covariate_TWL);  % selected covariates

% Stationary
logML0_TWL = logML_Updated( ...
    sta_para_TWL, ...
    Covariate(:,1), ...
    TWL, ...
    sta_Model_type3, ...
    best_fit_TWL);

% Nonstationary
logML1_TWL = logML_Updated( ...
    para_TWL, ...
    Covariate(:,Best_Covariate_TWL), ...
    TWL, ...
    Model_type3, ...
    best_fit_TWL);

% Bayes factor (log-safe)
logB12   = logML0_TWL - logML1_TWL;

B12 = exp(logML0_TWL - logML1_TWL);

if B12 < 1
    disp('➡ Evidence favors NONSTATIONARY model');
else
    disp('➡ Evidence favors STATIONARY model');
end


