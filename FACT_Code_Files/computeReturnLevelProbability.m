function RL = computeReturnLevelProbability(p, best_fit, params, X)
%==========================================================================
% Computes return level corresponding to a given non-exceedance probability
%
% INPUTS
% p        : non-exceedance probability (0<p<1)
% best_fit : fitted marginal distribution
% params   : posterior parameter samples
% X        : time index
%
% OUTPUT
% RL       : return level
%==========================================================================

switch lower(best_fit)

    case 'gev'

        shape = mean(params{1}(:,X));
        scale = exp(mean(params{2}(:,X)));
        mu    = mean(params{3}(:,X));

        RL = gevinv(p,shape,scale,mu);

    case 'gp'

        shape = exp(mean(params{1}(:,X)));
        scale = mean(params{2}(:,X));

        RL = gpinv(p,shape,scale);

    case 'lognormal'

        mu    = mean(params{1}(:,X));
        sigma = exp(mean(params{2}(:,X)));

        RL = logninv(p,mu,sigma);

    case 'normal'

        mu    = mean(params{1}(:,X));
        sigma = exp(mean(params{2}(:,X)));

        RL = norminv(p,mu,sigma);

    case 'ev'

        mu    = mean(params{1}(:,X));
        sigma = exp(mean(params{2}(:,X)));

        RL = evinv(p,mu,sigma);

    case 'gamma'

        shape = exp(mean(params{1}(:,X)));
        scale = exp(mean(params{2}(:,X)));

        RL = gaminv(p,shape,scale);

    case 'weibull'

        A = exp(mean(params{1}(:,X)));
        B = exp(mean(params{2}(:,X)));

        RL = wblinv(p,A,B);

    otherwise

        error('Unknown distribution.')

end

end