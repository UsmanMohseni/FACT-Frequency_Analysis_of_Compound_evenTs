function F = fitmethis2_Updated_2(data,selected_distributions,varargin)
% FITMETHIS finds best-fitting distribution and includes KS test results.

% Defaults & Storage
dtype = 'cont';
alpha = 0.05;
criterion = 'KS';
output = 'off';

F = struct('name', {}, 'par', [], 'ci', [], 'LL', [], 'aic', [], 'ksstat', [], 'kspval', []);

% Arguments
for j = 1:2:length(varargin)
    string = lower(varargin{j});
    switch string(1:min(4,length(string)))
        case 'dtyp'
            dtype = varargin{j+1};
        case 'alph'
            alpha = varargin{j+1};
        case 'crit'
            criterion = varargin{j+1};
        case 'outp'
            output = varargin{j+1};
        otherwise
            error('Unknown argument name');
    end
end

% Distributions (LP-III added)
Cdist = {'gamma'; 'gev';'gp'; 'lognormal';'weibull';'logistic';'ev';'Normal'};

% =========================
% MAIN LOOP
% =========================
for j = 1:numel(Cdist)

    try
        % =========================
        % 🔴 LP-III (SPECIAL CASE)
        % =========================
       if strcmp(Cdist{j}, 'lpiii')
    
        if any(data <= 0)
            error('LP-III requires positive data');
        end
    
        [D_lp, PD_lp] = LPIIIfitdist(data);
    
        F(j).name = 'lpiii';
        F(j).par  = PD_lp.Params;
        F(j).ci   = PD_lp.paramci;
    
        % ✅ FIXED
        F(j).LL = -D_lp.NLogL;
    
        k = numel(PD_lp.Params);
        F(j).aic = 2*k - 2*F(j).LL;
    
        % ✅ SAFE KS
        [data_sorted, ~] = sort(data);
        cdf_vals = lpiii_cdf(data_sorted, PD_lp.Params);
    
        [~, F(j).kspval, F(j).ksstat] = kstest(data_sorted, "CDF", [data_sorted cdf_vals]);
    
        continue
    end

        % =========================
        % 🔵 NORMAL MLE FITTING
        % =========================
        [phat, pci] = mle(data, 'distribution', Cdist{j}, 'alpha', alpha);

        F(j).name = Cdist{j};
        F(j).par = phat;
        F(j).ci = pci;

        % PDF for LL
        if numel(phat) == 1
            pdfv = pdf(Cdist{j}, data, phat(1));
        elseif numel(phat) == 2
            pdfv = pdf(Cdist{j}, data, phat(1), phat(2));
        else
            pdfv = pdf(Cdist{j}, data, phat(1), phat(2), phat(3));
        end

        F(j).LL = sum(log(pdfv(pdfv > 0 & ~isinf(pdfv))));
        F(j).aic = 2 * numel(phat) - 2 * F(j).LL;

        % =========================
        % KS TEST (FIXED + SORTED)
        % =========================
        [data_sorted, idx] = sort(data);

        switch Cdist{j}
            case 'gamma'
                p = gamfit(data);
                cdf_vals = gamcdf(data_sorted,p(1),p(2));

            case 'gev'
                p = gevfit(data);
                cdf_vals = gevcdf(data_sorted,p(1),p(2),p(3));

            case 'gp'
                p = gpfit(data);
                cdf_vals = gpcdf(data_sorted,p(1),p(2));

            case 'lognormal'
                p = lognfit(data);
                cdf_vals = logncdf(data_sorted,p(1),p(2));

            case 'weibull'
                p = wblfit(data);
                cdf_vals = wblcdf(data_sorted,p(1),p(2));

            case 'Normal'
                p = normfit(data);
                cdf_vals = normcdf(data_sorted,p(1),p(2));

            case 'ev'
                p = evfit(data);
                cdf_vals = evcdf(data_sorted,p(1),p(2));

            case 'logistic'
                pd = fitdist(data,'Logistic');
                cdf_vals = cdf(pd,data_sorted);
        end

        [~, F(j).kspval, F(j).ksstat] = kstest(data_sorted,"CDF",[data_sorted cdf_vals]);

    catch
        % =========================
        % ERROR HANDLING
        % =========================
%         F(j).name = Cdist{j};
%         F(j).par = NaN;
%         F(j).LL = -Inf;
%         F(j).aic = Inf;
%         F(j).ksstat = NaN;
%         F(j).kspval = NaN;

        fprintf('%s distribution not applicable\n', Cdist{j});
    end
end

% =========================
% SORT RESULTS
% =========================
switch criterion
    case 'LL'
        index = sortrows([(1:numel(F))', [F.LL]'], -2);
    case 'AIC'
        index = sortrows([(1:numel(F))', [F.aic]'], 2);
    case 'KS'
        index = sortrows([(1:numel(F))', [F.ksstat]'], 2);
end

F = F(index(:,1));

% =========================
% DISPLAY OUTPUT
% =========================
if strcmp('on', output)
    fprintf('\nName\t\tLL\t\tAIC\t\tKS\t\tp-value\n')
    for j = 1:numel(F)
        fprintf('%10s\t%10.3f\t%10.3f\t%10.3f\t%10.3f\n', ...
            F(j).name, F(j).LL, F(j).aic, F(j).ksstat, F(j).kspval)
    end
end

end
