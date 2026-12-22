clc;
clear;
close all;

%% ==============================================================
% Load results
%% ==============================================================

load("E:\Compound_Flooding\Data\New_Result_EEMD\Paradip\EEMD_NSMCFFA_CCF_Paradip.mat");


%% ==============================================================
% C-vine structure
%
% theta12  = QR - PR
% theta23  = PR - TWL
% theta132 = QR - TWL | PR
%% ==============================================================

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank','frank';
          'frank',0};


%% ==============================================================
% Dimensions
%% ==============================================================

nSamples = size(teta_PR_QR,1);
nYears   = size(teta_PR_QR,2);

fprintf('\n');
fprintf('==============================================\n');
fprintf('TRIVARIATE BAYESIAN C-VINE POSTERIOR\n');
fprintf('==============================================\n');

fprintf('Posterior samples = %d\n',nSamples);
fprintf('Number of years   = %d\n',nYears);


%% ==============================================================
% Existing bivariate posterior parameters
%
% theta12 = QR - PR
% theta23 = PR - TWL
%% ==============================================================

NS_theta12_post = teta_PR_QR;

NS_theta23_post = teta_PR_TWL;


%% ==============================================================
% CDF values
%
% These are 45 x 1
%
% U1 = QR
% U2 = PR
% U3 = TWL
%% ==============================================================

U1 = CDF_QR(:);

U2 = CDF_PR(:);

U3 = CDF_TWL(:);


%% ==============================================================
% Check dimensions
%% ==============================================================

fprintf('\n========== DIMENSION CHECK ==========\n');

fprintf('U1 (QR)  : %d x %d\n',size(U1,1),size(U1,2));

fprintf('U2 (PR)  : %d x %d\n',size(U2,1),size(U2,2));

fprintf('U3 (TWL) : %d x %d\n',size(U3,1),size(U3,2));

fprintf('\n');

fprintf('theta12 posterior : %d x %d\n',...
    size(NS_theta12_post,1),...
    size(NS_theta12_post,2));

fprintf('theta23 posterior : %d x %d\n',...
    size(NS_theta23_post,1),...
    size(NS_theta23_post,2));


%% ==============================================================
% Allocate conditional copula posterior
%
% theta132 = QR - TWL | PR
%% ==============================================================

NS_theta132_post = NaN(nSamples,nYears);


%% ==============================================================
% Rolling window
%
% Same approach as the earlier trivariate analysis.
%% ==============================================================

window = 20;


%% ==============================================================
% Calculate conditional pseudo-observations
%
% For every posterior sample and year:
%
% QR | PR
% TWL | PR
%
% theta12 = QR-PR
% theta23 = PR-TWL
%% ==============================================================

fprintf('\n');
fprintf('Calculating conditional pseudo-observations...\n');


% --------------------------------------------------------------
% These matrices are:
%
% NS_U1_given_2 = QR | PR
% NS_U3_given_2 = TWL | PR
%
% dimensions:
%
% 25005 x 45
% --------------------------------------------------------------

NS_U1_given_2 = NaN(nSamples,nYears);

NS_U3_given_2 = NaN(nSamples,nYears);


%% ==============================================================
% h-function calculation
%% ==============================================================

for j = 1:nSamples

    if mod(j,1000)==0
        fprintf('h-function sample %d of %d\n',...
            j,nSamples);
    end

    for i = 1:nYears

        %% ------------------------------------------------------
        % QR - PR
        %
        % theta12
        %% ------------------------------------------------------

        theta12 = NS_theta12_post(j,i);

        NS_U1_given_2(j,i) = ...
            hfunc(...
                U1(i),...
                U2(i),...
                'Frank',...
                theta12);


        %% ------------------------------------------------------
        % TWL - PR
        %
        % theta23 = PR - TWL
        %
        % For conditional distribution of TWL given PR,
        % use the corresponding bivariate pair.
        %
        %% ------------------------------------------------------

        theta23 = NS_theta23_post(j,i);

        NS_U3_given_2(j,i) = ...
            hfunc(...
                U3(i),...
                U2(i),...
                'Frank',...
                theta23);

    end

