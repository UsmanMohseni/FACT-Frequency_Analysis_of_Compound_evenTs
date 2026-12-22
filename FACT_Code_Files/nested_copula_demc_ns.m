function [para, Rhat, accrate, mix] = nested_copula_demc_ns( ...
    U, t, beta0, loglikfun, logpriorfun, cha, evl, bur, sts)
% DE-MCMC sampler for a nonstationary nested Frank copula.
%
% beta = [inner intercept, inner slope, outer logit intercept,
%         outer logit slope]
%
% loglikfun(beta,U,t) and logpriorfun(beta) must return scalars.

if nargin < 9
    error('All nine inputs are required.');
end

if size(U,2) ~= 3 || numel(t) ~= size(U,1)
    error('U must be N-by-3 and t must contain N values.');
end

if numel(beta0) ~= 4
    error('beta0 must contain four regression coefficients.');
end

if cha < 4 || evl <= bur || bur < 0
    error('Use cha >= 4 and evl > bur >= 0.');
end

U = double(U);
t = double(t(:));
beta0 = double(beta0(:)');

if any(~isfinite(U(:))) || any(U(:) <= 0 | U(:) >= 1)
    error('U must contain finite values strictly between 0 and 1.');
end

dim = numel(beta0);
mix = NaN(cha, dim, evl+1);
logpost = -Inf(cha,1);
accepted = zeros(cha,1);
attempted = zeros(cha,1);

% Initialize chains near the supplied starting values.
for c = 1:cha
    initialized = false;

    for tries = 1:500
        if c == 1 && tries == 1
            candidate = beta0;
        else
            candidate = beta0 + 0.05*randn(1,dim);
        end

        lp = logpriorfun(candidate);
        if isfinite(lp)
            ll = loglikfun(candidate,U,t);
            if isfinite(ll)
                initialized = true;
                break;
            end
        end
    end

    if ~initialized
        error(['Could not initialize chain %d. Check beta0, ' ...
               'the prior, and the likelihood.'], c);
    end

    mix(c,:,1) = candidate;
    logpost(c) = ll + lp;
end

% Differential-evolution MCMC
for iter = 1:evl
    for c = 1:cha
        others = setdiff(1:cha,c);
        rp = others(randperm(numel(others),2));

        gamma = 2.38/sqrt(2*dim);
        if rand < 0.20
            gamma = 1;
        end

        current = squeeze(mix(c,:,iter))';
        x1 = squeeze(mix(rp(1),:,iter))';
        x2 = squeeze(mix(rp(2),:,iter))';

        proposal = current + gamma*(x1-x2)' ...
                   + 1e-6*randn(1,dim);

        lp = logpriorfun(proposal);
        if isfinite(lp)
            ll = loglikfun(proposal,U,t);
            proposedPost = ll + lp;

            attempted(c) = attempted(c) + 1;

            if isfinite(proposedPost) && ...
                    log(rand) < proposedPost-logpost(c)
                current = proposal(:);
                logpost(c) = proposedPost;
                accepted(c) = accepted(c) + 1;
            end
        end

        mix(c,:,iter+1) = current(:)';
    end
end

% Retain post-burn-in samples.
retained = mix(:,:,bur+1:evl+1);
para = reshape(permute(retained,[1 3 2]),[],dim);

accrate = accepted ./ max(attempted,1);

% Chain-wise split-Rhat approximation.
nRet = evl-bur+1;
chainSamples = permute(retained,[3 1 2]);
Rhat = NaN(1,dim);

if nRet >= 4
    half = floor(nRet/2);
    split = NaN(half,2*cha,dim);

    for c = 1:cha
        split(:,2*c-1,:) = chainSamples(1:half,c,:);
        split(:,2*c,:)   = chainSamples(end-half+1:end,c,:);
    end

    for j = 1:dim
        X = split(:,:,j);
        chainMeans = mean(X,1);
        W = mean(var(X,0,1));
        B = half*var(chainMeans,0,2);

        if W > 0
            varHat = ((half-1)/half)*W + B/half;
            Rhat(j) = sqrt(varHat/W);
        elseif B == 0
            Rhat(j) = 1;
        end
    end
end

if sts ~= 1
    warning('The sts input is retained for interface compatibility.');
end
end