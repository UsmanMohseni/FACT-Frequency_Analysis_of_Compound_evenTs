clc;
clear all;
close all;

load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\EEMD_NSMCFFA_CCF_Chennai.mat")
load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\Chennai_Trivariate_Vine_Posterior.mat")

%% ============================================================
% Bayesian Trivariate Joint Return Period
%
% PR - QR - TWL
%
% Return periods:
% 2, 5, 10, 25, 50, 100 years
%
% C-vine:
%
% PR - QR
% QR - TWL
% PR - TWL | QR
%% ============================================================


%% ============================================================
% Return periods
%% ============================================================

T = [2 5 10 25 50 100];
X = ceil(prctile(Time,95));

%% ============================================================
% Evaluation point for nonstationary parameters
%% ============================================================

X = ceil(prctile(Time,95));


%% ============================================================
% C-vine structure
%% ============================================================

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank','frank';
          'frank',0};


%% ============================================================
% =============================================================
% NONSTATIONARY
% =============================================================
%% ============================================================


%% ============================================================
% OR
%% ============================================================

[Median_OR_NS_PR_QR_TWL, Lower_OR_NS_PR_QR_TWL, ...
    Upper_OR_NS_PR_QR_TWL, Posterior_OR_NS_PR_QR_TWL] = ...
    computeBayesianTrivariateRP_NEW_1( ...
    T, ...
    NS_theta12_post, ...
    NS_theta23_post, ...
    NS_theta132_post, ...
    best_fit_PR, ...
    params_PR, ...
    best_fit_QR, ...
    params_QR, ...
    best_fit_TWL, ...
    params_TWL, ...
    X, ...
    'Frank', ...
    'OR', ...
    A, ...
    family);


%% ============================================================
% AND
%% ============================================================

[Median_AND_NS_PR_QR_TWL, Lower_AND_NS_PR_QR_TWL, ...
    Upper_AND_NS_PR_QR_TWL, Posterior_AND_NS_PR_QR_TWL] = ...
    computeBayesianTrivariateRP( ...
    T, ...
    NS_theta12_post, ...
    NS_theta23_post, ...
    NS_theta132_post, ...
    best_fit_PR, ...
    params_PR, ...
    best_fit_QR, ...
    params_QR, ...
    best_fit_TWL, ...
    params_TWL, ...
    X, ...
    'Frank', ...
    'AND', ...
    A, ...
    family);


%% ============================================================
% STATIONARY



[Median_OR_ST_PR_QR_TWL,...
 Lower_OR_ST_PR_QR_TWL,...
 Upper_OR_ST_PR_QR_TWL,...
 Posterior_OR_ST_PR_QR_TWL] = ...
computeBayesianTrivariateRP(...
    T,...
    ST_theta12_post,...
    ST_theta23_post,...
    ST_theta132_post,...
    best_fit_PR,...
    sta_params_PR,...
    best_fit_QR,...
    sta_params_QR,...
    best_fit_TWL,...
    sta_params_TWL,...
    X,...
    'Frank',...
    'OR',...
    A,...
    family);


%% ============================================================
% AND
%% ============================================================

[Median_AND_ST_PR_QR_TWL,...
 Lower_AND_ST_PR_QR_TWL,...
 Upper_AND_ST_PR_QR_TWL,...
 Posterior_AND_ST_PR_QR_TWL] = ...

computeBayesianTrivariateRP(...
    T,...
    s_theta12,...
    s_theta23,...
    s_theta132,...
    best_fit_PR,...
    sta_params_PR,...
    best_fit_QR,...
    sta_params_QR,...
    best_fit_TWL,...
    sta_params_TWL,...
    X,...
    'Frank',...
    'AND',...
    A,...
    family);




%% ==============================================================
% Save Bayesian Trivariate Joint Return Period Uncertainty
% PR - QR - TWL
%% ==============================================================

StationName = 'Chennai';

folder = 'E:\Compound_Flooding\Data\New_Result_EEMD\Chennai';

outfile = fullfile(...
    folder,...
    sprintf('%s_Trivariate_JRP_Uncertainty.xlsx',StationName));


%% ==============================================================
% Return Periods
%% ==============================================================

T = [2 5 10 25 50 100];

nT = length(T);


%% ==============================================================
% OR - Median
%% ==============================================================

