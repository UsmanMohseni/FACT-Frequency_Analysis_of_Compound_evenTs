function F = fitmethis2_Updated_2_New1(data, selected_distributions, varargin)
%% Default settings
dtype = 'cont';
alpha = 0.05;
criterion = 'KS';
output = 'off';

%% Read optional inputs
for i = 1:2:length(varargin)
    switch lower(varargin{i})
        case 'dtype'
            dtype = varargin{i+1};
        case 'alpha'
            alpha = varargin{i+1};
        case 'criterion'
            criterion = varargin{i+1};
        case 'output'
            output = varargin{i+1};
    end
end

%% Prepare input data
data = data(:);
data = data(isfinite(data));
n = length(data);
if n < 5
    error('At least five valid observations are required.');
end
data_sorted = sort(data);

%% Available distributions
AllDist = {'gamma'; 'gev'; 'gp'; 'lognormal'; ...
           'weibull'; 'logistic'; 'ev'; 'normal'; 'lpiii'};

%% Select distributions
if nargin < 2 || isempty(selected_distributions)
    Cdist = AllDist;
else
    if ischar(selected_distributions) || isstring(selected_distributions)
        selected_distributions = cellstr(selected_distributions);
    end
    selected_distributions = cellfun(@lower, ...
        selected_distributions(:), 'UniformOutput', false);
    Cdist = AllDist(ismember(AllDist, selected_distributions));
    if isempty(Cdist)
        error('No valid distributions selected.');
    end
end

%% Initialize output structure
F = struct('name', {}, 'par', {}, 'ci', {}, ...
           'LL', {}, 'aic', {}, 'aicc', {}, ...
           'bic', {}, 'ksstat', {}, 'kspval', {});

