
function lp = nested_copula_logprior_cov(theta, p, copulaFamily, X)
% Log-prior for covariate-dependent nested copula models.
%
% theta = [bInner(1:p), aInner, bRatio(1:p), aRatio]
% thetaInner = exp(etaInner)              for Clayton and Frank
% thetaInner = 1 + exp(etaInner)          for Gumbel
% ratio = logistic(etaRatio)
% thetaOuter = thetaInner .* ratio
%
% X is required to check the parameter constraints at each observation.
% lp = 0 inside the admissible region; -Inf otherwise.

    lp = -Inf;

    if nargin < 4 || isempty(X)
        return
    end

    if ~isnumeric(theta) || any(~isfinite(theta)) || ...
            numel(theta) ~= 2*(p+1) || ...
            size(X,2) ~= p || any(~isfinite(X(:)))
        return
    end

    try
        copulaFamily = validatestring(copulaFamily, ...
            {'Clayton','Gumbel','Frank'});
    catch
        return
    end

    theta = theta(:)';
    
    bInner = theta(1:p);
    aInner = theta(p+1);

    bRatio = theta(p+2:2*p+1);
    aRatio = theta(2*p+2);

    etaInner = X*bInner' + aInner;
    etaRatio = X*bRatio' + aRatio;

    % Avoid overflow and invalid numerical transformations
    if any(~isfinite(etaInner)) || any(~isfinite(etaRatio)) || ...
            any(abs(etaInner) > 500) || any(abs(etaRatio) > 500)
        return
    end

    ratio = 1 ./ (1 + exp(-etaRatio));

    switch copulaFamily
        case 'Clayton'
            thetaInner = exp(etaInner);

        case 'Gumbel'
            thetaInner = 1 + exp(etaInner);

        case 'Frank'
            thetaInner = exp(etaInner);
    end

    thetaOuter = thetaInner .* ratio;

    if any(~isfinite(thetaInner)) || ...
            any(~isfinite(thetaOuter)) || ...
            any(thetaInner <= 0) || any(thetaOuter <= 0)
        return
    end

    switch copulaFamily
        case 'Clayton'
            % Standard positive-parameter nesting restriction
            if any(thetaInner < thetaOuter)
                return
            end

        case 'Gumbel'
            % Both Gumbel parameters must be >= 1
            if any(thetaOuter < 1) || ...
                    any(thetaInner < thetaOuter)
                return
            end

        case 'Frank'
            % Positive-parameter Frank specification
            if any(thetaOuter <= 1e-6) || ...
                    any(thetaInner < thetaOuter)
                return
            end
    end

    % Flat prior on the admissible region.
    % Add finite coefficient bounds if a proper bounded prior is needed.
    lp = 0;

end
