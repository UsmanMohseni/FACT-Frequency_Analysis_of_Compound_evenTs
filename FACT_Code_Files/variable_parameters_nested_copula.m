% 
% function [int_var, theta_inner0, theta_outer0] = ...
%     variable_parameters_nested_copula(CDF_PR, CDF_QR, CDF_TWL)
% 
% % Initialize parameters for nested Frank-Frank copula.
% % Inner pair: PR-QR
% % Outer variable: TWL
% % These are starting values only, not final estimates.
% 
%     % Convert inputs to column vectors
%     u = CDF_PR(:);
%     v = CDF_QR(:);
%     w = CDF_TWL(:);
% 
%     % Retain only observations valid for all three variables
%     valid = isfinite(u) & isfinite(v) & isfinite(w) & ...
%             u >= 0 & u <= 1 & ...
%             v >= 0 & v <= 1 & ...
%             w >= 0 & w <= 1;
% 
%     u = u(valid);
%     v = v(valid);
%     w = w(valid);
% 
%     if numel(u) < 10
%         error('Insufficient valid observations for initialization.');
%     end
% 
%     % Avoid numerical problems at the boundaries
%     epsCDF = 1e-10;
%     u = min(max(u, epsCDF), 1-epsCDF);
%     v = min(max(v, epsCDF), 1-epsCDF);
%     w = min(max(w, epsCDF), 1-epsCDF);
% 
%     % 1. Initial inner Frank parameter: PR-QR
%     theta_inner0 = copulafit('Frank', [u v]);
% 
%     % 2. Calculate inner bivariate copula values
%     C_inner = copulacdf('Frank', [u v], theta_inner0);
% 
%     C_inner = min(max(C_inner, epsCDF), 1-epsCDF);
% 
%     % 3. Initial outer Frank parameter: C_inner-TWL
%     theta_outer0 = copulafit('Clayton', [C_inner w]);
% 
%     % Store stationary starting values
%     int_var = [theta_inner0; theta_outer0];
% 
%     fprintf('Initial inner Frank parameter (PR-QR): %.6f\n', ...
%             theta_inner0);
%     fprintf('Initial outer Frank parameter (inner-TWL): %.6f\n', ...
%             theta_outer0);
% 
% end



function [int_var, theta_inner0, theta_outer0] = ...
    variable_parameters_nested_copula(CDF_PR, CDF_QR, CDF_TWL, copulaFamily)

% Initialize parameters for a nested copula.
% Inner pair: PR-QR
% Outer pair: C_inner-TWL
%
% Supported families:
%   'Clayton' - Clayton-Clayton
%   'Gumbel'  - Gumbel-Gumbel
%   'Frank'   - Frank-Frank
%
% Parameters are initial values only, not final estimates.

    % Default family
    if nargin < 4 || isempty(copulaFamily)
        copulaFamily = 'Frank';
    end

    copulaFamily = validatestring(copulaFamily, ...
        {'Clayton','Gumbel','Frank'});

    % Convert inputs to column vectors
    u = CDF_PR(:);
    v = CDF_QR(:);
    w = CDF_TWL(:);

    if numel(u) ~= numel(v) || numel(u) ~= numel(w)
        error('CDF_PR, CDF_QR, and CDF_TWL must have equal lengths.');
    end

    % Retain observations valid for all three variables
    valid = isfinite(u) & isfinite(v) & isfinite(w) & ...
            u >= 0 & u <= 1 & ...
            v >= 0 & v <= 1 & ...
            w >= 0 & w <= 1;

    u = u(valid);
    v = v(valid);
    w = w(valid);

    if numel(u) < 10
        error('Insufficient valid observations for initialization.');
    end

    % Avoid numerical problems at the boundaries
    epsCDF = 1e-10;
    u = min(max(u, epsCDF), 1-epsCDF);
    v = min(max(v, epsCDF), 1-epsCDF);
    w = min(max(w, epsCDF), 1-epsCDF);

    % 1. Estimate initial inner copula parameter: PR-QR
    theta_inner0 = copulafit(copulaFamily, [u v]);

    % Check parameter validity for the selected family
    switch copulaFamily
        case 'Clayton'
            if theta_inner0 <= 0
                error('Clayton parameter must be positive.');
            end

        case 'Gumbel'
            if theta_inner0 < 1
                error('Gumbel parameter must be >= 1.');
            end

        case 'Frank'
            if abs(theta_inner0) < 1e-8
                error('Frank parameter is too close to independence.');
            end
    end

    % 2. Calculate inner copula values
    C_inner = copulacdf(copulaFamily, [u v], theta_inner0);
    C_inner = min(max(C_inner, epsCDF), 1-epsCDF);

    % 3. Estimate initial outer copula parameter: C_inner-TWL
    theta_outer0 = copulafit(copulaFamily, [C_inner w]);

    % Validate outer parameter
    switch copulaFamily
        case 'Clayton'
            if theta_outer0 <= 0
                error('Outer Clayton parameter must be positive.');
            end

        case 'Gumbel'
            if theta_outer0 < 1
                error('Outer Gumbel parameter must be >= 1.');
            end

        case 'Frank'
            if abs(theta_outer0) < 1e-8
                error('Outer Frank parameter is too close to independence.');
            end
    end

    % Store initial values
    int_var = [theta_inner0; theta_outer0];

    fprintf('Copula family: %s-%s\n', ...
        copulaFamily, copulaFamily);
    fprintf('Initial inner parameter (PR-QR): %.6f\n', ...
        theta_inner0);
    fprintf('Initial outer parameter (inner-TWL): %.6f\n', ...
        theta_outer0);

end

