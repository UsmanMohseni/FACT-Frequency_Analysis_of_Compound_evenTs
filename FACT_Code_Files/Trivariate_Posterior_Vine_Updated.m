clc;
clear;
close all;

%% ==============================================================
% Load results
%% ==============================================================

StationName = 'Chennai';

folder = ...
    'E:\Compound_Flooding\Data\New_Result_EEMD\Chennai';

load(fullfile(folder,...
    'EEMD_NSMCFFA_CCF_Chennai.mat'));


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
% CDF values
%
% U1 = QR
% U2 = PR
% U3 = TWL
%
% 45 x 1
%% ==============================================================

U1 = CDF_QR(:);
U2 = CDF_PR(:);
U3 = CDF_TWL(:);


%% ==============================================================
% Dimensions
%% ==============================================================

nSamples_NS = size(teta_PR_QR,1);
nYears      = size(teta_PR_QR,2);

fprintf('\n');
fprintf('==============================================\n');
fprintf('TRIVARIATE BAYESIAN C-VINE POSTERIOR\n');
fprintf('==============================================\n');

fprintf('NS posterior samples = %d\n',nSamples_NS);
fprintf('Number of years      = %d\n',nYears);


%% ==============================================================
% ==============================================================
% NONSTATIONARY POSTERIOR
% ==============================================================
%
% theta12  = QR - PR
% theta23  = PR - TWL
% theta132 = QR - TWL | PR
%% ==============================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('NONSTATIONARY C-VINE POSTERIOR\n');
fprintf('==============================================\n');


%% --------------------------------------------------------------
% Existing pairwise posterior
%% --------------------------------------------------------------

NS_theta12_post = teta_PR_QR;

NS_theta23_post = teta_PR_TWL;


%% --------------------------------------------------------------
% Allocate conditional pseudo-observations
%% --------------------------------------------------------------

NS_U1_given_2 = NaN(nSamples_NS,nYears);

NS_U3_given_2 = NaN(nSamples_NS,nYears);


%% ==============================================================
% Calculate conditional pseudo-observations
%% ==============================================================

fprintf('\nCalculating NS conditional pseudo-observations...\n');

for j = 1:nSamples_NS

    if mod(j,1000)==0
        fprintf('NS h-function sample %d of %d\n',...
            j,nSamples_NS);
    end

    for i = 1:nYears

        %% ------------------------------------------------------
        % QR | PR
        %
        % theta12 = QR - PR
        %% ------------------------------------------------------

        theta12 = NS_theta12_post(j,i);

        NS_U1_given_2(j,i) = ...
            hfunc(...
                U1(i),...
                U2(i),...
                'Frank',...
                theta12);


        %% ------------------------------------------------------
        % TWL | PR
        %
        % theta23 = PR - TWL
        %
        % For the conditional distribution of TWL given PR,
        % use the corresponding pair.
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
% Numerical protection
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
% Rolling window
%% ==============================================================

fprintf('\n');
fprintf('Estimating NS theta132...\n');

window = 20;

NS_theta132_post = NaN(nSamples_NS,nYears);


