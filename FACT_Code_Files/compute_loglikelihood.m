function logL = compute_loglikelihood(data, params, dist_name)

n = length(data);
logL_vals = zeros(n,1);

for i = 1:n
    
    param = params(min(i,size(params,1)),:); % handles constant or time-varying
    
    switch lower(dist_name)
        
        case {'gev','ev'}
            mu    = param(1);
            sigma = param(2);
            xi    = param(3);
            pdf_val = gevpdf(data(i), xi, sigma, mu);
            
        case 'weibull'
            A = param(1);
            B = param(2);
            pdf_val = wblpdf(data(i), A, B);
            
        case 'gamma'
            a = param(1);
            b = param(2);
            pdf_val = gampdf(data(i), a, b);
            
        case 'lognormal'
            mu = param(1);
            sigma = param(2);
            pdf_val = lognpdf(data(i), mu, sigma);
            
        case 'normal'
            mu = param(1);
            sigma = param(2);
            pdf_val = normpdf(data(i), mu, sigma);
            
        otherwise
            error('Unsupported distribution');
    end
    
    % Avoid log(0)
    pdf_val = max(pdf_val,1e-10);
    
    logL_vals(i) = log(pdf_val);
end

logL = sum(logL_vals);

end