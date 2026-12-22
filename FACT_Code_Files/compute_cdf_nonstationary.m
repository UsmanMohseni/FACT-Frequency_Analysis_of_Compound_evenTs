

    function U = compute_cdf_nonstationary(X, param, dist)

% Fix orientation
if size(param,1) < size(param,2)
    param = param';
end

switch lower(dist)

    case 'gev'
        U = gevcdf(X, param(:,1), param(:,2), param(:,3));

    case 'normal'
        U = normcdf(X, param(:,1), param(:,2));

    case 'lognormal'
        U = normcdf(X, param(:,1), param(:,2));

    case 'gamma'
        U = gamcdf(X, param(:,1), param(:,2));

    otherwise
        error('Distribution not supported')

end

end