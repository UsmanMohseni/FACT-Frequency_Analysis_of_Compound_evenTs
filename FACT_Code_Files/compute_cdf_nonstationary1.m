function U = compute_cdf_nonstationary1(X, param, dist)

% Fix orientation automatically
if size(param,1) < size(param,2)
    param = param';
end

switch lower(dist)

    case 'gev'
        U = gevcdf(X, param(:,1), exp(param(:,2)), param(:,3));

    case 'gp'
        U = gpcdf(X, param(:,1), exp(param(:,2)));

    case 'gamma'
        U = gamcdf(X, exp(param(:,1)), exp(param(:,2)));

    case 'weibull'
        U = wblcdf(X, exp(param(:,1)), exp(param(:,2)));

    case 'lognormal'
        U = logncdf(X, param(:,1), exp(param(:,2)));

    case 'normal'
        U = normcdf(X, param(:,1), exp(param(:,2)));

    case 'ev'
        U = evcdf(X, param(:,1), exp(param(:,2)));        
    otherwise
        error('Distribution not supported')

end

end