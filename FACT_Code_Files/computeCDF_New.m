function F_all = computeCDF_New(RL_all, best_fit, params, X)
%==========================================================================
% Computes marginal CDF for every posterior sample
%
% INPUTS
%   RL_all   : Return levels for all posterior samples
%              (Nsamples × NReturnPeriods)
%   best_fit : Distribution name
%   params   : Posterior parameter samples
%   X        : Time index
%
% OUTPUT
%   F_all    : Posterior CDF values
%              (Nsamples × NReturnPeriods)
%==========================================================================

Ns = size(RL_all,1);

F_all = zeros(size(RL_all));

switch lower(best_fit)

    case 'gev'

        shape = params{1}(:,X);
        scale = exp(params{2}(:,X));
        mu    = params{3}(:,X);

        for i = 1:Ns

            F_all(i,:) = gevcdf(RL_all(i,:),...
                                shape(i),...
                                scale(i),...
                                mu(i));

        end

    case 'gp'

        shape = exp(params{1}(:,X));
        scale = params{2}(:,X);

        for i = 1:Ns

            F_all(i,:) = gpcdf(RL_all(i,:),...
                               shape(i),...
                               scale(i));

        end

    case 'lognormal'

        mu = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        for i = 1:Ns

            F_all(i,:) = logncdf(RL_all(i,:),...
                                 mu(i),...
                                 sigma(i));

        end

    case 'normal'

        mu = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        for i = 1:Ns

            F_all(i,:) = normcdf(RL_all(i,:),...
                                 mu(i),...
                                 sigma(i));

        end

    case 'ev'

        mu = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        for i = 1:Ns

            F_all(i,:) = evcdf(RL_all(i,:),...
                               mu(i),...
                               sigma(i));

        end

    case 'gamma'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        for i = 1:Ns

            F_all(i,:) = gamcdf(RL_all(i,:),...
                                shape(i),...
                                scale(i));

        end

    case 'weibull'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        for i = 1:Ns

            F_all(i,:) = wblcdf(RL_all(i,:),...
                                shape(i),...
                                scale(i));

        end

end

end