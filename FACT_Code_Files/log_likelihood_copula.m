% function logL = log_likelihood_copula(params, PR, TWL)
% % LOG_LIKELIHOOD_COPULA Computes log-likelihood for copula given parameters
% %   params: 1x2 vector (or 1x1 if single parameter copula)
% %   PR, TWL: observed data vectors of same length
% 
% % Transform data to uniform marginals (rank / N)
% u = tiedrank(PR)/length(PR);
% v = tiedrank(TWL)/length(TWL);
% 
% theta = params(1); % primary copula parameter
% 
% % Check if 2nd parameter exists (e.g., for some copulas)
% if length(params) > 1
%     delta = params(2);
% else
%     delta = [];
% end
% 
% % --- Frank copula example ---
% if isempty(delta)
%     % Frank copula density
%     num = theta * exp(-theta*(u+v)) .* (1 - exp(-theta));
%     den = ((1 - exp(-theta*u)) .* (1 - exp(-theta*v)) + (1 - exp(-theta))).^2;
%     c = num ./ den;
% else
%     % Placeholder for other 2-param copulas if needed
%     c = ones(size(u)); % replace with real formula
% end
% 
% % Avoid log(0)
% c(c<=0) = realmin;
% 
% % Total log-likelihood
% logL = sum(log(c));
% 
% end


function logL = log_likelihood_copula(copula_par, u, v)
    eps_val = 1e-6;
    u = min(max(u, eps_val), 1-eps_val);
    v = min(max(v, eps_val), 1-eps_val);

    n = length(u);
    logL = zeros(n,1);

    theta = copula_par(:,1);
    if isscalar(theta)
        theta = repmat(theta, n, 1);
    elseif isrow(theta)
        theta = theta(:);
    elseif length(theta) ~= n
        theta = repmat(theta(1), n, 1);
    end

    for i = 1:n
        th = theta(i);
        if abs(th) < 1e-6
            logL(i) = 0;  % independence
        else
            num = th * (exp(-th) - 1) * exp(-th*(u(i)+v(i)));
            den = ((exp(-th*u(i))-1).*(exp(-th*v(i))-1) + exp(-th)-1).^2;
            c = num / den;
            if c > 0 && isfinite(c)
                logL(i) = log(c);
            else
                logL(i) = -1e10;  % very low log-likelihood instead of NaN
            end
        end
    end
end
