
%% COMPLETE SCRIPT: Bayesian JRP boxplots with stationary comparison
% Non-stationary nested Frank copula
%
% Output:
%   1. OR scenario: six panels, one for each marginal return period
%   2. AND scenario: six panels, one for each marginal return period
%
% Each panel:
%   - Boxplots: non-stationary posterior JRP samples for observations 1-45
%   - Dashed line: stationary posterior median
%   - Shaded band: stationary 95% credible interval
%
% Required workspace variables:
%   para_NS          : posterior samples for the selected non-stationary model
%   X_NS             : selected covariate matrix (45 x 1)
%   copula_para_FF  : stationary posterior samples, columns:
%                      [thetaInner, thetaOuter]
%
% IMPORTANT:
% Verify that copula_para_FF contains the two COPULA PARAMETERS,
% not regression coefficients or transformed sampler parameters.

clc;
clear all;

close all;


DATA_Standardized=DATA_Standardized;
%% ================================================================
% 1. INPUT CHECKS
% =================================================================

assert(exist('para_NS','var') == 1, ...
    'Load para_NS into the workspace before running this script.');

assert(exist('X_NS','var') == 1, ...
    'Load X_NS into the workspace before running this script.');

assert(exist('copula_para_FF','var') == 1, ...
    ['Load copula_para_FF into the workspace. It must contain ', ...
     'stationary posterior samples.']);

assert(size(para_NS,2) == 4, ...
    'Expected 4 coefficients in para_NS for the one-covariate model.');

assert(size(X_NS,2) >= 1, ...
    'X_NS must contain the selected covariate.');

assert(size(copula_para_FF,2) == 2, ...
    ['Expected copula_para_FF columns [thetaInner, thetaOuter]. ', ...
     'Check your stationary model output before continuing.']);

x = X_NS(:,1);
x = x(:);

nObs = numel(x);
nPostNS = size(para_NS,1);
nPostStat = size(copula_para_FF,1);

% assert(nObs == 45, ...
%     'This script expects 45 observations.');

Tlist = [2 5 10 25 50 100];
nT = numel(Tlist);

fprintf('Observations: %d\n',nObs);
fprintf('Non-stationary posterior draws: %d\n',nPostNS);
fprintf('Stationary posterior draws: %d\n',nPostStat);

%% ================================================================
% 2. ALLOCATE ARRAYS
% =================================================================

% Dimensions: observation x marginal return period x posterior draw
JRP_OR_All = NaN(nObs,nT,nPostNS);
JRP_AND_All = NaN(nObs,nT,nPostNS);

% Stationary draws: marginal return period x posterior draw
JRP_OR_Stat_All = NaN(nT,nPostStat);
JRP_AND_Stat_All = NaN(nT,nPostStat);

%% ================================================================
% 3. NON-STATIONARY POSTERIOR JRP CALCULATION
% =================================================================

fprintf('\nCalculating non-stationary posterior JRPs...\n');

