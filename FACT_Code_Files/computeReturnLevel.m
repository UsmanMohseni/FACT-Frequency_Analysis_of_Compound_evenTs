

function RL = computeReturnLevel(T, best_fit, params, X)



% Computes univariate return levels for given return periods
shape = params{1}; scale_t = params{2};
switch best_fit
    case 'gev'
        mu = params{3};
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        mu = mean(mu(:, X));
        RL = gevinv(1-1./T, shape, exp(scale_t), mu);
    case 'gp'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        RL = gpinv(1-1./T, shape, exp(scale_t));
    case 'lognormal'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        RL = logninv(1-1./T, shape, exp(scale_t));
    case 'gamma'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        RL = gaminv(1-1./T, exp(shape), exp(scale_t));
end
end

