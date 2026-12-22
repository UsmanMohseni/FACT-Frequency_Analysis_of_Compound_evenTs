function lp = nested_frank_logprior_ns(beta)
% Gaussian prior on four nonstationary regression coefficients.

beta = beta(:);

if numel(beta) ~= 4 || any(~isfinite(beta))
    lp = -Inf;
    return;
end

mu = zeros(4,1);
sd = [5; 2; 5; 2];

z = (beta-mu)./sd;
lp = sum(-0.5*z.^2 - log(sd) - 0.5*log(2*pi));
end