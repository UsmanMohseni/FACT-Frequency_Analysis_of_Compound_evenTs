
%% Bayesian uncertainty analysis for non-stationary nested Frank JRPs
% Requires:
%   para_NS : posterior samples after burn-in
%   X_NS    : selected covariate matrix, one column for the selected model
%
% Parameter ordering for the one-covariate model:
% [inner slope, inner intercept, ratio slope, ratio intercept]




%% Settings
T = [2 5 10 25 50 100];
nT = numel(T);

x = X_NS(:,1);
nObs = numel(x);
nPost = size(para_NS,1);

% assert(size(para_NS,2) == 4, ...
%     'Expected 4 parameters for the one-covariate model.');
% assert(nObs == 45, ...
%     'Check X_NS: this analysis expects 45 observations.');

% Output arrays: rows = observations, columns = marginal return periods
OR_Median = NaN(nObs,nT);
OR_Lower  = NaN(nObs,nT);
OR_Upper  = NaN(nObs,nT);
OR_SD     = NaN(nObs,nT);

AND_Median = NaN(nObs,nT);
AND_Lower  = NaN(nObs,nT);
AND_Upper  = NaN(nObs,nT);
AND_SD     = NaN(nObs,nT);

%% Loop through observations and marginal return periods
for i = 1:nObs

    % Equal marginal non-exceedance probabilities
    for k = 1:nT

        u = 1 - 1/T(k);
        v = 1 - 1/T(k);
        w = 1 - 1/T(k);

        JRP_OR  = NaN(nPost,1);
        JRP_AND = NaN(nPost,1);

        for s = 1:nPost

            b = para_NS(s,:);

            % Non-stationary inner Frank parameter
            thetaInner = exp(b(1)*x(i) + b(2));

            % Outer-to-inner parameter ratio, between 0 and 1
            etaRatio = b(3)*x(i) + b(4);
            ratio = 1/(1 + exp(-etaRatio));

            % Non-stationary outer Frank parameter
            thetaOuter = thetaInner*ratio;

            % Check parameter values
            if ~isfinite(thetaInner) || ~isfinite(thetaOuter) || ...
                    thetaInner <= 0 || thetaOuter <= 0
                continue
            end

            % Inner copula: PR-Q R
            C12 = copulacdf('Frank',[u v],thetaInner);

            % Outer copula: (PR, TWL) and (QR, TWL)
            C13 = copulacdf('Frank',[u w],thetaOuter);
            C23 = copulacdf('Frank',[v w],thetaOuter);

            % Trivariate nested copula
            C3 = copulacdf('Frank',[C12 w],thetaOuter);

            % OR: at least one variable exceeds its threshold
            pOR = 1 - C3;

            % AND: all three variables exceed their thresholds
            pAND = 1 - u - v - w + C12 + C13 + C23 - C3;

            % Do not silently repair invalid probabilities
            tol = 1e-10;

            if pOR >= -tol && pOR <= 1+tol
                pOR = min(max(pOR,0),1);

                if pOR > 0
                    JRP_OR(s) = 1/pOR;
                elseif pOR == 0
                    JRP_OR(s) = Inf;
                end
            end

            if pAND >= -tol && pAND <= 1+tol
                pAND = min(max(pAND,0),1);

                if pAND > 0
                    JRP_AND(s) = 1/pAND;
                elseif pAND == 0
                    JRP_AND(s) = Inf;
                end
            end
        end

        %% Summarize posterior JRP distributions
        % Infinite values are retained for reporting diagnostics.
        OR_Median(i,k) = median(JRP_OR,'omitnan');
        OR_Lower(i,k)  = prctile(JRP_OR,2.5);
        OR_Upper(i,k)  = prctile(JRP_OR,97.5);
        OR_SD(i,k)     = std(JRP_OR,'omitnan');

        AND_Median(i,k) = median(JRP_AND,'omitnan');
        AND_Lower(i,k)  = prctile(JRP_AND,2.5);
        AND_Upper(i,k)  = prctile(JRP_AND,97.5);
        AND_SD(i,k)     = std(JRP_AND,'omitnan');
    end
end