for i = 1:nYears

    fprintf('NS theta132: year %d of %d\n',...
        i,nYears);


    %% ----------------------------------------------------------
    % Rolling window
    %% ----------------------------------------------------------

    startIdx = max(1,i-window+1);

    endIdx = i;


    %% ----------------------------------------------------------
    % Posterior samples
    %% ----------------------------------------------------------

    for j = 1:nSamples_NS

        data = [...
            NS_U1_given_2(j,startIdx:endIdx)',...
            NS_U3_given_2(j,startIdx:endIdx)'];


        %% ------------------------------------------------------
        % Minimum observations
        %% ------------------------------------------------------

        if size(data,1) < 1

            NS_theta132_post(j,i) = NaN;

            continue;

        end


        %% ------------------------------------------------------
        % Fit conditional Frank copula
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
% ==============================================================
% STATIONARY POSTERIOR
% ==============================================================
%
% theta12  = QR - PR
% theta23  = PR - TWL
% theta132 = QR - TWL | PR
%
% Output:
%
% ST_theta12_post  = nSamples x 1
% ST_theta23_post  = nSamples x 1
% ST_theta132_post = nSamples x 1
%% ==============================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('STATIONARY C-VINE POSTERIOR\n');
fprintf('==============================================\n');


%% --------------------------------------------------------------
% Existing stationary pairwise posterior
%% --------------------------------------------------------------

ST_theta12_post = sta_teta_PR_QR;

ST_theta23_post = sta_teta_PR_TWL;


%% ==============================================================
% Number of stationary posterior samples
%% ==============================================================

% nSamples_ST = size(ST_theta12_post,1);

nSamples_ST = size(sta_teta_PR_QR,1);

fprintf('ST posterior samples = %d\n',nSamples_ST);


%% ==============================================================
% Dimension check
%% ==============================================================

if size(ST_theta23_post,1) ~= nSamples_ST

    error(...
        'sta_teta_PR_QR and sta_teta_PR_TWL have different numbers of posterior samples.');

end


%% ==============================================================
% Conditional pseudo-observations
%
% Stationary parameters are constant through time, but each
% posterior sample has a different theta.
%
% Therefore:
%
% ST_U1_given_2 = nSamples x 45
% ST_U3_given_2 = nSamples x 45
%% ==============================================================

ST_U1_given_2 = NaN(nSamples_ST,nYears);

ST_U3_given_2 = NaN(nSamples_ST,nYears);


%% ==============================================================
% Calculate stationary conditional pseudo-observations
%% ==============================================================

fprintf('\nCalculating ST conditional pseudo-observations...\n');

for j = 1:nSamples_ST

    if mod(j,1000)==0
        fprintf('ST h-function sample %d of %d\n',...
            j,nSamples_ST);
    end


    %% ----------------------------------------------------------
    % Posterior parameters
    %% ----------------------------------------------------------

    theta12 = ST_theta12_post(j);

    theta23 = ST_theta23_post(j);


    for i = 1:nYears

        %% ------------------------------------------------------
        % QR | PR
        %% ------------------------------------------------------

        ST_U1_given_2(j,i) = ...
            hfunc(...
                U1(i),...
                U2(i),...
                'Frank',...
                theta12);


        %% ------------------------------------------------------
        % TWL | PR
        %% ------------------------------------------------------

        ST_U3_given_2(j,i) = ...
            hfunc(...
                U3(i),...
                U2(i),...
                'Frank',...
                theta23);

    end

end


%% ==============================================================
% Numerical protection
%% ==============================================================

ST_U1_given_2 = max(...
    min(ST_U1_given_2,1-eps),...
    eps);

ST_U3_given_2 = max(...
    min(ST_U3_given_2,1-eps),...
    eps);


%% ==============================================================
% Estimate stationary theta132
%
% theta132 = QR - TWL | PR
%
% One theta132 posterior value is obtained for each posterior
% sample.
%% ==============================================================

fprintf('\n');
fprintf('Estimating ST theta132...\n');

ST_theta132_post = NaN(nSamples_ST,nYears);


for j = 1:nSamples_ST

    if mod(j,1000)==0
        fprintf('ST theta132: sample %d of %d\n',...
            j,nSamples_ST);
    end


    %% ----------------------------------------------------------
    % Conditional observations for this posterior sample
    %% ----------------------------------------------------------

    data = [...
        ST_U1_given_2(j,:)',...
        ST_U3_given_2(j,:)'];


    %% ----------------------------------------------------------
    % Minimum observations
    %% ----------------------------------------------------------

    if size(data,1) < 5

        ST_theta132_post(j) = NaN;

        continue;

    end


    %% ----------------------------------------------------------
    % Fit conditional Frank copula
    %% ----------------------------------------------------------

    try

        [~,theta132,~,~] = ...
            copulaselect(...
                data,...
                'Frank');

        ST_theta132_post(j) = theta132;

    catch

        ST_theta132_post(j) = NaN;

    end

end


%% ==============================================================
% ==============================================================
% POSTERIOR DIMENSION CHECK
% ==============================================================
%% ==============================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('FINAL POSTERIOR DIMENSIONS\n');
fprintf('==============================================\n');


fprintf('\nNONSTATIONARY:\n');

fprintf('theta12  : %d x %d\n',...
    size(NS_theta12_post,1),...
    size(NS_theta12_post,2));

fprintf('theta23  : %d x %d\n',...
    size(NS_theta23_post,1),...
    size(NS_theta23_post,2));

fprintf('theta132 : %d x %d\n',...
    size(NS_theta132_post,1),...
    size(NS_theta132_post,2));


fprintf('\nSTATIONARY:\n');

fprintf('theta12  : %d x %d\n',...
    size(ST_theta12_post,1),...
    size(ST_theta12_post,2));

fprintf('theta23  : %d x %d\n',...
    size(ST_theta23_post,1),...
    size(ST_theta23_post,2));

fprintf('theta132 : %d x %d\n',...
    size(ST_theta132_post,1),...
    size(ST_theta132_post,2));


%% ==============================================================
% ==============================================================
% POSTERIOR SUMMARIES
% ==============================================================
%% ==============================================================


%% --------------------------------------------------------------
% NONSTATIONARY theta12
%% --------------------------------------------------------------

Median_theta12_NS = ...
    median(NS_theta12_post,1,'omitnan');

Lower_theta12_NS = ...
    prctile(NS_theta12_post,5,1);

Upper_theta12_NS = ...
    prctile(NS_theta12_post,95,1);


%% --------------------------------------------------------------
% NONSTATIONARY theta23
%% --------------------------------------------------------------

Median_theta23_NS = ...
    median(NS_theta23_post,1,'omitnan');

Lower_theta23_NS = ...
    prctile(NS_theta23_post,5,1);

Upper_theta23_NS = ...
    prctile(NS_theta23_post,95,1);


%% --------------------------------------------------------------
% NONSTATIONARY theta132
%% --------------------------------------------------------------

Median_theta132_NS = ...
    median(NS_theta132_post,1,'omitnan');

Lower_theta132_NS = ...
    prctile(NS_theta132_post,5,1);

Upper_theta132_NS = ...
    prctile(NS_theta132_post,95,1);


%% --------------------------------------------------------------
% STATIONARY theta12
%% --------------------------------------------------------------

Median_theta12_ST = ...
    median(ST_theta12_post,'omitnan');

Lower_theta12_ST = ...
    prctile(ST_theta12_post,5);

Upper_theta12_ST = ...
    prctile(ST_theta12_post,95);


%% --------------------------------------------------------------
% STATIONARY theta23
%% --------------------------------------------------------------

Median_theta23_ST = ...
    median(ST_theta23_post,'omitnan');

Lower_theta23_ST = ...
    prctile(ST_theta23_post,5);

Upper_theta23_ST = ...
    prctile(ST_theta23_post,95);


%% --------------------------------------------------------------
% STATIONARY theta132
%% --------------------------------------------------------------

Median_theta132_ST = ...
    median(ST_theta132_post,'omitnan');

Lower_theta132_ST = ...
    prctile(ST_theta132_post,5);

Upper_theta132_ST = ...
    prctile(ST_theta132_post,95);


%% ==============================================================
% ==============================================================
% SAVE POSTERIOR
% ==============================================================
%% ==============================================================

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
    'Median_theta12_NS',...
    'Lower_theta12_NS',...
    'Upper_theta12_NS',...
    'Median_theta23_NS',...
    'Lower_theta23_NS',...
    'Upper_theta23_NS',...
    'Median_theta132_NS',...
    'Lower_theta132_NS',...
    'Upper_theta132_NS',...
    'ST_theta12_post',...
    'ST_theta23_post',...
    'ST_theta132_post',...
    'ST_U1_given_2',...
    'ST_U3_given_2',...
    'Median_theta12_ST',...
    'Lower_theta12_ST',...
    'Upper_theta12_ST',...
    'Median_theta23_ST',...
    'Lower_theta23_ST',...
    'Upper_theta23_ST',...
    'Median_theta132_ST',...
    'Lower_theta132_ST',...
    'Upper_theta132_ST',...
    'A',...
    'family',...
    ...
    '-v7.3');


%% ==============================================================
% Finished
%% ==============================================================

fprintf('\n');
fprintf('==============================================\n');
fprintf('TRIVARIATE POSTERIOR SAVED SUCCESSFULLY\n');
fprintf('==============================================\n');

fprintf('\nFile:\n%s\n',outfile);

