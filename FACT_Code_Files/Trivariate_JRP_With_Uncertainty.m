%% ============================================================
%  BAYESIAN TRIVARIATE JOINT RETURN PERIOD
%  PR - QR - TWL : Okha
%
%  C-vine structure:
%       QR --- PR --- TWL
%              |
%       QR-TWL | PR
%
%  OR and AND joint return periods
%  ============================================================

clc;
clear;
close all;

%% ------------------------------------------------------------
% 1. Load data and posterior samples
% ------------------------------------------------------------

load("E:\Compound_Flooding\Data\New_Result_EEMD\Okha\EEMD_NSMCFFA_CCF_Okha.mat");

load("E:\Compound_Flooding\Data\New_Result_EEMD\Okha\Okha_Trivariate_Vine_Posterior.mat");


%% ------------------------------------------------------------
% 2. Return periods
% ------------------------------------------------------------

T = [2 5 10 25 50 100];


%% ------------------------------------------------------------
% 3. Select year/location
% ------------------------------------------------------------

% X is the covariate/year index used for the marginal
% distributions.

X = ceil(prctile(Time,95));

fprintf('\nSelected X = %d\n', X);


%% ------------------------------------------------------------
% 4. C-vine structure
% ------------------------------------------------------------

% Variable order:
%
% 1 = QR
% 2 = PR
% 3 = TWL
%
% PR is the central variable.
%
% Pair copulas:
%   QR - PR
%   PR - TWL
%   QR - TWL | PR

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank','frank';
          'frank',0};


%% ============================================================
% 5. NON-STATIONARY TRIVARIATE JRP
% ============================================================

fprintf('\n==============================================\n');
fprintf(' NON-STATIONARY TRIVARIATE JRP\n');
fprintf('==============================================\n');


%% ------------------------------------------------------------
% 5.1 OR JRP
% ------------------------------------------------------------

fprintf('\nCalculating NS OR JRP...\n');

[Median_OR_NS_PR_QR_TWL, ...
 Lower_OR_NS_PR_QR_TWL, ...
 Upper_OR_NS_PR_QR_TWL] = ...
     computeBayesianTrivariateRP_Updated( ...
        T, ...
        NS_theta12_post, ...
        NS_theta23_post, ...
        NS_theta132_post, ...
        best_fit_PR, params_PR, ...
        best_fit_QR, params_QR, ...
        best_fit_TWL, params_TWL, ...
        X, ...
        'Frank', ...
        'OR', ...
        A, ...
        family);


%% ------------------------------------------------------------
% 5.2 AND JRP
% ------------------------------------------------------------

fprintf('\nCalculating NS AND JRP...\n');

[Median_AND_NS_PR_QR_TWL, ...
 Lower_AND_NS_PR_QR_TWL, ...
 Upper_AND_NS_PR_QR_TWL] = ...
     computeBayesianTrivariateRP_Updated( ...
        T, ...
        NS_theta12_post, ...
        NS_theta23_post, ...
        NS_theta132_post, ...
        best_fit_PR, params_PR, ...
        best_fit_QR, params_QR, ...
        best_fit_TWL, params_TWL, ...
        X, ...
        'Frank', ...
        'AND', ...
        A, ...
        family);


%% ============================================================
% 6. STATIONARY TRIVARIATE JRP
% ============================================================

fprintf('\n==============================================\n');
fprintf(' STATIONARY TRIVARIATE JRP\n');
fprintf('==============================================\n');


%% ------------------------------------------------------------
% 6.1 OR JRP
% ------------------------------------------------------------

fprintf('\nCalculating ST OR JRP...\n');

[Median_OR_ST_PR_QR_TWL, ...
 Lower_OR_ST_PR_QR_TWL, ...
 Upper_OR_ST_PR_QR_TWL] = ...
     computeBayesianTrivariateRP_Updated( ...
        T, ...
        ST_theta12_post, ...
        ST_theta23_post, ...
        ST_theta132_post, ...
        best_fit_PR, params_PR, ...
        best_fit_QR, params_QR, ...
        best_fit_TWL, params_TWL, ...
        X, ...
        'Frank', ...
        'OR', ...
        A, ...
        family);


%% ------------------------------------------------------------
% 6.2 AND JRP
% ------------------------------------------------------------