for i = 1:nObs

    if mod(i,5) == 0
        fprintf('Processing observation %d of %d\n',i,nObs);
    end

    for k = 1:nT

        % Equal marginal non-exceedance probabilities
        u = 1 - 1/Tlist(k);
        v = u;
        w = u;

        for s = 1:nPostNS

            b = para_NS(s,:);

            % Non-stationary inner Frank parameter
            etaInner = b(1)*x(i) + b(2);

            % Protect against numerical overflow
            if ~isfinite(etaInner) || etaInner > 700 || etaInner < -700
                continue;
            end

            thetaInner = exp(etaInner);

            % Outer-to-inner parameter ratio
            etaRatio = b(3)*x(i) + b(4);

            if ~isfinite(etaRatio)
                continue;
            end

            % Numerically stable logistic transformation
            if etaRatio >= 0
                ratio = 1/(1 + exp(-etaRatio));
            else
                z = exp(etaRatio);
                ratio = z/(1 + z);
            end

            thetaOuter = thetaInner*ratio;

            if ~isfinite(thetaInner) || ~isfinite(thetaOuter) || ...
                    thetaInner <= 0 || thetaOuter <= 0
                continue;
            end

            % Pairwise and trivariate copula probabilities
            try
                C12 = copulacdf('Frank',[u v],thetaInner);
                C13 = copulacdf('Frank',[u w],thetaOuter);
                C23 = copulacdf('Frank',[v w],thetaOuter);

                % Nested Frank construction
                C3 = copulacdf('Frank',[C12 w],thetaOuter);
            catch
                continue;
            end

            if any(~isfinite([C12 C13 C23 C3]))
                continue;
            end

            % OR: at least one variable exceeds its threshold
            pOR = 1 - C3;

            % AND: all three variables exceed their thresholds
            pAND = 1 - u - v - w + C12 + C13 + C23 - C3;

            % Do not silently repair invalid probabilities
            tol = 1e-10;

            if pOR >= -tol && pOR <= 1+tol
                pOR = min(max(pOR,0),1);

                if pOR > 0
                    JRP_OR_All(i,k,s) = 1/pOR;
                elseif pOR == 0
                    JRP_OR_All(i,k,s) = Inf;
                end
            end

            if pAND >= -tol && pAND <= 1+tol
                pAND = min(max(pAND,0),1);

                if pAND > 0
                    JRP_AND_All(i,k,s) = 1/pAND;
                elseif pAND == 0
                    JRP_AND_All(i,k,s) = Inf;
                end
            end
        end
    end
end

%% ================================================================
% 4. STATIONARY POSTERIOR JRP CALCULATION
% =================================================================

fprintf('\nCalculating stationary posterior JRPs...\n');

for k = 1:nT

    u = 1 - 1/Tlist(k);
    v = u;
    w = u;

    for s = 1:nPostStat

        thetaInner = copula_para_FF(s,1);
        thetaOuter = copula_para_FF(s,2);

        if ~isfinite(thetaInner) || ~isfinite(thetaOuter) || ...
                thetaInner <= 0 || thetaOuter <= 0
            continue;
        end

        try
            C12 = copulacdf('Frank',[u v],thetaInner);
            C13 = copulacdf('Frank',[u w],thetaOuter);
            C23 = copulacdf('Frank',[v w],thetaOuter);
            C3 = copulacdf('Frank',[C12 w],thetaOuter);
        catch
            continue;
        end

        if any(~isfinite([C12 C13 C23 C3]))
            continue;
        end

        pOR = 1 - C3;
        pAND = 1 - u - v - w + C12 + C13 + C23 - C3;

        tol = 1e-10;

        if pOR >= -tol && pOR <= 1+tol
            pOR = min(max(pOR,0),1);

            if pOR > 0
                JRP_OR_Stat_All(k,s) = 1/pOR;
            elseif pOR == 0
                JRP_OR_Stat_All(k,s) = Inf;
            end
        end

        if pAND >= -tol && pAND <= 1+tol
            pAND = min(max(pAND,0),1);

            if pAND > 0
                JRP_AND_Stat_All(k,s) = 1/pAND;
            elseif pAND == 0
                JRP_AND_Stat_All(k,s) = Inf;
            end
        end
    end
end

%% ================================================================
% 5. SUMMARIZE POSTERIOR DISTRIBUTIONS
% =================================================================

% Non-stationary summary arrays
OR_Median = NaN(nObs,nT);
OR_Lower = NaN(nObs,nT);
OR_Upper = NaN(nObs,nT);

AND_Median = NaN(nObs,nT);
AND_Lower = NaN(nObs,nT);
AND_Upper = NaN(nObs,nT);

