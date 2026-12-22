function [H, p_value, LR, dof, L0, L1] = ...
    likeratio_switchstyle_Updated( ...
        sta_para, nonpara, AMS, Covariate, ...
        Model_type_sta, Model_type_ns, best_fit)

warning('off','all');

AMS = AMS(:)';
np  = size(Covariate,2);
T   = length(AMS);

%% =========================================================
%  STATIONARY LOG-LIKELIHOOD (DIC-style)
%% =========================================================

avg_sta = mean(sta_para,1);

switch best_fit

    case 'gev'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        x_mu    = repmat(avg_sta(3),1,T);
        logpdf0 = log(gevpdf(AMS, x_k, exp(x_sigma), x_mu));

    case 'gamma'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(gampdf(AMS, exp(x_k), exp(x_sigma)));

    case 'gp'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(gppdf(AMS, x_k, exp(x_sigma)));

    case 'lognormal'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(lognpdf(AMS, x_k, exp(x_sigma)));

    case 'normal'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(normpdf(AMS, x_k, exp(x_sigma)));

    case 'ev'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(evpdf(AMS, x_k, exp(x_sigma)));

    case 'weibull'
        x_k     = repmat(avg_sta(1),1,T);
        x_sigma = repmat(avg_sta(2),1,T);
        logpdf0 = log(wblpdf(AMS, exp(x_k), exp(x_sigma)));

    case 'logistic'
        mu    = repmat(avg_sta(1),1,T);
        log_s = repmat(avg_sta(2),1,T);
        s     = exp(log_s);
        z     = (AMS - mu)./s;
        logpdf0 = -log(s) - z - 2*log1p(exp(-z));

end

logpdf0(~isfinite(logpdf0)) = -1e10;
L0 = sum(logpdf0);


%% =========================================================
%  NONSTATIONARY LOG-LIKELIHOOD (DIC-style)
%% =========================================================

avg_ns = mean(nonpara,1);

switch best_fit

    case 'gev'

        x_k = repmat(avg_ns(1),1,T);

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(2:np+1)*Covariate' + avg_ns(np+2);
            idx2 = np+2;
        else
            x_sigma = repmat(avg_ns(2),1,T);
            idx2 = 2;
        end

        if strcmp(Model_type_ns{3,1},'Non-Stationary Trend')
            x_mu = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_mu = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(gevpdf(AMS, x_k, exp(x_sigma), x_mu));


    case 'gamma'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(gampdf(AMS, exp(x_k), exp(x_sigma)));


    case 'gp'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(gppdf(AMS, x_k, exp(x_sigma)));


    case 'lognormal'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(lognpdf(AMS, x_k, exp(x_sigma)));


    case 'normal'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(normpdf(AMS, x_k, exp(x_sigma)));


    case 'ev'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(evpdf(AMS, x_k, exp(x_sigma)));


    case 'weibull'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            x_k = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            x_k = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            x_sigma = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            x_sigma = repmat(avg_ns(end),1,T);
        end

        logpdf1 = log(wblpdf(AMS, exp(x_k), exp(x_sigma)));


    case 'logistic'

        if strcmp(Model_type_ns{1,1},'Non-Stationary Trend')
            mu = avg_ns(1:np)*Covariate' + avg_ns(np+1);
            idx2 = np+1;
        else
            mu = repmat(avg_ns(1),1,T);
            idx2 = 1;
        end

        if strcmp(Model_type_ns{2,1},'Non-Stationary Trend')
            log_s = avg_ns(idx2+1:end-1)*Covariate' + avg_ns(end);
        else
            log_s = repmat(avg_ns(end),1,T);
        end

        s = exp(log_s);
        z = (AMS - mu)./s;
        logpdf1 = -log(s) - z - 2*log1p(exp(-z));

end

logpdf1(~isfinite(logpdf1)) = -1e10;
L1 = sum(logpdf1);


%% =========================================================
%  LR TEST
%% =========================================================

dof = size(nonpara,2) - size(sta_para,2);
dof = max(1, dof);

LR = -2 * (L0 - L1);

p_value = 1 - chi2cdf(LR, dof);
crit    = chi2inv(0.95, dof);

H = LR > crit;

warning('on','all');

end
