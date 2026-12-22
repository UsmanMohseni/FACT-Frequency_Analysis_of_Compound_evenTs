function X = inverseCDF(u,best_fit,params,Year)

switch lower(best_fit)

    case 'gev'

        shape = mean(params{1}(:,Year));
        scale = exp(mean(params{2}(:,Year)));
        mu    = mean(params{3}(:,Year));

        X = gevinv(u,shape,scale,mu);

    case 'lognormal'

        mu    = mean(params{1}(:,Year));
        sigma = exp(mean(params{2}(:,Year)));

        X = logninv(u,mu,sigma);

    case 'gamma'

        a = exp(mean(params{1}(:,Year)));
        b = exp(mean(params{2}(:,Year)));

        X = gaminv(u,a,b);

    case 'normal'

        mu = mean(params{1}(:,Year));
        sd = exp(mean(params{2}(:,Year)));

        X = norminv(u,mu,sd);

    case 'ev'

        mu = mean(params{1}(:,Year));
        sd = exp(mean(params{2}(:,Year)));

        X = evinv(u,mu,sd);

    case 'weibull'

        A = exp(mean(params{1}(:,Year)));
        B = exp(mean(params{2}(:,Year)));

        X = wblinv(u,A,B);

    otherwise

        error('Unknown marginal.')

end

end