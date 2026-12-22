function F = fitmethis2_Updated_2_New(data,selected_distributions,varargin)
% FITMETHIS finds best-fitting distribution and includes:
% LL, AIC, AICc, BIC, KS statistic and KS p-value

%% Defaults & Storage
dtype = 'cont';
alpha = 0.05;
criterion = 'KS';
output = 'off';

F = struct('name', {}, 'par', [], 'ci', [], ...
           'LL', [], 'aic', [], 'aicc', [], 'bic', [], ...
           'ksstat', [], 'kspval', []);


%% Arguments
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

%% Sample size
n = length(data);

%% Distributions
Cdist = {'gamma';'gev';'gp';'lognormal';...
         'weibull';'logistic';'ev';...
         'normal';'lpiii'};

for j = 1:numel(Cdist)

    F(j).name   = Cdist{j};
    F(j).par    = NaN;
    F(j).ci     = NaN;
    F(j).LL     = NaN;
    F(j).aic    = NaN;
    F(j).aicc   = NaN;
    F(j).bic    = NaN;
    F(j).ksstat = NaN;
    F(j).kspval = NaN;

end

%% =========================
% MAIN LOOP
% ==========================
for j = 1:numel(Cdist)

    try

        % =========================================================
        % LP-III SPECIAL CASE
        % =========================================================
        if strcmp(Cdist{j},'lpiii')

            if any(data <= 0)
                error('LP-III requires positive data');
            end

            [D_lp,PD_lp] = LPIIIfitdist(data);

            F(j).name = 'lpiii';
            F(j).par  = PD_lp.Params;
            F(j).ci   = PD_lp.paramci;

            % Log-likelihood
            F(j).LL = -D_lp.NLogL;

            % Number of parameters
            k = numel(PD_lp.Params);

            % AIC
            F(j).aic = 2*k - 2*F(j).LL;

            % AICc
            if (n-k-1) > 0
                F(j).aicc = F(j).aic + ...
                    (2*k*(k+1))/(n-k-1);
            else
                F(j).aicc = NaN;
            end

            % BIC
            F(j).bic = k*log(n) - 2*F(j).LL;

            % KS Test
            data_sorted = sort(data);

            cdf_vals = lpiii_cdf(data_sorted,PD_lp.Params);

            [~,F(j).kspval,F(j).ksstat] = ...
                kstest(data_sorted,...
                'CDF',[data_sorted cdf_vals]);

            continue
        end

        % =========================================================
        % MLE FITTING
        % =========================================================
        [phat,pci] = mle(data,...
                         'distribution',Cdist{j},...
                         'alpha',alpha);

        F(j).name = Cdist{j};
        F(j).par  = phat;
        F(j).ci   = pci;

        % =========================================================
        % PDF for Log-Likelihood
        % =========================================================
        if numel(phat)==1

            pdfv = pdf(Cdist{j},data,...
                      phat(1));

        elseif numel(phat)==2

            pdfv = pdf(Cdist{j},data,...
                      phat(1),phat(2));

        else

            pdfv = pdf(Cdist{j},data,...
                      phat(1),phat(2),phat(3));
        end

        pdfv = pdfv(pdfv>0 & isfinite(pdfv));

        F(j).LL = sum(log(pdfv));

        k = numel(phat);

        % =========================================================
        % Information Criteria
        % =========================================================
        F(j).aic = 2*k - 2*F(j).LL;

        if (n-k-1) > 0
            F(j).aicc = F(j).aic + ...
                (2*k*(k+1))/(n-k-1);
        else
            F(j).aicc = NaN;
        end

        F(j).bic = k*log(n) - 2*F(j).LL;

        % =========================================================
        % KS TEST
        % =========================================================
        data_sorted = sort(data);

        switch Cdist{j}

            case 'gamma'

                p = gamfit(data);
                cdf_vals = gamcdf(data_sorted,...
                                  p(1),p(2));

            case 'gev'

                p = gevfit(data);
                cdf_vals = gevcdf(data_sorted,...
                                  p(1),p(2),p(3));

            case 'gp'

                p = gpfit(data);
                cdf_vals = gpcdf(data_sorted,...
                                 p(1),p(2));

            case 'lognormal'

                p = lognfit(data);
                cdf_vals = logncdf(data_sorted,...
                                   p(1),p(2));

            case 'weibull'

                p = wblfit(data);
                cdf_vals = wblcdf(data_sorted,...
                                  p(1),p(2));

            case 'normal'

                p = normfit(data);
                cdf_vals = normcdf(data_sorted,...
                                   p(1),p(2));

            case 'ev'

                p = evfit(data);
                cdf_vals = evcdf(data_sorted,...
                                 p(1),p(2));

            case 'logistic'

                pd = fitdist(data,'Logistic');
                cdf_vals = cdf(pd,data_sorted);
        end

        [~,F(j).kspval,F(j).ksstat] = ...
            kstest(data_sorted,...
            'CDF',[data_sorted cdf_vals]);

   catch ME

    % Create placeholder entry so dimensions remain consistent
    F(j).name   = Cdist{j};

    F(j).par    = NaN;
    F(j).ci     = NaN;

    F(j).LL     = NaN;
    F(j).aic    = NaN;
    F(j).aicc   = NaN;
    F(j).bic    = NaN;

    F(j).ksstat = NaN;
    F(j).kspval = NaN;

    fprintf('%s distribution not applicable\n',Cdist{j});
    fprintf('%s\n',ME.message);

end

end


%% =========================
%% =========================
% SORT RESULTS
% =========================

LLvec   = [F.LL]';
AICvec  = [F.aic]';
AICcvec = [F.aicc]';
BICvec  = [F.bic]';
KSvec   = [F.ksstat]';

switch upper(criterion)

    case 'LL'

        % Failed fits go to bottom
        LLvec(isnan(LLvec)) = -Inf;

        index = sortrows([(1:numel(F))' LLvec],-2);

    case 'AIC'

        % Failed fits go to bottom
        AICvec(isnan(AICvec)) = Inf;

        index = sortrows([(1:numel(F))' AICvec],2);

    case 'AICC'

        % Failed fits go to bottom
        AICcvec(isnan(AICcvec)) = Inf;

        index = sortrows([(1:numel(F))' AICcvec],2);

    case 'BIC'

        % Failed fits go to bottom
        BICvec(isnan(BICvec)) = Inf;

        index = sortrows([(1:numel(F))' BICvec],2);

    case 'KS'

        % Failed fits go to bottom
        KSvec(isnan(KSvec)) = Inf;

        index = sortrows([(1:numel(F))' KSvec],2);

    otherwise

        error('Unknown criterion');

end

F = F(index(:,1));

%% =========================
% DISPLAY OUTPUT
% ==========================
if strcmpi(output,'on')

    fprintf('\n');
    fprintf('---------------------------------------------------------------\n');
    fprintf('Distribution Ranking Based on %s\n',upper(criterion));
    fprintf('---------------------------------------------------------------\n');

    fprintf('%-12s %-10s %-10s %-10s %-10s %-10s %-10s\n',...
        'Name','LL','AIC','AICc','BIC','KS','p-value');

    for j = 1:numel(F)

    fprintf('%-12s %-10.3f %-10.3f %-10.3f %-10.3f %-10.3f %-10.3f\n',...
        F(j).name,...
        F(j).LL,...
        F(j).aic,...
        F(j).aicc,...
        F(j).bic,...
        F(j).ksstat,...
        F(j).kspval);

end

    fprintf('---------------------------------------------------------------\n');

end

end

