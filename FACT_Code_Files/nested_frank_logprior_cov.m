
function lp = nested_frank_logprior_cov(beta, p)
% Prior for covariate-dependent nested Frank-Frank coefficients.
%
% beta = [inner slopes, inner intercept, ratio slopes, ratio intercept]
% p    = number of selected covariates
%
% Returns scalar log-prior.

    beta = beta(:)';

    if numel(beta) ~= 2*(p+1) || any(~isfinite(beta))
        lp = -Inf;
        return;
    end

    % Broad Gaussian priors on slopes and intercepts.
    % Covariates should be standardized before fitting.
    mu = zeros(size(beta));
    sd = ones(size(beta))*2;

    % Slightly broader priors for the two intercepts
    sd(p+1) = 5;
    sd(2*p+2) = 5;

    z = (beta-mu)./sd;

    lp = sum(-0.5*z.^2 - log(sd) - 0.5*log(2*pi));
end
