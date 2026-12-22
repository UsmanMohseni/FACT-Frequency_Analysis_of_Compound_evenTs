function [RL_med, RL_low, RL_high, RL_all] = computeReturnLevel_New(T, best_fit, params, X)
%==========================================================================
% Computes Bayesian return levels from posterior parameter samples
%
% INPUTS
%   T        : Return periods (e.g. [2 5 10 25 50 100])
%   best_fit : Distribution type
%               ('gev','gp','lognormal','gamma','normal','ev','weibull')
%   params   : Posterior parameter samples (cell array)
%   X        : Time index (e.g., ceil(prctile(Time,95)))
%
% OUTPUTS
%   RL_med   : Posterior median return levels
%   RL_low   : Lower 90% credible limit (5th percentile)
%   RL_high  : Upper 90% credible limit (95th percentile)
%   RL_all   : Return level for every posterior sample
%
%==========================================================================

%% Extract posterior parameter samples

switch lower(best_fit)

    case 'gev'

        shape   = params{1}(:,X);
        scale_t = exp(params{2}(:,X));
        mu_t    = params{3}(:,X);

        para = [shape scale_t mu_t];

    case 'gp'

        shape   = exp(params{1}(:,X));
        scale_t = params{2}(:,X);

        para = [shape scale_t];

    case 'lognormal'

        mu_t    = params{1}(:,X);
        sigma_t = exp(params{2}(:,X));

        para = [mu_t sigma_t];

    case 'normal'

        mu_t    = params{1}(:,X);
        sigma_t = exp(params{2}(:,X));

        para = [mu_t sigma_t];

    case 'ev'

        mu_t    = params{1}(:,X);
        sigma_t = exp(params{2}(:,X));

        para = [mu_t sigma_t];

    case 'gamma'

        shape   = exp(params{1}(:,X));
        scale_t = exp(params{2}(:,X));

        para = [shape scale_t];

    case 'weibull'

        shape   = exp(params{1}(:,X));
        scale_t = exp(params{2}(:,X));

        para = [shape scale_t];

    otherwise

        error('Unsupported distribution: %s',best_fit);

end

%% Number of posterior samples

Ns = size(para,1);

%% Allocate memory

RL_all = zeros(Ns,length(T));

%% Compute return level for every posterior sample

switch lower(best_fit)

    case 'gev'

        for i = 1:Ns

            RL_all(i,:) = gevinv(1-1./T,...
                                 para(i,1),...
                                 para(i,2),...
                                 para(i,3));

        end

    case 'gp'

        for i = 1:Ns

            RL_all(i,:) = gpinv(1-1./T,...
                                para(i,1),...
                                para(i,2));

        end

    case 'lognormal'

        for i = 1:Ns

            RL_all(i,:) = logninv(1-1./T,...
                                  para(i,1),...
                                  para(i,2));

        end

    case 'normal'

        for i = 1:Ns

            RL_all(i,:) = norminv(1-1./T,...
                                  para(i,1),...
                                  para(i,2));

        end

    case 'ev'

        for i = 1:Ns

            RL_all(i,:) = evinv(1-1./T,...
                                para(i,1),...
                                para(i,2));

        end

    case 'gamma'

        for i = 1:Ns

            RL_all(i,:) = gaminv(1-1./T,...
                                 para(i,1),...
                                 para(i,2));

        end

    case 'weibull'

        for i = 1:Ns

            RL_all(i,:) = wblinv(1-1./T,...
                                 para(i,1),...
                                 para(i,2));

        end

end

%% Posterior summaries

% Posterior median
RL_med = median(RL_all,1);

% 90% Credible Interval
RL_low  = prctile(RL_all,5,1);
RL_high = prctile(RL_all,95,1);

% Uncomment these lines if 95% credible interval is required instead
%
% RL_low  = prctile(RL_all,2.5,1);
% RL_high = prctile(RL_all,97.5,1);

end