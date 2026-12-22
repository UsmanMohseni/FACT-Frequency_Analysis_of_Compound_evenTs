function U = PIT_univariate(data, params, dist_name)

n = length(data);
U = zeros(n,1);

for i = 1:n
    
    switch lower(dist_name)
        
        case {'gev','ev'}   % Extreme Value (GEV)
            mu    = params(i,1);
            sigma = params(i,2);
            xi    = params(i,3);
            U(i)  = gevcdf(data(i), xi, sigma, mu);
            
        case 'weibull'
            A = params(i,1);   % scale
            B = params(i,2);   % shape
            U(i) = wblcdf(data(i), A, B);
            
        case 'gamma'
            a = params(i,1);
            b = params(i,2);
            U(i) = gamcdf(data(i), a, b);
            
        case 'lognormal'
            mu = params(i,1);
            sigma = params(i,2);
            U(i) = logncdf(data(i), mu, sigma);
            
        case 'normal'
            mu = params(i,1);
            sigma = params(i,2);
            U(i) = normcdf(data(i), mu, sigma);
            
        otherwise
            error('Distribution not supported');
    end
end

% Avoid exact 0 or 1 (important for copula & log)
U(U<=0) = 1e-6;
U(U>=1) = 1-1e-6;

end