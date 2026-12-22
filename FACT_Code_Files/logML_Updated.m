function logML = logML_Updated(para, Covariate, AMS, Model_type, best_fit)

warning('off','all');

AMS1 = AMS';
AMS  = AMS1(:)';
np   = size(Covariate,2);
n    = np;

%% ======================================================
%  POSTERIOR LOG-LIKELIHOOD SAMPLES  (sam_L)
%% ======================================================

switch lower(best_fit)

% ======================================================
% ===================== GEV ============================
% ======================================================
case 'gev'

    if strcmp(Model_type{2,1},'Stationary') && strcmp(Model_type{3,1},'Stationary')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = repmat(para(:,2),1,length(AMS));
        x_mu    = repmat(para(:,3),1,length(AMS));

    elseif strcmp(Model_type{2,1},'Stationary') && strcmp(Model_type{3,1},'Non-Stationary Trend')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = repmat(para(:,2),1,length(AMS));
        x_mu    = para(:,3:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{2,1},'Non-Stationary Trend') && strcmp(Model_type{3,1},'Stationary')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = para(:,2:np+1)*Covariate' + para(:,np+2);
        x_mu    = repmat(para(:,end),1,length(AMS));

    else
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = para(:,2:np+1)*Covariate' + para(:,np+2);
        x_mu    = para(:,np+3:end-1)*Covariate' + para(:,end);
    end

    sigma = max(exp(x_sigma),1e-1);
    AMS1  = repmat(AMS, size(para,1), 1);

    pdfv = gevpdf(AMS1, x_k, sigma, x_mu);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== GAMMA ==========================
% ======================================================
case 'gamma'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        x_k     = para(:,1:np)*Covariate' + para(:,np+1);
        x_sigma = repmat(para(:,end),1,length(AMS));

    else
        x_k     = para(:,1:np)*Covariate' + para(:,np+1);
        x_sigma = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    a = max(exp(x_k), 1e-3);
    b = max(exp(x_sigma), 1e-3);

    AMS1 = repmat(AMS, size(para,1), 1);
    pdfv = gampdf(AMS1, a, b);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== GP =============================
% ======================================================
case 'gp'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        x_k     = repmat(para(:,1),1,length(AMS));
        x_sigma = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        x_k     = para(:,1:np)*Covariate' + para(:,np+1);
        x_sigma = repmat(para(:,end),1,length(AMS));

    else
        x_k     = para(:,1:np)*Covariate' + para(:,np+1);
        x_sigma = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    sigma = max(exp(x_sigma),1e-1);

    AMS1 = repmat(AMS, size(para,1), 1);
    pdfv = gppdf(AMS1, x_k, sigma);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== LOGNORMAL ======================
% ======================================================
case 'lognormal'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = repmat(para(:,end),1,length(AMS));

    else
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    s    = max(exp(log_s),1e-2);
    AMS1 = repmat(AMS, size(para,1), 1);

    pdfv = lognpdf(AMS1, mu, s);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== NORMAL =========================
% ======================================================
case 'normal'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = repmat(para(:,end),1,length(AMS));

    else
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    s    = max(exp(log_s),1e-2);
    AMS1 = repmat(AMS, size(para,1), 1);

    pdfv = normpdf(AMS1, mu, s);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== EV =============================
% ======================================================
case 'ev'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = repmat(para(:,end),1,length(AMS));

    else
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    s    = max(exp(log_s),1e-2);
    AMS1 = repmat(AMS, size(para,1), 1);

    pdfv = evpdf(AMS1, mu, s);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== WEIBULL ========================
% ======================================================
case 'weibull'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        a       = repmat(para(:,1),1,length(AMS));
        log_b   = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        a       = repmat(para(:,1),1,length(AMS));
        log_b   = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        a       = para(:,1:np)*Covariate' + para(:,np+1);
        log_b   = repmat(para(:,end),1,length(AMS));

    else
        a       = para(:,1:np)*Covariate' + para(:,np+1);
        log_b   = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    a    = max(exp(a),1e-3);
    b    = max(exp(log_b),1e-3);
    AMS1 = repmat(AMS, size(para,1), 1);

    pdfv = wblpdf(AMS1, a, b);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

% ======================================================
% ===================== LOGISTIC =======================
% ======================================================
case 'logistic'

    if strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Stationary')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = repmat(para(:,2),1,length(AMS));

    elseif strcmp(Model_type{1,1},'Stationary') && strcmp(Model_type{2,1},'Non-Stationary Trend')
        mu      = repmat(para(:,1),1,length(AMS));
        log_s   = para(:,2:end-1)*Covariate' + para(:,end);

    elseif strcmp(Model_type{1,1},'Non-Stationary Trend') && strcmp(Model_type{2,1},'Stationary')
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = repmat(para(:,end),1,length(AMS));

    else
        mu      = para(:,1:np)*Covariate' + para(:,np+1);
        log_s   = para(:,np+2:end-1)*Covariate' + para(:,end);
    end

    s    = max(exp(log_s),1e-2);
    AMS1 = repmat(AMS, size(para,1), 1);

    z    = (AMS1 - mu)./s;
    pdfv = exp(-z) ./ (s .* (1 + exp(-z)).^2);
    pdfv = max(pdfv, 1e-300);

    non_xx2 = log(pdfv);
    sam_L   = sum(non_xx2, 2);

otherwise
    error('Unsupported distribution: %s', best_fit);
end

%% ======================================================
%  LOG-SUM-EXP MARGINAL LIKELIHOOD
%% ======================================================

m     = max(sam_L);
logML = m + log(mean(exp(sam_L - m)));

warning('on','all');

end