% --------------------------------------------------------------
% OR - Median - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Median_PR%d_ST',T(i));

    Data = squeeze(...
        Median_OR_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% OR - Median - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Median_PR%d_NS',T(i));

    Data = squeeze(...
        Median_OR_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% AND - Median
%% ==============================================================

% --------------------------------------------------------------
% AND - Median - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Median_PR%d_ST',T(i));

    Data = squeeze(...
        Median_AND_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% AND - Median - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Median_PR%d_NS',T(i));

    Data = squeeze(...
        Median_AND_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% OR - Lower 5%
%% ==============================================================

% --------------------------------------------------------------
% OR - Lower - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Lower_PR%d_ST',T(i));

    Data = squeeze(...
        Lower_OR_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% OR - Lower - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Lower_PR%d_NS',T(i));

    Data = squeeze(...
        Lower_OR_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% OR - Upper 95%
%% ==============================================================

% --------------------------------------------------------------
% OR - Upper - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Upper_PR%d_ST',T(i));

    Data = squeeze(...
        Upper_OR_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% OR - Upper - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('OR_Upper_PR%d_NS',T(i));

    Data = squeeze(...
        Upper_OR_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% AND - Lower 5%
%% ==============================================================

% --------------------------------------------------------------
% AND - Lower - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Lower_PR%d_ST',T(i));

    Data = squeeze(...
        Lower_AND_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% AND - Lower - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Lower_PR%d_NS',T(i));

    Data = squeeze(...
        Lower_AND_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% AND - Upper 95%
%% ==============================================================

% --------------------------------------------------------------
% AND - Upper - Stationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Upper_PR%d_ST',T(i));

    Data = squeeze(...
        Upper_AND_ST_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


% --------------------------------------------------------------
% AND - Upper - Nonstationary
% --------------------------------------------------------------

for i = 1:nT

    SheetName = sprintf('AND_Upper_PR%d_NS',T(i));

    Data = squeeze(...
        Upper_AND_NS_PR_QR_TWL(i,:,:));

    writematrix(...
        Data,...
        outfile,...
        'Sheet',SheetName);

end


%% ==============================================================
% Completion message
%% ==============================================================

fprintf('\n====================================================\n');

fprintf('All Trivariate Joint Return Period uncertainty results\n');
fprintf('successfully saved.\n');

fprintf('Station: %s\n',StationName);

fprintf('File:\n%s\n',outfile);

fprintf('====================================================\n');








%%  Updated one

clc;
clear all;
close all;

load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\EEMD_NSMCFFA_CCF_Chennai.mat")
load("E:\Compound_Flooding\Data\New_Result_EEMD\Chennai\Chennai_Trivariate_Vine_Posterior.mat")

%% ============================================================
% Bayesian Trivariate Joint Return Period
%
% PR - QR - TWL
%
% Return periods:
% 2, 5, 10, 25, 50, 100 years
%
% C-vine:
%
% PR - QR
% QR - TWL
% PR - TWL | QR
%% ============================================================


%% ============================================================
% Return periods
%% ============================================================

T = [2 5 10 25 50 100];
X = ceil(prctile(Time,95));

%% ============================================================
% Evaluation point for nonstationary parameters
%% ============================================================

X = ceil(prctile(Time,95));


%% ============================================================
% C-vine structure
%% ============================================================

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank','frank';
          'frank',0};



%% ============================================================
% NONSTATIONARY - OR
%% ============================================================

[Median_NS_OR,...
 Lower_NS_OR,...
 Upper_NS_OR] = computeBayesianTrivariateRP_NEW_1(...
    T,...
    NS_theta12_post,...
    NS_theta23_post,...
    NS_theta132_post,...
    best_fit_QR,...
    params_QR,...
    best_fit_PR,...
    params_PR,...
    best_fit_TWL,...
    params_TWL,...
    X,...
    'Frank',...
    'OR',...
    A,...
    family);


%% ============================================================
% NONSTATIONARY - AND
%% ============================================================

[Median_NS_AND,...
 Lower_NS_AND,...
 Upper_NS_AND] = computeBayesianTrivariateRP_NEW_1(...
    T,...
    NS_theta12_post,...
    NS_theta23_post,...
    NS_theta132_post,...
    best_fit_QR,...
    params_QR,...
    best_fit_PR,...
    params_PR,...
    best_fit_TWL,...
    params_TWL,...
    X,...
    'Frank',...
    'AND',...
    A,...
    family);




%%  STATIONARY - OR


% S_theta12_post  = 25005 x 1
% S_theta23_post  = 25005 x 1
% S_theta132_post = 25005 x 1




[Median_ST_OR, ...
 Lower_ST_OR, ...
 Upper_ST_OR] = computeBayesianTrivariateRP_NEW_1( ...
    T, ...
    S_theta12_post, ...
    S_theta23_post, ...
    S_theta132_post, ...
    best_fit_QR, ...
    sta_params_QR, ...
    best_fit_PR, ...
    sta_params_PR, ...
    best_fit_TWL, ...
    sta_params_TWL, ...
    X, ...
    'Frank', ...
    'OR', ...
    A, ...
    family);


%% STATIONARY - AND


[Median_ST_AND, ...
 Lower_ST_AND, ...
 Upper_ST_AND] = computeBayesianTrivariateRP_NEW_1( ...
    T, ...
    S_theta12_post, ...
    S_theta23_post, ...
    S_theta132_post, ...
    best_fit_QR, ...
    sta_params_QR, ...
    best_fit_PR, ...
    sta_params_PR, ...
    best_fit_TWL, ...
    sta_params_TWL, ...
    X, ...
    'Frank', ...
    'AND', ...
    A, ...
    family);


%% ============================================================
% DISPLAY DIMENSIONS
%% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('TRIVARIATE JRP RESULT DIMENSIONS\n');
fprintf('============================================================\n');

fprintf('NS OR   : ');
disp(size(Median_NS_OR));

fprintf('NS AND  : ');
disp(size(Median_NS_AND));

fprintf('ST OR   : ');
disp(size(Median_ST_OR));

fprintf('ST AND  : ');
disp(size(Median_ST_AND));







