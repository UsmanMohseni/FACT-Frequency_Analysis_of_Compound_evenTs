function sim = generate_samples(dist_name, params, Nsim)

switch lower(dist_name)

    case 'gev'
        k     = params(1);
        sigma = params(2);
        mu    = params(3);
        sim = gevrnd(k, sigma, mu, [1 Nsim]);

    case 'gamma'
        a = params(1);
        b = params(2);
        sim = gamrnd(a, b, [1 Nsim]);

    case 'lognormal'
        mu = params(1);
        sigma = params(2);
        sim = lognrnd(mu, sigma, [1 Nsim]);

    case 'normal'
        mu = params(1);
        sigma = params(2);
        sim = normrnd(mu, sigma, [1 Nsim]);

    case 'weibull'
        A = params(1);
        B = params(2);
        sim = wblrnd(A, B, [1 Nsim]);

    otherwise
        error('Distribution not supported');
end

end