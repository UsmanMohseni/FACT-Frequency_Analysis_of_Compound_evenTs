function F = computeCDF_Bayes(RL,best_fit,params,X)
%==========================================================================
% Compute Bayesian marginal CDF for every posterior sample
%
% Inputs
% RL       : Nposterior × nT return levels
% best_fit : Distribution
% params   : Posterior parameter cell array
% X        : Time index
%
% Output
% F        : Nposterior × nT marginal CDF
%==========================================================================

switch lower(best_fit)

    case 'gev'

        shape = params{1}(:,X);
        scale = exp(params{2}(:,X));
        mu    = params{3}(:,X);

        nPost = length(shape);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = gevcdf(RL(k,:),...
                            shape(k),...
                            scale(k),...
                            mu(k));
        end

    case 'lognormal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = logncdf(RL(k,:),...
                             mu(k),...
                             sigma(k));
        end

    case 'normal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = normcdf(RL(k,:),...
                             mu(k),...
                             sigma(k));
        end

    case 'ev'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = evcdf(RL(k,:),...
                           mu(k),...
                           sigma(k));
        end

    case 'gamma'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nPost = length(shape);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = gamcdf(RL(k,:),...
                            shape(k),...
                            scale(k));
        end

    case 'weibull'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nPost = length(shape);
        nT = size(RL,2);

        F = zeros(nPost,nT);

        for k=1:nPost
            F(k,:) = wblcdf(RL(k,:),...
                            shape(k),...
                            scale(k));
        end

    otherwise

        error('Unsupported distribution.')

end

end