function F = computeCDF(RL, best_fit, params, X)
% Computes marginal CDF for given return levels
shape = params{1}; scale_t = params{2};
switch best_fit
    case 'gev'
        mu = params{3};
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        mu = mean(mu(:, X));
        F = gevcdf(RL, shape, exp(scale_t), mu);
    case 'gp'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        F = gpcdf(RL, shape, exp(scale_t));
    case 'lognormal'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        F = logncdf(RL, shape, exp(scale_t));
    case 'normal'
    shape = mean(shape(:, X));
    scale_t = mean(scale_t(:, X));
    F = normcdf(RL, shape, exp(scale_t));
    case 'ev'
    shape = mean(shape(:, X));
    scale_t = mean(scale_t(:, X));
    F = evcdf(RL, shape, exp(scale_t));
    case 'gamma'
        shape = mean(shape(:, X));
        scale_t = mean(scale_t(:, X));
        F = gamcdf(RL, exp(shape), exp(scale_t));
    case 'weibull'
    shape = mean(shape(:, X));
    scale_t = mean(scale_t(:, X));
    F = wblcdf(RL, exp(shape), exp(scale_t));
end
end