%% Fit distributions
for j = 1:length(Cdist)
    dist = Cdist{j};
    try
        %% Fit distribution
        switch dist
            %----------------------------------------------------------
            % NORMAL DISTRIBUTION - Direct maximum-likelihood estimation
            %----------------------------------------------------------
            case 'normal'
                mu = mean(data);
                % MLE estimate of standard deviation
                sigma = sqrt(mean((data - mu).^2));
                if sigma <= 0 || ~isfinite(sigma)
                    error('Invalid Normal distribution scale parameter.');
                end
                phat = [mu sigma];
                % Confidence intervals
                pci = normfit(data, alpha);
                % PDF and CDF
                pdfv = normpdf(data, mu, sigma);
                cdf_vals = normcdf(data_sorted, mu, sigma);

            %----------------------------------------------------------
            % LOG-PEARSON TYPE III DISTRIBUTION (Updated Class Integration)
            %----------------------------------------------------------
            case 'lpiii'
                [D_lp, PD_lp] = LPIIIfitdist(data);
                
                % Extract parameters
                if isprop(PD_lp, 'Params') || isfield(PD_lp, 'Params')
                    phat = PD_lp.Params;
                elseif isprop(PD_lp, 'gamma1')
                    phat = [PD_lp.gamma1, PD_lp.sigma, PD_lp.mu];
                else
                    error('Unable to retrieve LP-III parameters from fit object.');
                end
                
                % Extract parameter confidence intervals
                if isprop(PD_lp, 'paramci') || isfield(PD_lp, 'paramci')
                    pci = PD_lp.paramci;
                else
                    pci = [NaN, NaN];
                end
                
                % Retrieve Log-Likelihood
                LL = -D_lp.NLogL;
                
                % Calculate CDF values using class method or local fallback
                if ismethod(PD_lp, 'cdf')
                    cdf_vals = PD_lp.cdf(data_sorted);
                elseif exist('lpiii_cdf', 'file') == 2
                    cdf_vals = lpiii_cdf(data_sorted, phat);
                else
                    error('No CDF computation method available for LP-III.');
                end
                
                % Information criteria
                k = length(phat);
                aic = 2*k - 2*LL;
                if (n - k - 1) > 0
                    aicc = aic + (2*k*(k+1))/(n - k - 1);
                else
                    aicc = Inf;
                end
                bic = k*log(n) - 2*LL;
                
                % KS Test
                cdf_vals = min(max(cdf_vals(:), 0), 1);
                [~, pval, ksstat] = kstest(data, 'CDF', [data_sorted cdf_vals]);
                
                % Store outputs and continue loop
                F(j).name = dist;
                F(j).par = phat;
                F(j).ci = pci;
                F(j).LL = LL;
                F(j).aic = aic;
                F(j).aicc = aicc;
                F(j).bic = bic;
                F(j).ksstat = ksstat;
                F(j).kspval = pval;
                continue;

            %----------------------------------------------------------
            % LOGISTIC DISTRIBUTION
            %----------------------------------------------------------
            case 'logistic'
                pd = fitdist(data, 'Logistic');
                phat = [pd.mu pd.sigma];
                pci = paramci(pd, 'Alpha', alpha);
                pdfv = pdf(pd, data);
                cdf_vals = cdf(pd, data_sorted);

            %----------------------------------------------------------
            % OTHER DISTRIBUTIONS
            %----------------------------------------------------------
            otherwise
                [phat, pci] = mle(data, ...
                    'distribution', dist, ...
                    'alpha', alpha);
                switch dist
                    case 'gamma'
                        pdfv = gampdf(data, phat(1), phat(2));
                        cdf_vals = gamcdf(data_sorted, phat(1), phat(2));
                    case 'gev'
                        pdfv = gevpdf(data, phat(1), phat(2), phat(3));
                        cdf_vals = gevcdf(data_sorted, phat(1), phat(2), phat(3));
                    case 'gp'
                        pdfv = gppdf(data, phat(1), phat(2));
                        cdf_vals = gpcdf(data_sorted, phat(1), phat(2));
                    case 'lognormal'
                        pdfv = lognpdf(data, phat(1), phat(2));
                        cdf_vals = logncdf(data_sorted, phat(1), phat(2));
                    case 'weibull'
                        pdfv = wblpdf(data, phat(1), phat(2));
                        cdf_vals = wblcdf(data_sorted, phat(1), phat(2));
                    case 'ev'
                        pdfv = evpdf(data, phat(1), phat(2));
                        cdf_vals = evcdf(data_sorted, phat(1), phat(2));
                end
        end

        %% Calculate log-likelihood for standard distributions
        pdfv = pdfv(:);
        if any(pdfv <= 0) || any(~isfinite(pdfv))
            error('Invalid PDF values for this distribution.');
        end
        LL = sum(log(pdfv));

        %% Information criteria
        k = length(phat);
        aic = 2*k - 2*LL;
        if n - k - 1 > 0
            aicc = aic + (2*k*(k+1))/(n - k - 1);
        else
            aicc = Inf;
        end
        bic = k*log(n) - 2*LL;

        %% Kolmogorov-Smirnov test
        cdf_vals = min(max(cdf_vals(:), 0), 1);
        [~, pval, ksstat] = kstest(data, 'CDF', [data_sorted cdf_vals]);

        %% Store results
        F(j).name = dist;
        F(j).par = phat;
        F(j).ci = pci;
        F(j).LL = LL;
        F(j).aic = aic;
        F(j).aicc = aicc;
        F(j).bic = bic;
        F(j).ksstat = ksstat;
        F(j).kspval = pval;

    catch ME
        fprintf('%s distribution not applicable: %s\n', dist, ME.message);
        F(j).name = dist;
        F(j).par = NaN;
        F(j).ci = NaN;
        F(j).LL = -Inf;
        F(j).aic = Inf;
        F(j).aicc = Inf;
        F(j).bic = Inf;
        F(j).ksstat = Inf;
        F(j).kspval = 0;
    end
end

%% Sort distributions according to selected criterion
switch upper(criterion)
    case 'LL'
        sort_values = -[F.LL];
    case 'AIC'
        sort_values = [F.aic];
    case 'AICC'
        sort_values = [F.aicc];
    case 'BIC'
        sort_values = [F.bic];
    case 'KS'
        sort_values = [F.ksstat];
    otherwise
        error('Invalid criterion. Use LL, AIC, AICc, BIC, or KS.');
end

[~, sort_idx] = sort(sort_values);
F = F(sort_idx);

%% Display results
if strcmpi(output, 'on')
    fprintf('\nDistribution fitting results\n');
    fprintf('---------------------------------------------------------------\n');
    fprintf('%-12s %-12s %-12s %-12s %-12s\n', ...
        'Distribution', 'LogLik', 'AIC', 'AICc', 'BIC');
    fprintf('---------------------------------------------------------------\n');
    for j = 1:length(F)
        fprintf('%-12s %-12.3f %-12.3f %-12.3f %-12.3f\n', ...
            F(j).name, F(j).LL, F(j).aic, F(j).aicc, F(j).bic);
    end
    fprintf('---------------------------------------------------------------\n');
    fprintf('Best-fitting distribution based on %s: %s\n', ...
        criterion, F(1).name);
end
end
