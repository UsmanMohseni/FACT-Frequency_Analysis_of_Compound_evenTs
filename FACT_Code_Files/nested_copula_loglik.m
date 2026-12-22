
function ll = nested_copula_loglik(theta, U, copulaFamily)
% Log-likelihood for a stationary nested copula.
%
% U(:,1) = PR probability integral transforms
% U(:,2) = QR probability integral transforms
% U(:,3) = TWL probability integral transforms
%
% theta(1) = inner copula parameter
% theta(2) = outer copula parameter
%
% Supported families: Clayton, Gumbel, Frank
% Marginal densities are not included.

    ll = -Inf;

    if size(U,2) ~= 3 || numel(theta) ~= 2
        return
    end

    if nargin < 3 || isempty(copulaFamily)
        copulaFamily = 'Frank';
    end

    try
        copulaFamily = validatestring(copulaFamily, ...
            {'Clayton','Gumbel','Frank'});
    catch
        return
    end

    thetaInner = theta(1);
    thetaOuter = theta(2);

    if any(~isfinite(theta)) || any(~isfinite(U(:))) || ...
       any(U(:) <= 0) || any(U(:) >= 1)
        return
    end

    % Family-specific parameter and nesting constraints
    switch copulaFamily
        case 'Clayton'
            if thetaOuter <= 0 || thetaInner < thetaOuter
                return
            end

        case 'Gumbel'
            if thetaOuter < 1 || thetaInner < thetaOuter
                return
            end

        case 'Frank'
            if thetaInner <= 1e-6 || thetaOuter <= 1e-6 || ...
                    thetaOuter > thetaInner
                return
            end
    end

    u = U(:,1);
    v = U(:,2);
    w = U(:,3);

    try
        % Inner copula CDF and density
        x = copulacdf(copulaFamily, [u v], thetaInner);
        cInner = copulapdf(copulaFamily, [u v], thetaInner);

        x = min(max(x,1e-10),1-1e-10);

        % Numerical derivatives of the inner CDF
        h = 1e-5;

        uPlus  = min(u+h,1-1e-10);
        uMinus = max(u-h,1e-10);
        vPlus  = min(v+h,1-1e-10);
        vMinus = max(v-h,1e-10);

        dInnerU = ...
            (copulacdf(copulaFamily,[uPlus v],thetaInner) - ...
             copulacdf(copulaFamily,[uMinus v],thetaInner)) ./ ...
            (uPlus-uMinus);

        dInnerV = ...
            (copulacdf(copulaFamily,[u vPlus],thetaInner) - ...
             copulacdf(copulaFamily,[u vMinus],thetaInner)) ./ ...
            (vPlus-vMinus);

        % Outer copula density at (x,w)
        cOuter = copulapdf(copulaFamily,[x w],thetaOuter);

        % Numerical derivative of outer density with respect to x
        xPlus  = min(x+h,1-1e-10);
        xMinus = max(x-h,1e-10);

        cOuterPlus = copulapdf(copulaFamily, ...
            [xPlus w],thetaOuter);

        cOuterMinus = copulapdf(copulaFamily, ...
            [xMinus w],thetaOuter);

        dcOuterDx = (cOuterPlus-cOuterMinus) ./ ...
                    (xPlus-xMinus);

        % Full trivariate density
        c3 = cOuter .* cInner + ...
             dcOuterDx .* dInnerU .* dInnerV;

        if any(~isfinite(c3)) || any(c3 <= 0)
            return
        end

        ll = sum(log(c3));

        if ~isfinite(ll)
            ll = -Inf;
        end

    catch
        ll = -Inf;
    end
end
