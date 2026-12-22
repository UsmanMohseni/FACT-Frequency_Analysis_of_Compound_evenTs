
function ll = nested_frank_loglik(theta, U)
% Log-likelihood for a stationary nested Frank-Frank copula.
%
% U(:,1) = PR probability integral transforms
% U(:,2) = QR probability integral transforms
% U(:,3) = TWL probability integral transforms
%
% theta(1) = inner Frank parameter
% theta(2) = outer Frank parameter
%
% Uses the copula likelihood only; marginal densities are not included.

    ll = -Inf;

    if size(U,2) ~= 3 || numel(theta) ~= 2
        return
    end

    thetaInner = theta(1);
    thetaOuter = theta(2);

    % Positive Frank parameters
    if any(~isfinite(theta)) || ...
       thetaInner <= 1e-6 || thetaOuter <= 1e-6
        return
    end

    % Same-family Frank nesting condition
    if thetaOuter > thetaInner
        return
    end

    if any(~isfinite(U(:))) || any(U(:) <= 0) || any(U(:) >= 1)
        return
    end

    u = U(:,1);
    v = U(:,2);
    w = U(:,3);

    try
        % Inner copula: PR-QR
        x = copulacdf('Frank', [u v], thetaInner);
        cInner = copulapdf('Frank', [u v], thetaInner);

        % First derivatives of the inner CDF
        denInner = expm1(-thetaInner) + ...
            expm1(-thetaInner*u).*expm1(-thetaInner*v);

        dInnerU = exp(-thetaInner*u).* ...
            expm1(-thetaInner*v)./denInner;

        dInnerV = exp(-thetaInner*v).* ...
            expm1(-thetaInner*u)./denInner;

        % Outer copula: C_outer(x,w)
        x = min(max(x,1e-12),1-1e-12);

        cOuter = copulapdf('Frank', [x w], thetaOuter);

        % Analytical derivative of the outer copula density
        denOuter = (1-exp(-thetaOuter)) - ...
            (1-exp(-thetaOuter*x)).* ...
            (1-exp(-thetaOuter*w));

        dcOuterDx = cOuter .* ...
            (-thetaOuter + ...
            2*thetaOuter.*exp(-thetaOuter*x).* ...
            (1-exp(-thetaOuter*w))./denOuter);

        % Full trivariate density
        c3 = dcOuterDx.*dInnerU.*dInnerV + ...
             cOuter.*cInner;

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