function RL_samples = computeReturnLevelPosterior(T,best_fit,params,X)
%==========================================================================
% computeReturnLevelPosterior
%
% Computes return levels for ALL posterior samples.
%
% INPUTS
%   T        : Return periods (e.g. [2 5 10 25 50 100])
%   best_fit : Distribution name
%   params   : Posterior parameter samples
%   X        : Time index
%
% OUTPUT
%   RL_samples : [nSamples × nReturnPeriods]
%
%==========================================================================

switch lower(best_fit)

    case 'gev'

        shape = params{1}(:,X);
        scale = exp(params{2}(:,X));
        mu    = params{3}(:,X);

        nSamples = length(shape);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = gevinv(1-1./T,...
                                     shape(i),...
                                     scale(i),...
                                     mu(i));
        end

    case 'gp'

        shape = exp(params{1}(:,X));
        scale = params{2}(:,X);

        nSamples = length(shape);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = gpinv(1-1./T,...
                                    shape(i),...
                                    scale(i));
        end

    case 'lognormal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nSamples = length(mu);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = logninv(1-1./T,...
                                      mu(i),...
                                      sigma(i));
        end

    case 'normal'

        mu = params{1}(:,X);
        sd = exp(params{2}(:,X));

        nSamples = length(mu);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = norminv(1-1./T,...
                                      mu(i),...
                                      sd(i));
        end

    case 'ev'

        mu = params{1}(:,X);
        sd = exp(params{2}(:,X));

        nSamples = length(mu);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = evinv(1-1./T,...
                                    mu(i),...
                                    sd(i));
        end

    case 'gamma'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nSamples = length(shape);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = gaminv(1-1./T,...
                                     shape(i),...
                                     scale(i));
        end

    case 'weibull'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nSamples = length(shape);

        RL_samples = zeros(nSamples,length(T));

        for i=1:nSamples
            RL_samples(i,:) = wblinv(1-1./T,...
                                     shape(i),...
                                     scale(i));
        end

    otherwise

        error('Unsupported distribution.')

end

end