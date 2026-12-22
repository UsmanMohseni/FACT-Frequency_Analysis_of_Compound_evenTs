function [RL, RL_lower, RL_upper, RL_samples] = computeReturnLevel_Updated_New(T, best_fit, params, X)
%==========================================================================
% Computes Bayesian posterior return levels
%
% Inputs:
%   T        : Return periods (e.g., [2 5 10 25 50 100])
%   best_fit : Distribution type
%   params   : Posterior parameter samples
%   X        : Time index
%
% Outputs:
%   RL         : Posterior median return levels
%   RL_lower   : 10th percentile return levels
%   RL_upper   : 90th percentile return levels
%   RL_samples : Return levels for every posterior sample
%
%==========================================================================

%% Extract posterior parameter samples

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
        error('Unsupported distribution type: %s',best_fit);

end

%% Number of posterior samples

nSamples = length(p1);

%% Allocate memory

RL_samples = zeros(nSamples,length(T));

%% Compute return level for every posterior sample

for i = 1:nSamples

    switch lower(best_fit)

        case 'gev'
            RL_samples(i,:) = gevinv(1-1./T,...
                                     p1(i),...
                                     p2(i),...
                                     p3(i));

        case 'gp'
            RL_samples(i,:) = gpinv(1-1./T,...
                                    p1(i),...
                                    p2(i));

        case 'lognormal'
            RL_samples(i,:) = logninv(1-1./T,...
                                      p1(i),...
                                      p2(i));

        case 'normal'
            RL_samples(i,:) = norminv(1-1./T,...
                                      p1(i),...
                                      p2(i));

        case 'ev'
            RL_samples(i,:) = evinv(1-1./T,...
                                    p1(i),...
                                    p2(i));

        case 'gamma'
            RL_samples(i,:) = gaminv(1-1./T,...
                                     p1(i),...
                                     p2(i));

        case 'weibull'
            RL_samples(i,:) = wblinv(1-1./T,...
                                     p1(i),...
                                     p2(i));

    end

end

%% Posterior summaries

RL       = median(RL_samples,1);         % Posterior median
RL_lower = prctile(RL_samples,10,1);     % 10th percentile
RL_upper = prctile(RL_samples,90,1);     % 90th percentile

end