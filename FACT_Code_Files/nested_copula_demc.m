
function [para, Rhat, accrate, mix] = nested_copula_demc( ...
    U, theta0, loglikfun, logpriorfun, cha, evl, bur, sts)
% NESTED_COPULA_DEMC
% DE-MCMC sampler for a stationary nested trivariate copula.
%
% U = [CDF_PR, CDF_QR, CDF_TWL], N-by-3 matrix.
% theta = [theta_inner, theta_outer].
%
% loglikfun(theta,U): validated trivariate nested-copula log-likelihood.
% logpriorfun(theta): joint log-prior, including validity constraints.
%
% Output:
% para    : retained posterior samples
% Rhat    : Gelman-Rubin diagnostic, if Rconver is available
% accrate : overall acceptance rate
% mix     : chain-by-parameter-by-iteration array

    if size(U,2) ~= 3
        error('U must have three columns: PR, QR, and TWL CDFs.');
    end

    if numel(theta0) ~= 2
        error('theta0 must contain [theta_inner, theta_outer].');
    end

    if cha < 4
        error('Use at least four chains for DE-MCMC.');
    end

    if bur < 1 || bur > evl
        error('Require 1 <= bur <= evl.');
    end

    % Remove rows with missing or invalid CDF values
    valid = all(isfinite(U),2) & all(U >= 0 & U <= 1,2);
    U = U(valid,:);

    if size(U,1) < 10
        error('Insufficient valid trivariate observations.');
    end

    % Avoid exact boundaries in the copula calculations
    epsCDF = 1e-10;
    U = min(max(U,epsCDF),1-epsCDF);

    dim = 2;
    theta0 = theta0(:)';

    % Initialize chains near the supplied starting values.
    % Reject initial states with invalid prior or likelihood.
    mix = nan(cha,dim,evl+1);
    logpost = -inf(cha,evl+1);

    initialized = false(cha,1);

    for j = 1:cha
        for trial = 1:10000
            if trial == 1
                candidate = theta0;
            else
                candidate = theta0 + ...
                    0.05 .* max(abs(theta0),1) .* randn(1,dim);
            end

            lp = logpriorfun(candidate);

            if ~isscalar(lp) || ~isfinite(lp)
                continue
            end

            ll = loglikfun(candidate,U);

            if isscalar(ll) && isfinite(ll)
                mix(j,:,1) = candidate;
                logpost(j,1) = ll + lp;
                initialized(j) = true;
                break
            end
        end
    end

    if ~all(initialized)
        error(['Could not initialize all chains. Check the starting ', ...
               'values, prior, parameter constraints, and log-likelihood.']);
    end

    accept = 0;
    reject = 0;

    % Standard DE-MCMC scaling for two parameters
    gammaDE = 2.38 / sqrt(2*dim);
    jitterScale = 1e-6;

    % Preserve the original 80%% scaled-DE / 20%% unscaled-DE mixture
    for it = 1:evl

        current = mix(:,:,it);
        proposal = current;

        for j = 1:cha

            % Choose two distinct chains, excluding the current chain
            pool = setdiff(1:cha,j);
            selected = pool(randperm(numel(pool),2));

            difference = current(selected(1),:) - ...
                         current(selected(2),:);

            if rand < 0.8
                gamma = gammaDE;
            else
                gamma = 1;
            end

            proposal(j,:) = current(j,:) + gamma*difference + ...
                jitterScale*randn(1,dim);
        end

        for j = 1:cha

            thetaNew = proposal(j,:);

            lpNew = logpriorfun(thetaNew);

            if ~isscalar(lpNew) || ~isfinite(lpNew)
                mix(j,:,it+1) = current(j,:);
                logpost(j,it+1) = logpost(j,it);
                reject = reject + 1;
                continue
            end

            llNew = loglikfun(thetaNew,U);

            if ~isscalar(llNew) || ~isfinite(llNew)
                mix(j,:,it+1) = current(j,:);
                logpost(j,it+1) = logpost(j,it);
                reject = reject + 1;
                continue
            end

            logPostNew = llNew + lpNew;
            logRatio = logPostNew - logpost(j,it);

            % Numerically stable Metropolis acceptance
            if log(rand) < min(0,logRatio)
                mix(j,:,it+1) = thetaNew;
                logpost(j,it+1) = logPostNew;
                accept = accept + 1;
            else
                mix(j,:,it+1) = current(j,:);
                logpost(j,it+1) = logpost(j,it);
                reject = reject + 1;
            end
        end
    end

    accrate = accept / max(accept+reject,1);

    % Posterior samples: burn-in index through final iteration
    retained = mix(:,:,bur+1:evl+1);
    para = reshape(permute(retained,[1 3 2]),[],dim);

    % Use your existing diagnostic if available
    Rhat = NaN(dim,1);

    if exist('Rconver','file') == 2
        try
            Rhat = Rconver(1,evl,bur,cha,mix,sts,'nonsta',dim);
        catch
            warning(['Rconver call failed. Inspect its expected inputs ', ...
                     'before using a convergence diagnostic.']);
        end
    end

    fprintf('DE-MCMC acceptance rate: %.4f\n',accrate);
    fprintf('Posterior samples retained: %d\n',size(para,1));
end
