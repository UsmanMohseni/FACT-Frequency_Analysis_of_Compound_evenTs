
function lli = nested_copula_loglik_cov(theta, U, X, copulaFamily)
% Pointwise log-likelihood for a covariate-dependent nested copula.
%
% Inner pair: PR-QR
% Outer pair: C_inner-TWL
%
% theta = [bInner(1:p), aInner, bRatio(1:p), aRatio]
%
% Returns lli as N-by-1, one log-likelihood contribution per row.
%
% Supported families: Clayton, Gumbel, Frank.

    n = size(U,1);
    lli = -Inf(n,1);

    if size(U,2) ~= 3 || size(X,1) ~= n || ...
            numel(theta) ~= 2*(size(X,2)+1)
        return
    end

    if any(~isfinite(U(:))) || ...
            any(U(:) <= 0 | U(:) >= 1) || ...
            any(~isfinite(X(:))) || any(~isfinite(theta))
        return
    end

    try
        copulaFamily = validatestring(copulaFamily, ...
            {'Clayton','Gumbel','Frank'});
    catch
        return
    end

    p = size(X,2);
    theta = theta(:)';

    bInner = theta(1:p);
    aInner = theta(p+1);

    bRatio = theta(p+2:2*p+1);
    aRatio = theta(2*p+2);

    etaInner = X*bInner' + aInner;
    etaRatio = X*bRatio' + aRatio;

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

    % Check observation-specific parameter restrictions
    switch copulaFamily
        case 'Clayton'
            validTheta = thetaOuter > 0 & ...
                         thetaInner >= thetaOuter;

        case 'Gumbel'
            validTheta = thetaOuter >= 1 & ...
                         thetaInner >= thetaOuter;

        case 'Frank'
            validTheta = thetaOuter > 1e-6 & ...
                         thetaInner >= thetaOuter;
    end

    if any(~validTheta) || any(~isfinite(thetaOuter))
        return
    end

    epsCDF = 1e-10;
    h = 1e-5;

    for i = 1:n

        u = U(i,1);
        v = U(i,2);
        w = U(i,3);

        ti = thetaInner(i);
        to = thetaOuter(i);

        try
            % Inner copula CDF and density
            x = copulacdf(copulaFamily,[u v],ti);
            cInner = copulapdf(copulaFamily,[u v],ti);

            x = min(max(x,epsCDF),1-epsCDF);

            % Derivatives of the inner CDF
            up = min(u+h,1-epsCDF);
            um = max(u-h,epsCDF);
            vp = min(v+h,1-epsCDF);
            vm = max(v-h,epsCDF);

            dInnerU = ...
                (copulacdf(copulaFamily,[up v],ti) - ...
                 copulacdf(copulaFamily,[um v],ti)) / (up-um);

            dInnerV = ...
                (copulacdf(copulaFamily,[u vp],ti) - ...
                 copulacdf(copulaFamily,[u vm],ti)) / (vp-vm);

            % Outer copula density
            cOuter = copulapdf(copulaFamily,[x w],to);

            % Derivative of outer density with respect to x
            xp = min(x+h,1-epsCDF);
            xm = max(x-h,epsCDF);

            cOuterP = copulapdf(copulaFamily,[xp w],to);
            cOuterM = copulapdf(copulaFamily,[xm w],to);

            dcOuterDx = (cOuterP-cOuterM)/(xp-xm);

            % Trivariate density
            c3 = cOuter*cInner + ...
                 dcOuterDx*dInnerU*dInnerV;

            if ~isfinite(c3) || c3 <= 0
                return
            end

            lli(i) = log(c3);

        catch
            lli(:) = -Inf;
            return
        end
    end

end
