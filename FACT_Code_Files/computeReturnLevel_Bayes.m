function RL = computeReturnLevel_Bayes(T,best_fit,params,X)
%==========================================================================
% Compute Bayesian return levels for every posterior sample
%
% Inputs
% T        : Return periods (e.g., [2 5 10 25 50 100])
% best_fit : Distribution name
% params   : Posterior parameter cell array
% X        : Time index
%
% Output
% RL       : Nposterior × length(T)
%==========================================================================

switch lower(best_fit)

    case 'gev'

        shape = params{1}(:,X);
        scale = exp(params{2}(:,X));
        mu    = params{3}(:,X);

        nPost = length(shape);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = gevinv(1-1./T,...
                             shape(k),...
                             scale(k),...
                             mu(k));
        end

    case 'lognormal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = logninv(1-1./T,...
                              mu(k),...
                              sigma(k));
        end

    case 'normal'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = norminv(1-1./T,...
                              mu(k),...
                              sigma(k));
        end

    case 'ev'

        mu    = params{1}(:,X);
        sigma = exp(params{2}(:,X));

        nPost = length(mu);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = evinv(1-1./T,...
                            mu(k),...
                            sigma(k));
        end

    case 'gamma'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nPost = length(shape);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = gaminv(1-1./T,...
                             shape(k),...
                             scale(k));
        end

    case 'weibull'

        shape = exp(params{1}(:,X));
        scale = exp(params{2}(:,X));

        nPost = length(shape);
        RL = zeros(nPost,length(T));

        for k=1:nPost
            RL(k,:) = wblinv(1-1./T,...
                             shape(k),...
                             scale(k));
        end

    otherwise

        error('Unsupported distribution.')

end

end