for i = 1:nObs
    for k = 1:nT

        a = squeeze(JRP_OR_All(i,k,:));
        a = a(~isnan(a));

        if ~isempty(a)
            OR_Median(i,k) = median(a);
            OR_Lower(i,k) = prctile(a,2.5);
            OR_Upper(i,k) = prctile(a,97.5);
        end

        a = squeeze(JRP_AND_All(i,k,:));
        a = a(~isnan(a));

        if ~isempty(a)
            AND_Median(i,k) = median(a);
            AND_Lower(i,k) = prctile(a,2.5);
            AND_Upper(i,k) = prctile(a,97.5);
        end
    end
end

% Stationary summary arrays
OR_Stat_Median = NaN(nT,1);
OR_Stat_Lower = NaN(nT,1);
OR_Stat_Upper = NaN(nT,1);

AND_Stat_Median = NaN(nT,1);
AND_Stat_Lower = NaN(nT,1);
AND_Stat_Upper = NaN(nT,1);

for k = 1:nT

    a = JRP_OR_Stat_All(k,:)';
    a = a(~isnan(a));

    if ~isempty(a)
        OR_Stat_Median(k) = median(a);
        OR_Stat_Lower(k) = prctile(a,2.5);
        OR_Stat_Upper(k) = prctile(a,97.5);
    end

    a = JRP_AND_Stat_All(k,:)';
    a = a(~isnan(a));

    if ~isempty(a)
        AND_Stat_Median(k) = median(a);
        AND_Stat_Lower(k) = prctile(a,2.5);
        AND_Stat_Upper(k) = prctile(a,97.5);
    end
end

%% ================================================================
% 6. SAVE FULL POSTERIOR SAMPLES AND SUMMARIES
% =================================================================

%% Save JRP boxplot posterior samples

% Output directory
fileLocation = ...
    'E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai';

% Create output folder if it does not exist
if ~exist(fileLocation, 'dir')
    mkdir(fileLocation);
end

% Define output MAT-file path
matFile = fullfile(fileLocation, ...
    'JRP_Boxplot_Posterior_Samples_Chennai.mat');

% Save all selected variables
save(matFile, ...
    'JRP_OR_All','JRP_AND_All','DATA_Standardized', ...
    'JRP_OR_Stat_All','JRP_AND_Stat_All', ...
    'OR_Median','OR_Lower','OR_Upper', ...
    'AND_Median','AND_Lower','AND_Upper', ...
    'OR_Stat_Median','OR_Stat_Lower','OR_Stat_Upper', ...
    'AND_Stat_Median','AND_Stat_Lower','AND_Stat_Upper', ...
    'Tlist','nObs','-v7.3');

% Confirmation
fprintf('\nJRP posterior samples saved successfully.\n');
fprintf('MAT file saved to:\n%s\n', matFile);

%% ================================================================
% 7. PLOT SETTINGS
% =================================================================

clc;
clear all;



load ("E:\Compound_Flooding\FACT_GUI_Paper\Applications\Application_4_CCF\Results_Chennai\JRP_Boxplot_Posterior_Samples_Chennai.mat")
fontName = 'Times New Roman';
fontSize = 11;

% Blue for non-stationary, dark grey for stationary
cNS = [0.8 0.10 0.10];
cStat = [0 0 0];


years = DATA_Standardized(:,1);

plotJRPBoxplots(JRP_OR_All,JRP_OR_Stat_All, ...
    Tlist,nObs,'OR',fontName,fontSize,cNS,cStat,years,1);

plotJRPBoxplots(JRP_AND_All,JRP_AND_Stat_All, ...
    Tlist,nObs,'AND',fontName,fontSize,cNS,cStat,years,2);

fprintf('\nCompleted. Posterior samples and figures have been saved.\n');


%     exportgraphics(fig,sprintf('JRP_%s_Boxplots.png',scenario), ...
%         'Resolution',600);
% 
%     exportgraphics(fig,sprintf('JRP_%s_Boxplots.tif',scenario), ...
%         'Resolution',600);
% 
%     exportgraphics(fig,sprintf('JRP_%s_Boxplots.pdf',scenario), ...
%         'ContentType','vector');
% 
%     savefig(fig,sprintf('JRP_%s_Boxplots.fig',scenario));

