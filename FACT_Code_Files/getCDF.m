function u = getCDF(x, param, dist_name)

switch lower(dist_name)
    
    case {'gev','ev'}
        mu    = param(1);
        sigma = param(2);
        xi    = param(3);
        u = gevcdf(x, xi, sigma, mu);
        
    case 'weibull'
        A = param(1);
        B = param(2);
        u = wblcdf(x, A, B);
        
    case 'gamma'
        a = param(1);
        b = param(2);
        u = gamcdf(x, a, b);
        
    case 'lognormal'
        mu = param(1);
        sigma = param(2);
        u = logncdf(x, mu, sigma);
        
    case 'normal'
        mu = param(1);
        sigma = param(2);
        u = normcdf(x, mu, sigma);
        
    otherwise
        error('Unsupported distribution');
end

% Avoid 0 and 1
u = max(min(u,1-1e-6),1e-6);

end

