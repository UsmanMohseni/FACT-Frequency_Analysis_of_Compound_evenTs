function ll = nested_frank_loglik_ns(beta,U,t)
% Nonstationary nested Frank-Frank likelihood.
% beta = [inner intercept, inner slope, outer logit intercept,
%         outer logit slope]

ll = -Inf;

beta = beta(:);
t = t(:);

if numel(beta) ~= 4 || size(U,2) ~= 3 || ...
        numel(t) ~= size(U,1) || any(~isfinite(beta))
    return;
end

if any(~isfinite(U(:))) || any(U(:) <= 0 | U(:) >= 1)
    return;
end

N = size(U,1);

% Time-varying parameters
etaInner = beta(1) + beta(2).*t;
thetaInner = exp(etaInner);

etaRatio = beta(3) + beta(4).*t;
ratio = 1 ./ (1 + exp(-etaRatio));
thetaOuter = thetaInner .* ratio;

if any(~isfinite(thetaInner)) || any(~isfinite(thetaOuter)) || ...
        any(thetaInner <= 1e-6) || any(thetaOuter <= 1e-6)
    return;
end

logDensity = NaN(N,1);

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

        % Derivatives of inner CDF
        denInner = expm1(-ti) + ...
            expm1(-ti*u)*expm1(-ti*v);

        if ~isfinite(denInner) || abs(denInner) < 1e-14
            return;
        end

        dInnerU = exp(-ti*u)*expm1(-ti*v)/denInner;
        dInnerV = exp(-ti*v)*expm1(-ti*u)/denInner;

        x = min(max(x,1e-12),1-1e-12);

        % Outer Frank CDF density
        cOuter = copulapdf('Frank',[x w],to);

        denOuter = (1-exp(-to)) - ...
            (1-exp(-to*x))*(1-exp(-to*w));

        if ~isfinite(denOuter) || abs(denOuter) < 1e-14
            return;
        end

        dcOuterDx = cOuter * ...
            (-to + 2*to*exp(-to*x)*(1-exp(-to*w))/denOuter);

        % Candidate nested density from the chain-rule expression
        c3 = dcOuterDx*dInnerU*dInnerV + cOuter*cInner;

        if ~isfinite(c3) || c3 <= 0
            return;
        end

        logDensity(i) = log(c3);

    catch
        return;
    end
end

ll = sum(logDensity);

if ~isfinite(ll)
    ll = -Inf;
end
end