%% Create long-format output table
[obsGrid,TGrid] = ndgrid((1:nObs)',T);

Nonstationary_JRP_Uncertainty_Chennai_Vine = table( ...
    obsGrid(:), TGrid(:), ...
    OR_Median(:), OR_Lower(:), OR_Upper(:), OR_SD(:), ...
    AND_Median(:), AND_Lower(:), AND_Upper(:), AND_SD(:), ...
    'VariableNames', { ...
    'Observation','MarginalReturnPeriod', ...
    'OR_Median','OR_CI_Lower','OR_CI_Upper','OR_SD', ...
    'AND_Median','AND_CI_Lower','AND_CI_Upper','AND_SD'});

%% Save results

fileLocation = ...
    'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai_Vine';

% Create output folder if it does not exist
if ~exist(fileLocation, 'dir')
    mkdir(fileLocation);
end

% Define output file paths
matFile = fullfile(fileLocation, ...
    'Nonstationary_JRP_Uncertainty_Chennai_Vine.mat');

csvFile = fullfile(fileLocation, ...
    'Nonstationary_JRP_Uncertainty_Chennai_Vine.csv');

% Save MAT file
save(matFile, ...
    'Nonstationary_JRP_Uncertainty_Chennai_Vine', ...
    'OR_Median','OR_Lower','OR_Upper','OR_SD', ...
    'AND_Median','AND_Lower','AND_Upper','AND_SD', ...
    'T','nObs', '-v7.3');

% Save CSV file
writetable(Nonstationary_JRP_Uncertainty_Chennai_Vine, csvFile);

% Display first 12 rows
disp(Nonstationary_JRP_Uncertainty_Chennai_Vine( ...
    1:min(12,height(Nonstationary_JRP_Uncertainty_Chennai_Vine)), :));

% Confirmation
fprintf('\nJRP uncertainty calculations completed successfully.\n');
fprintf('MAT file saved to:\n%s\n', matFile);
fprintf('CSV file saved to:\n%s\n', csvFile);




%% Bayesian uncertainty analysis for stationary nested Frank JRPs
% Required:
%   copula_para_FF: posterior samples [thetaInner, thetaOuter]
%
% Assumed parameterization:
%   thetaInner = copula_para_FF(:,1)
%   thetaOuter = copula_para_FF(:,2)
%
% Verify this parameterization against your stationary fitting code.



%% Settings
T = [2 5 10 25 50 100];
nT = numel(T);

nPost = size(copula_para_FF,1);

assert(size(copula_para_FF,2) == 2, ...
    ['Expected two columns in copula_para_FF: ', ...
     'thetaInner and thetaOuter. Verify the model output.']);

%% Output arrays
OR_Median = NaN(nT,1);
OR_Lower  = NaN(nT,1);
OR_Upper  = NaN(nT,1);
OR_SD     = NaN(nT,1);

AND_Median = NaN(nT,1);
AND_Lower  = NaN(nT,1);
AND_Upper  = NaN(nT,1);
AND_SD     = NaN(nT,1);

ValidDraws_OR  = zeros(nT,1);
ValidDraws_AND = zeros(nT,1);

%% Loop through marginal return periods
for k = 1:nT

    u = 1 - 1/T(k);
    v = 1 - 1/T(k);
    w = 1 - 1/T(k);

    JRP_OR  = NaN(nPost,1);
    JRP_AND = NaN(nPost,1);

    for s = 1:nPost

        thetaInner = copula_para_FF(s,1);
        thetaOuter = copula_para_FF(s,2);

        if ~isfinite(thetaInner) || ~isfinite(thetaOuter) || ...
                thetaInner <= 0 || thetaOuter <= 0
            continue
        end

        % Pairwise copula terms
        C12 = copulacdf('Frank',[u v],thetaInner);
        C13 = copulacdf('Frank',[u w],thetaOuter);
        C23 = copulacdf('Frank',[v w],thetaOuter);

        % Nested trivariate copula
        C3 = copulacdf('Frank',[C12 w],thetaOuter);

        % Joint exceedance probabilities
        pOR  = 1 - C3;
        pAND = 1 - u - v - w + C12 + C13 + C23 - C3;

        tol = 1e-10;

        if isfinite(pOR) && pOR >= -tol && pOR <= 1+tol
            pOR = min(max(pOR,0),1);

            if pOR > 0
                JRP_OR(s) = 1/pOR;
            elseif pOR == 0
                JRP_OR(s) = Inf;
            end
        end

        if isfinite(pAND) && pAND >= -tol && pAND <= 1+tol
            pAND = min(max(pAND,0),1);

            if pAND > 0
                JRP_AND(s) = 1/pAND;
            elseif pAND == 0
                JRP_AND(s) = Inf;
            end
        end
    end

    %% Summarize posterior distributions
    OR_Median(k) = median(JRP_OR,'omitnan');
    OR_Lower(k)  = prctile(JRP_OR,2.5);
    OR_Upper(k)  = prctile(JRP_OR,97.5);
    OR_SD(k)     = std(JRP_OR,'omitnan');

    AND_Median(k) = median(JRP_AND,'omitnan');
    AND_Lower(k)  = prctile(JRP_AND,2.5);
    AND_Upper(k)  = prctile(JRP_AND,97.5);
    AND_SD(k)     = std(JRP_AND,'omitnan');

    ValidDraws_OR(k)  = sum(~isnan(JRP_OR));
    ValidDraws_AND(k) = sum(~isnan(JRP_AND));
end

%% Create results table
Stationary_JRP_Uncertainty_Chennai = table( ...
    T(:), ...
    OR_Median, OR_Lower, OR_Upper, OR_SD, ValidDraws_OR, ...
    AND_Median, AND_Lower, AND_Upper, AND_SD, ValidDraws_AND, ...
    'VariableNames', { ...
    'MarginalReturnPeriod', ...
    'OR_Median','OR_CI_Lower','OR_CI_Upper','OR_SD','OR_ValidDraws', ...
    'AND_Median','AND_CI_Lower','AND_CI_Upper','AND_SD','AND_ValidDraws'});

%% Save results
fileLocation = ...
    'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai';

% Create output folder if it does not exist
if ~exist(fileLocation, 'dir')
    mkdir(fileLocation);
end

% Define output file paths
matFile = fullfile(fileLocation, ...
    'Stationary_JRP_Uncertainty_Chennai.mat');

csvFile = fullfile(fileLocation, ...
    'Stationary_JRP_Uncertainty_Chennai.csv');

%% Save MAT file
save(matFile, ...
    'Stationary_JRP_Uncertainty_Chennai', ...
    'OR_Median','OR_Lower','OR_Upper','OR_SD', ...
    'AND_Median','AND_Lower','AND_Upper','AND_SD', ...
    'ValidDraws_OR','ValidDraws_AND','T', ...
    '-v7.3');

%% Save CSV file
writetable(Stationary_JRP_Uncertainty_Chennai, csvFile);

%% Display results
disp(Stationary_JRP_Uncertainty_Chennai);

%% Confirmation
fprintf('\nStationary JRP uncertainty analysis completed successfully.\n');
fprintf('MAT file saved to:\n%s\n', matFile);
fprintf('CSV file saved to:\n%s\n', csvFile);
