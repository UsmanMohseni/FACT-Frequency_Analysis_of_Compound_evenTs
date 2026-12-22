function F_samples = computeCDFPosterior(RL_samples,best_fit,params,X)
%==========================================================================
% computeCDFPosterior
%
% Computes posterior marginal CDF values corresponding to posterior
% return levels.
%
% INPUTS
%   RL_samples : [nSamples × nReturnPeriods]
%   best_fit   : Distribution name
%   params     : Posterior parameter samples
%   X          : Time index
%
% OUTPUT
%   F_samples  : [nSamples × nReturnPeriods]
%
% NOTE:
%   Row i of RL_samples MUST correspond to row i of params.
%
%==========================================================================

switch lower(best_fit)

    case 'gev'

        shape = params{1}(:,X);
        scale = exp(params{2}(:,X));
        mu    = params{3}(:,X);

    case 'gp'

        shape = exp(params{1}(:,X));
        scale = params{2}(:,X);

    case 'lognormal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

    case 'normal'

        mu = params{1}(:,X);
        sd = exp(params{2}(:,X));

    case 'ev'

        mu = params{1}(:,X);
        sd = exp(params{2}(:,X));

    case 'gamma'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

    case 'weibull'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

    otherwise

        error('Unsupported distribution.')

end

[nSamples,nT] = size(RL_samples);

F_samples = zeros(nSamples,nT);

for i = 1:nSamples

    switch lower(best_fit)

        case 'gev'

            F_samples(i,:) = gevcdf( ...
                RL_samples(i,:), ...
                shape(i), ...
                scale(i), ...
                mu(i));

        case 'gp'

            F_samples(i,:) = gpcdf( ...
                RL_samples(i,:), ...
                shape(i), ...
                scale(i));

        case 'lognormal'

            F_samples(i,:) = logncdf( ...
                RL_samples(i,:), ...
                mu(i), ...
                sigma(i));

        case 'normal'

            F_samples(i,:) = normcdf( ...
                RL_samples(i,:), ...
                mu(i), ...
                sd(i));

        case 'ev'

            F_samples(i,:) = evcdf( ...
                RL_samples(i,:), ...
                mu(i), ...
                sd(i));

        case 'gamma'

            F_samples(i,:) = gamcdf( ...
                RL_samples(i,:), ...
                shape(i), ...
                scale(i));

        case 'weibull'

            F_samples(i,:) = wblcdf( ...
                RL_samples(i,:), ...
                shape(i), ...
                scale(i));

    end

end

end