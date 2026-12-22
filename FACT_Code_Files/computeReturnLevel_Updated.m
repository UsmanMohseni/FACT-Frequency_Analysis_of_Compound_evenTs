function [RL] = computeReturnLevel_Updated(T, best_fit, params, X)
% Computes univariate return levels (and optional CIs) for given return periods
%
% Inputs:
%   T        : return periods (vector, e.g., [2 5 10 25 50 100])
%   best_fit : distribution type ('gev','gp','lognormal','gamma')
%   params   : cell array of distribution parameters (each row = ensemble member)
%   X        : time index (usually ceil(prctile(Time,95)))
%
% Output:
%   RL       : median return levels (based on mean params)
%   (optional CI95, CI99 can be uncommented)

switch best_fit
    case 'gev'
        shape   = params{1}(:, X);
        scale_t = exp(params{2}(:, X));
        mu_t    = params{3}(:, X);
        para = [shape scale_t mu_t];

    case 'gp'
        shape   = exp(params{1}(:, X));
        scale_t = params{2}(:, X);
        para = [shape scale_t];

    case 'lognormal'
        shape   = params{1}(:, X);
        scale_t = exp(params{2}(:, X));   % ✅ fixed parenthesis
        para = [shape scale_t];

    case 'ev'
    shape   = params{1}(:, X);
    scale_t = exp(params{2}(:, X));   % ✅ fixed parenthesis
    para = [shape scale_t];

    case 'normal'
    shape   = params{1}(:, X);
    scale_t = exp(params{2}(:, X));   % ✅ fixed parenthesis
    para = [shape scale_t];

    case 'gamma'
        shape   = exp(params{1}(:, X));
        scale_t = exp(params{2}(:, X));
        para = [shape scale_t];

    case 'weibull'
    shape   = exp(params{1}(:, X));
    scale_t = exp(params{2}(:, X));
    para = [shape scale_t];

    otherwise
        error('Unsupported distribution type: %s', best_fit);
end

%% Mean parameters
mu = mean(para, 1);

%% Confidence intervals (can be uncommented if needed)
% z95 = norminv(1 - 0.05/2); % 95%
% z99 = norminv(1 - 0.01/2); % 99%
% CI95 = [mu - z95*std(para,[],1); mu + z95*std(para,[],1)];
% CI99 = [mu - z99*std(para,[],1); mu + z99*std(para,[],1)];

%% Compute return levels
switch best_fit
    case 'gev'
        RL = gevinv(1 - 1./T, mu(1), mu(2), mu(3));

    case 'gp'
        RL = gpinv(1 - 1./T, mu(1), mu(2));

    case 'lognormal'
        RL = logninv(1 - 1./T, mu(1), mu(2));

    case 'normal'
    RL = norminv(1 - 1./T, mu(1), mu(2));

    case 'ev'
    RL = evinv(1 - 1./T, mu(1), mu(2));

    case 'gamma'
        RL = gaminv(1 - 1./T, mu(1), mu(2));

    case 'weibull'
    RL = wblinv(1 - 1./T, mu(1), mu(2));
end

end
