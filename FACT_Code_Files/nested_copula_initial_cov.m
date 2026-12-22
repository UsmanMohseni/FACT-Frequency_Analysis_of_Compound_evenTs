
function beta0 = nested_copula_initial_cov(U, X, copulaFamily)
% Initial values for covariate-dependent nested copula models.
%
% Parameter vector:
% beta = [bInner, aInner, bRatio, aRatio]
% For p covariates:
% beta = [bInner(1:p), aInner, bRatio(1:p), aRatio]
%
% thetaInner(i) = linkInner^{-1}(X(i,:)*bInner + aInner)
% ratio(i)      = linkRatio^{-1}(X(i,:)*bRatio + aRatio)
% thetaOuter(i) = thetaInner(i)*ratio(i)
%
% The output is a starting vector, not a final estimate.

    if size(U,2) ~= 3
        error('U must have three columns.');
    end

    if size(X,1) ~= size(U,1)
        error('U and X must have the same number of rows.');
    end

    if nargin < 3 || isempty(copulaFamily)
        copulaFamily = 'Frank';
    end

    copulaFamily = validatestring(copulaFamily, ...
        {'Clayton','Gumbel','Frank'});

    % Estimate an initial inner parameter from PR-QR
    thetaInner = copulafit(copulaFamily, U(:,1:2));

    % Estimate a preliminary outer parameter using the inner CDF
    Cinner = copulacdf(copulaFamily, U(:,1:2), thetaInner);
    Cinner = min(max(Cinner,1e-10),1-1e-10);

    thetaOuter = copulafit(copulaFamily, [Cinner U(:,3)]);

    % Enforce basic family-specific parameter domains for initialization
    switch copulaFamily
        case 'Clayton'
            thetaInner = max(thetaInner,0.05);
            thetaOuter = max(thetaOuter,0.05);
            thetaOuter = min(thetaOuter,thetaInner);

        case 'Gumbel'
            thetaInner = max(thetaInner,1.05);
            thetaOuter = max(thetaOuter,1.01);
            thetaOuter = min(thetaOuter,thetaInner);

        case 'Frank'
            thetaInner = max(thetaInner,0.05);
            thetaOuter = max(thetaOuter,0.01);
            thetaOuter = min(thetaOuter,thetaInner);
    end

    % Keep the initial outer-to-inner ratio strictly between zero and one
    ratio = thetaOuter/thetaInner;
    ratio = min(max(ratio,0.05),0.95);

    p = size(X,2);

    % Initialize regression slopes to zero
    bInner = zeros(1,p);
    bRatio = zeros(1,p);

    % Intercepts
    switch copulaFamily
        case {'Clayton','Frank'}
            aInner = log(thetaInner);
        case 'Gumbel'
            aInner = log(thetaInner-1);
    end

    % Use logistic link for the outer-to-inner ratio
    aRatio = log(ratio/(1-ratio));

    beta0 = [bInner, aInner, bRatio, aRatio];

end