fprintf('\nCalculating ST AND JRP...\n');

[Median_AND_ST_PR_QR_TWL, ...
 Lower_AND_ST_PR_QR_TWL, ...
 Upper_AND_ST_PR_QR_TWL] = ...
     computeBayesianTrivariateRP_Updated( ...
        T, ...
        ST_theta12_post, ...
        ST_theta23_post, ...
        ST_theta132_post, ...
        best_fit_PR, params_PR, ...
        best_fit_QR, params_QR, ...
        best_fit_TWL, params_TWL, ...
        X, ...
        'Frank', ...
        'AND', ...
        A, ...
        family);


%% ============================================================
% 7. Display results
% ============================================================

fprintf('\n==============================================\n');
fprintf(' RESULTS\n');
fprintf('==============================================\n');


%% ------------------------------------------------------------
% Example: Median NS OR JRP
% ------------------------------------------------------------

disp('Median NS OR JRP:');
disp(Median_OR_NS_PR_QR_TWL);


%% ------------------------------------------------------------
% Example: Median NS AND JRP
% ------------------------------------------------------------

disp('Median NS AND JRP:');
disp(Median_AND_NS_PR_QR_TWL);


%% ------------------------------------------------------------
% Example: Median ST OR JRP
% ------------------------------------------------------------

disp('Median ST OR JRP:');
disp(Median_OR_ST_PR_QR_TWL);


%% ------------------------------------------------------------
% Example: Median ST AND JRP
% ------------------------------------------------------------

disp('Median ST AND JRP:');
disp(Median_AND_ST_PR_QR_TWL);


%% ============================================================
% 8. Save MATLAB results
% ============================================================

save('Okha_Trivariate_JRP_Results.mat', ...
    'T', 'X', ...
    'Median_OR_NS_PR_QR_TWL', ...
    'Lower_OR_NS_PR_QR_TWL', ...
    'Upper_OR_NS_PR_QR_TWL', ...
    'Median_AND_NS_PR_QR_TWL', ...
    'Lower_AND_NS_PR_QR_TWL', ...
    'Upper_AND_NS_PR_QR_TWL', ...
    'Median_OR_ST_PR_QR_TWL', ...
    'Lower_OR_ST_PR_QR_TWL', ...
    'Upper_OR_ST_PR_QR_TWL', ...
    'Median_AND_ST_PR_QR_TWL', ...
    'Lower_AND_ST_PR_QR_TWL', ...
    'Upper_AND_ST_PR_QR_TWL');

fprintf('\nMAT-file saved successfully.\n');


%% ============================================================
% 9. Save median results to Excel
% ============================================================

outputFile = 'Okha_Trivariate_JRP_Results.xlsx';

%% ------------------------------------------------------------
% NS - OR
% ------------------------------------------------------------

writematrix(Median_OR_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_OR_Median');

writematrix(Lower_OR_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_OR_Lower');

writematrix(Upper_OR_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_OR_Upper');


%% ------------------------------------------------------------
% NS - AND
% ------------------------------------------------------------

writematrix(Median_AND_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_AND_Median');

writematrix(Lower_AND_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_AND_Lower');

writematrix(Upper_AND_NS_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'NS_AND_Upper');


%% ------------------------------------------------------------
% ST - OR
% ------------------------------------------------------------

writematrix(Median_OR_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_OR_Median');

writematrix(Lower_OR_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_OR_Lower');

writematrix(Upper_OR_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_OR_Upper');


%% ------------------------------------------------------------
% ST - AND
% ------------------------------------------------------------

writematrix(Median_AND_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_AND_Median');

writematrix(Lower_AND_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_AND_Lower');

writematrix(Upper_AND_ST_PR_QR_TWL, ...
    outputFile, ...
    'Sheet', 'ST_AND_Upper');


fprintf('\nExcel file saved as:\n%s\n', outputFile);


%% ============================================================
% 10. Display one example
% ============================================================

fprintf('\n==============================================\n');
fprintf(' NS OR: 100-year marginal levels\n');
fprintf('==============================================\n');

disp('Rows    = Years');
disp('Columns = PR-QR-TWL return-period combinations');

disp(Median_OR_NS_PR_QR_TWL);

