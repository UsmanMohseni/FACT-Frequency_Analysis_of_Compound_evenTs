function logL = log_likelihood_copula1(int_var, Model_type, var1, var2, Covariate)
% LOG_LIKELIHOOD_COPULA1
% Computes log-likelihood for stationary or covariate-dependent (non-stationary) Frank copula.
%
% Inputs:
%   int_var    - estimated copula parameters (vector of parameters)
%   Model_type - string or cell, e.g., {'Stationary'} or {'Non-Stationary Trend'}
%   var1, var2 - marginal variables (numeric vectors)
%   Covariate  - optional covariate(s) for non-stationary case
%
% Output:
%   logL - mean log-likelihood across all observations

    % === Convert Model_type safely ===
    if iscell(Model_type)
        Model_type = strtrim(Model_type{1});
    else
        Model_type = strtrim(Model_type);
    end
    Model_type = lower(Model_type);

    % === Convert marginals to uniform scale ===
    u = ksdensity(var1, var1, 'function', 'cdf');
    v = ksdensity(var2, var2, 'function', 'cdf');
    u(u==1) = 0.9999; u(u==0) = 0.0001;
    v(v==1) = 0.9999; v(v==0) = 0.0001;

    % === Compute copula parameter theta ===
    switch Model_type
        case 'stationary'
            theta = int_var(1);

        case 'non-stationary trend'
            if nargin < 5 || isempty(Covariate)
                error('Covariate required for Non-Stationary Trend model.');
            end
            beta = int_var(1:end-1);
            intercept = int_var(end);
            theta = Covariate * beta + intercept;
            theta = max(min(theta, 20), -20); % limit theta range

        otherwise
            error('Unknown Model_type. Use "Stationary" or "Non-Stationary Trend".');
    end

    % === Compute Frank copula PDF ===
    c = zeros(length(u),1);
    for i = 1:length(u)
        th = theta(min(i, length(theta)));
        if abs(th) < 1e-6
            c(i) = 1; % independence
        else
            num = th * exp(-th*(u(i)+v(i))) .* (exp(th) - 1);
            den = ((exp(-th*u(i))-1).*(exp(-th*v(i))-1) + (exp(-th)-1)).^2;
            c(i) = num ./ den;
        end
    end

    % === Log-Likelihood ===
    log_pdf = log(c + eps);
    logL = mean(log_pdf);
end
