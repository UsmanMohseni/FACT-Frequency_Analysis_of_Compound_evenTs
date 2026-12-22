
function [beta0, thetaInner0, thetaOuter0] = ...
    nested_frank_initial_cov(U, X)
% Initial values for a covariate-dependent nested Frank-Frank model.
%
% U = [U_PR, U_QR, U_TWL]
% X = standardized covariate matrix, N-by-p
%
% Coefficient order:
% [inner slopes, inner intercept, ratio slopes, ratio intercept]
%
% This function supplies initial values only. It does not validate
% the mathematical admissibility of the nested Frank-Frank copula.

    if size(U,2) ~= 3
        error('U must have three columns: PR, QR and TWL.');
    end

    if size(U,1) ~= size(X,1)
        error('U and X must have the same number of rows.');
    end

    if any(~isfinite(U(:))) || any(U(:) <= 0 | U(:) >= 1)
        error('U must contain finite values strictly between 0 and 1.');
    end

    if any(~isfinite(X(:)))
        error('X contains nonfinite covariate values.');
    end

    p = size(X,2);

    % Initial inner Frank parameter
    thetaInner0 = copulafit('Frank', U(:,1:2));

    % Inner copula CDF
    Cinner = copulacdf('Frank', U(:,1:2), thetaInner0);
    Cinner = min(max(Cinner,1e-10),1-1e-10);

    % Initial outer Frank parameter
    thetaOuter0 = copulafit('Frank', [Cinner,U(:,3)]);

    if ~isfinite(thetaInner0) || ~isfinite(thetaOuter0) || ...
            thetaInner0 <= 0 || thetaOuter0 <= 0 || ...
            thetaOuter0 >= thetaInner0
        error(['Initial parameters do not satisfy the assumed ' ...
               'positive-parameter ordering. Check the model.']);
    end

    % Intercepts for the transformed parameterization
    innerIntercept = log(thetaInner0);

    ratio0 = thetaOuter0/thetaInner0;
    ratioIntercept = log(ratio0/(1-ratio0));

    % Initialize slopes at zero
    betaInnerSlopes = zeros(1,p);
    betaRatioSlopes = zeros(1,p);

    % Match the coefficient ordering used in your workflow
    beta0 = [betaInnerSlopes, innerIntercept, ...
             betaRatioSlopes, ratioIntercept];
end
