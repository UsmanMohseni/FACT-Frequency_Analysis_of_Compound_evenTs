function [F, F_lower, F_upper, F_samples] = computeCDF_Updated_New(RL, best_fit, params, X)
%==========================================================================
% Computes Bayesian posterior marginal CDF for given return levels
%
% Inputs:
%   RL       : Return level(s)
%   best_fit : Distribution type
%   params   : Posterior parameter samples
%   X        : Time index
%
% Outputs:
%   F         : Posterior median CDF
%   F_lower   : 10th percentile CDF
%   F_upper   : 90th percentile CDF
%   F_samples : Posterior CDF samples
%
%==========================================================================

%% Extract posterior samples

switch lower(best_fit)

    case 'gev'
        p1 = params{1}(:,X);          % Shape
        p2 = exp(params{2}(:,X));     % Scale
        p3 = params{3}(:,X);          % Location

    case 'gp'
        p1 = exp(params{1}(:,X));     % Shape
        p2 = params{2}(:,X);          % Scale

    case 'lognormal'
        p1 = params{1}(:,X);          % Mu
        p2 = exp(params{2}(:,X));     % Sigma

    case 'normal'
        p1 = params{1}(:,X);          % Mean
        p2 = exp(params{2}(:,X));     % Std Dev

    case 'ev'
        p1 = params{1}(:,X);          % Location
        p2 = exp(params{2}(:,X));     % Scale

    case 'gamma'
        p1 = exp(params{1}(:,X));     % Shape
        p2 = exp(params{2}(:,X));     % Scale

    case 'weibull'
        p1 = exp(params{1}(:,X));     % Shape
        p2 = exp(params{2}(:,X));     % Scale

    otherwise
        error('Unsupported distribution type: %s', best_fit);

end

%% Number of posterior samples

nSamples = length(p1);

%% Allocate memory

F_samples = zeros(nSamples, numel(RL));

%% Compute CDF for every posterior sample

for i = 1:nSamples

    switch lower(best_fit)

        case 'gev'
            F_samples(i,:) = gevcdf(RL,...
                                    p1(i),...
                                    p2(i),...
                                    p3(i));

        case 'gp'
            F_samples(i,:) = gpcdf(RL,...
                                   p1(i),...
                                   p2(i));

        case 'lognormal'
            F_samples(i,:) = logncdf(RL,...
                                     p1(i),...
                                     p2(i));

        case 'normal'
            F_samples(i,:) = normcdf(RL,...
                                     p1(i),...
                                     p2(i));

        case 'ev'
            F_samples(i,:) = evcdf(RL,...
                                   p1(i),...
                                   p2(i));

        case 'gamma'
            F_samples(i,:) = gamcdf(RL,...
                                    p1(i),...
                                    p2(i));

        case 'weibull'
            F_samples(i,:) = wblcdf(RL,...
                                    p1(i),...
                                    p2(i));

    end

end

%% Posterior summaries

F       = median(F_samples,1);
F_lower = prctile(F_samples,10,1);
F_upper = prctile(F_samples,90,1);

end