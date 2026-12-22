
function logLikPointwise = nested_frank_loglik_cov(beta,U,X)
% Pointwise log-likelihood for a covariate-dependent nested Frank-Frank
% model: C3 = C_outer(C_inner(U_PR,U_QR), U_TWL).
%
% Coefficient order:
% [inner slopes, inner intercept, ratio slopes, ratio intercept]
%
% Output:
% N-by-1 vector of pointwise log-density contributions.
%
% Requires MATLAB's copulacdf and copulapdf.

    N = size(U,1);
    logLikPointwise = -Inf(N,1);

    if size(U,2) ~= 3 || size(X,1) ~= N
        return;
    end

    p = size(X,2);
    beta = beta(:)';

    if numel(beta) ~= 2*(p+1) || ...
            any(~isfinite(beta)) || ...
            any(~isfinite(U(:))) || ...
            any(U(:)<=0 | U(:)>=1) || ...
            any(~isfinite(X(:)))
        return;
    end

    % Inner parameter: positive Frank parameter
    etaInner = X*beta(1:p)' + beta(p+1);
    thetaInner = exp(etaInner);

    % Outer/inner parameter ratio, constrained to (0,1)
    etaRatio = X*beta(p+2:2*p+1)' + beta(2*p+2);
    ratio = 1 ./ (1 + exp(-etaRatio));

    thetaOuter = thetaInner .* ratio;

    if any(~isfinite(thetaInner)) || ...
            any(~isfinite(thetaOuter)) || ...
            any(thetaInner<=1e-6) || any(thetaOuter<=1e-6)
        return;
    end

    for i = 1:N
        u = U(i,1);
        v = U(i,2);
        w = U(i,3);

        ti = thetaInner(i);
        to = thetaOuter(i);

        try
            % Inner Frank CDF and density
            x = copulacdf('Frank',[u v],ti);
            cInner = copulapdf('Frank',[u v],ti);

            % Derivatives of the inner CDF
            denInner = expm1(-ti) + ...
                expm1(-ti*u)*expm1(-ti*v);

            if ~isfinite(denInner) || abs(denInner)<1e-14
                return;
            end

            dInnerU = exp(-ti*u)*expm1(-ti*v)/denInner;
            dInnerV = exp(-ti*v)*expm1(-ti*u)/denInner;

            x = min(max(x,1e-12),1-1e-12);

            % Outer Frank density evaluated at (C_inner,w)
            cOuter = copulapdf('Frank',[x w],to);

            denOuter = (1-exp(-to)) - ...
                (1-exp(-to*x))*(1-exp(-to*w));

            if ~isfinite(denOuter) || abs(denOuter)<1e-14
                return;
            end

            % Derivative of outer density with respect to x
            dcOuterDx = cOuter * ...
                (-to + 2*to*exp(-to*x)* ...
                (1-exp(-to*w))/denOuter);

            % Nested trivariate density by the chain rule
            c3 = dcOuterDx*dInnerU*dInnerV + cOuter*cInner;

            if ~isfinite(c3) || c3<=0
                return;
            end

            logLikPointwise(i) = log(c3);

        catch
            logLikPointwise(:) = -Inf;
            return;
        end
    end
end