end


%% ==============================================================
% Limit numerical values
%% ==============================================================

NS_U1_given_2 = max(...
    min(NS_U1_given_2,1-eps),...
    eps);

NS_U3_given_2 = max(...
    min(NS_U3_given_2,1-eps),...
    eps);


%% ==============================================================
% Estimate theta132
%
% theta132 = QR - TWL | PR
%
% Using rolling window
%% ==============================================================

fprintf('\n');
fprintf('Estimating theta132...\n');

for i = 1:nYears

    fprintf('Year %d of %d\n',i,nYears);


    %% ----------------------------------------------------------
    % Rolling window indices
    %% ----------------------------------------------------------

    startIdx = max(1,i-window+1);

    endIdx = i;


    %% ----------------------------------------------------------
    % For each posterior sample
    %% ----------------------------------------------------------

    for j = 1:nSamples

        data = [...
            NS_U1_given_2(j,startIdx:endIdx)',...
            NS_U3_given_2(j,startIdx:endIdx)'];


        %% ------------------------------------------------------
        % Check minimum number of observations
        %% ------------------------------------------------------

        if size(data,1) < 5

            NS_theta132_post(j,i) = NaN;

            continue;

        end


        %% ------------------------------------------------------
        % Frank copula parameter estimation
        %% ------------------------------------------------------

        try

            [~,theta132,~,~] = ...
                copulaselect(...
                    data,...
                    'Frank');


            NS_theta132_post(j,i) = theta132;

        catch

            NS_theta132_post(j,i) = NaN;

        end

    end

end


%% ==============================================================
% Posterior diagnostics
%% ==============================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('FINAL POSTERIOR DIMENSIONS\n');
fprintf('==============================================\n');

fprintf('theta12  : %d x %d\n',...
    size(NS_theta12_post,1),...
    size(NS_theta12_post,2));

fprintf('theta23  : %d x %d\n',...
    size(NS_theta23_post,1),...
    size(NS_theta23_post,2));

fprintf('theta132 : %d x %d\n',...
    size(NS_theta132_post,1),...
    size(NS_theta132_post,2));


%% ==============================================================
% Posterior summaries
%% ==============================================================

Median_theta12 = ...
    median(NS_theta12_post,1,'omitnan');

Lower_theta12 = ...
    prctile(NS_theta12_post,5,1);

Upper_theta12 = ...
    prctile(NS_theta12_post,95,1);


Median_theta23 = ...
    median(NS_theta23_post,1,'omitnan');

Lower_theta23 = ...
    prctile(NS_theta23_post,5,1);

Upper_theta23 = ...
    prctile(NS_theta23_post,95,1);


Median_theta132 = ...
    median(NS_theta132_post,1,'omitnan');

Lower_theta132 = ...
    prctile(NS_theta132_post,5,1);

Upper_theta132 = ...
    prctile(NS_theta132_post,95,1);


%% ==============================================================
% Save posterior
%% ==============================================================

StationName = 'Paradip';

folder = ...
    'E:\Compound_Flooding\Data\New_Result_EEMD\Paradip';

outfile = fullfile(...
    folder,...
    sprintf('%s_Trivariate_Vine_Posterior.mat',...
    StationName));


save(outfile,...
    'NS_theta12_post',...
    'NS_theta23_post',...
    'NS_theta132_post',...
    'NS_U1_given_2',...
    'NS_U3_given_2',...
    'Median_theta12',...
    'Lower_theta12',...
    'Upper_theta12',...
    'Median_theta23',...
    'Lower_theta23',...
    'Upper_theta23',...
    'Median_theta132',...
    'Lower_theta132',...
    'Upper_theta132',...
    'A',...
    'family',...
    '-v7.3');


fprintf('\n');
fprintf('==============================================\n');
fprintf('TRIVARIATE POSTERIOR SAVED\n');
fprintf('==============================================\n');

fprintf('%s\n',outfile);



