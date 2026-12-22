% 
% function [para, Rhat, accrate, mix, logLikPointwise] = ...
%     nested_copula_demc_cov(U, X, covIdx, cha, evl, bur, sts)
% % DE-MCMC for covariate-dependent nested Frank-Frank model.
% %
% % Required functions:
% %   nested_frank_initial_cov
% %   nested_frank_logprior_cov
% %   nested_frank_loglik_cov
% %
% % Inputs:
% %   U       : N-by-3 matrix [U_PR, U_QR, U_TWL]
% %   X       : N-by-p standardized covariate matrix
% %   covIdx  : selected covariate indices (retained for compatibility)
% %   cha     : number of chains
% %   evl     : total iterations per chain
% %   bur     : burn-in iterations
% %   sts     : compatibility argument
% %
% % Outputs:
% %   para            : posterior draws, samples-by-parameters
% %   Rhat            : split-chain R-hat for each parameter
% %   accrate         : acceptance rate for each chain
% %   mix             : chain-by-parameter-by-iteration array
% %   logLikPointwise : posterior draws-by-observations matrix
% 
%     %#ok<*INUSD>
% 
%     %% Validate inputs
%     if size(U,2) ~= 3
%         error('U must contain [U_PR,U_QR,U_TWL].');
%     end
% 
%     if size(X,1) ~= size(U,1)
%         error('U and X must have the same number of observations.');
%     end
% 
%     if isempty(U) || any(~isfinite(U(:))) || ...
%             any(U(:) <= 0 | U(:) >= 1)
%         error('U must contain finite values strictly between 0 and 1.');
%     end
% 
%     if any(~isfinite(X(:)))
%         error('X contains nonfinite values.');
%     end
% 
%     if cha < 4 || cha ~= floor(cha) || ...
%             evl <= bur || bur < 0 || ...
%             evl ~= floor(evl) || bur ~= floor(bur)
%         error('Require integer cha >= 4 and evl > bur >= 0.');
%     end
% 
%     if size(X,2) == 0
%         error('X must contain at least one covariate.');
%     end
% 
%     p = size(X,2);
%     nObs = size(U,1);
% 
%     %% Initialize parameter vector
%     beta0 = nested_frank_initial_cov(U,X);
%     beta0 = beta0(:)';
% 
%     dim = numel(beta0);
% 
%     if dim ~= 2*(p+1)
%         error('Expected 2*(p+1) regression coefficients.');
%     end
% 
%     %% Allocate chains
%     mix = NaN(cha,dim,evl+1);
%     logpost = -Inf(cha,1);
%     accepted = zeros(cha,1);
%     attempted = zeros(cha,1);
% 
%     %% Initialize chains
%     for c = 1:cha
%         success = false;
% 
%         for tries = 1:500
% 
%             if c == 1 && tries == 1
%                 candidate = beta0;
%             else
%                 candidate = beta0 + 0.02*randn(1,dim);
%             end
% 
%             lp = nested_frank_logprior_cov(candidate,p);
% 
%             if ~isfinite(lp)
%                 continue;
%             end
% 
%             lli = nested_frank_loglik_cov(candidate,U,X);
% 
%             if isscalar(lli) && isfinite(lli)
%                 % Compatibility only. A scalar total log-likelihood
%                 % is not a true pointwise likelihood for WAIC.
%                 lli = repmat(lli/nObs,nObs,1);
%             end
% 
%             if numel(lli) ~= nObs || any(~isfinite(lli(:)))
%                 continue;
%             end
% 
%             lli = lli(:);
% 
%             success = true;
%             break;
%         end
% 
%         if ~success
%             error(['Could not initialize chain %d. Check the initial ' ...
%                    'coefficients and nested likelihood.'],c);
%         end
% 
%         mix(c,:,1) = candidate;
%         logpost(c) = sum(lli) + lp;
%     end
% 
%     %% Differential Evolution MCMC
%     for iter = 1:evl
% 
%         for c = 1:cha
% 
%             others = setdiff(1:cha,c);
%             pair = others(randperm(numel(others),2));
% 
%             gamma = 2.38/sqrt(2*dim);
% 
%             if rand < 0.20
%                 gamma = 1;
%             end
% 
%             current = reshape(mix(c,:,iter),1,[]);
%             x1 = reshape(mix(pair(1),:,iter),1,[]);
%             x2 = reshape(mix(pair(2),:,iter),1,[]);
% 
%             proposal = current + gamma*(x1-x2) ...
%                        + 1e-6*randn(1,dim);
% 
%             lp = nested_frank_logprior_cov(proposal,p);
% 
%             if isfinite(lp)
% 
%                 lli = nested_frank_loglik_cov(proposal,U,X);
% 
%                 if isscalar(lli) && isfinite(lli)
%                     lli = repmat(lli/nObs,nObs,1);
%                 end
% 
%                 if numel(lli) == nObs && ...
%                         all(isfinite(lli(:)))
% 
%                     lli = lli(:);
%                     proposedPost = sum(lli) + lp;
% 
%                     attempted(c) = attempted(c) + 1;
% 
%                     logAlpha = proposedPost - logpost(c);
% 
%                     if log(rand) < min(0,logAlpha)
%                         current = proposal;
%                         logpost(c) = proposedPost;
%                         accepted(c) = accepted(c) + 1;
%                     end
%                 end
%             end
% 
%             mix(c,:,iter+1) = current;
%         end
%     end
% 
%     %% Retain post-burn-in draws
%     retained = mix(:,:,bur+1:evl+1);
% 
%     nRet = size(retained,3);
% 
%     % Arrange draws as posterior samples-by-parameters.
%     para = reshape(permute(retained,[3 1 2]),[],dim);
% 
%     accrate = accepted ./ max(attempted,1);
% 
%     %% Split-chain R-hat
%     half = floor(nRet/2);
%     Rhat = NaN(1,dim);
% 
%     if half >= 2
% 
%         % split dimensions: iterations x split chains x parameters
%         split = NaN(half,2*cha,dim);
% 
%         for c = 1:cha
% 
%             firstHalf = retained(c,:,1:half);
%             secondHalf = retained(c,:,nRet-half+1:nRet);
% 
%             % Convert 1-by-parameters-by-iterations to
%             % iterations-by-1-by-parameters.
%             split(:,2*c-1,:) = permute(firstHalf,[3 1 2]);
%             split(:,2*c,:)   = permute(secondHalf,[3 1 2]);
% 
%         end
% 
%         % Calculate classical split-chain R-hat.
%         for j = 1:dim
% 
%             A = split(:,:,j);  % half-by-(2*cha)
% 
%             chainMeans = mean(A,1);
%             chainVars = var(A,0,1);
% 
%             W = mean(chainVars);
%             B = half * var(chainMeans,0,2);
% 
%             if W > 0
%                 varHat = ((half-1)/half)*W + B/half;
%                 Rhat(j) = sqrt(max(varHat/W,0));
%             elseif W == 0 && B == 0
%                 Rhat(j) = 1;
%             else
%                 Rhat(j) = Inf;
%             end
%         end
%     end
% 
%     %% Pointwise log-likelihood for WAIC
%     nPost = size(para,1);
%     logLikPointwise = NaN(nPost,nObs);
% 
%     for s = 1:nPost
% 
%         lli = nested_frank_loglik_cov(para(s,:),U,X);
% 
%         if isscalar(lli) && isfinite(lli)
%             error(['nested_frank_loglik_cov must return one log-' ...
%                    'likelihood contribution per observation. A scalar ' ...
%                    'total likelihood cannot be used to calculate WAIC.']);
%         end
% 
%         if numel(lli) ~= nObs || any(~isfinite(lli(:)))
%             error(['A retained posterior draw produced invalid ' ...
%                    'pointwise log-likelihood values.']);
%         end
% 
%         logLikPointwise(s,:) = lli(:)';
%     end
% 
%     %% Compatibility warning
%     if sts ~= 1
%         warning('sts is retained for compatibility with your workflow.');
%     end
% 
% end
% 



% function [para, Rhat, accrate, mix, logLikPointwise] = ...
%     nested_copula_demc_cov(U, X, covIdx, cha, evl, bur, sts, copulaFamily)
% % DE-MCMC for covariate-dependent nested trivariate copulas.
% %
% % Supported models:
% %   Clayton-Clayton
% %   Gumbel-Gumbel
% %   Frank-Frank
% %
% % U = [CDF_PR, CDF_QR, CDF_TWL], N-by-3
% % X = standardized covariates, N-by-p
% % covIdx = selected covariate indices
% %
% % Outputs:
% % para            : posterior draws, samples-by-parameters
% % Rhat            : split-chain R-hat
% % accrate         : acceptance rate per chain
% % mix             : chain-by-parameter-by-iteration array
% % logLikPointwise : posterior draws-by-observations matrix
% 
%     %% Family selection
%     if nargin < 8 || isempty(copulaFamily)
%         copulaFamily = 'Frank';
%     end
% 
%     copulaFamily = validatestring(copulaFamily, ...
%         {'Clayton','Gumbel','Frank'});
% 
%     %% Validate inputs
%     if size(U,2) ~= 3
%         error('U must contain [U_PR,U_QR,U_TWL].');
%     end
% 
%     if size(X,1) ~= size(U,1)
%         error('U and X must have the same number of observations.');
%     end
% 
%     if isempty(U) || any(~isfinite(U(:))) || ...
%             any(U(:) <= 0 | U(:) >= 1)
%         error('U must contain finite values strictly between 0 and 1.');
%     end
% 
%     if any(~isfinite(X(:)))
%         error('X contains nonfinite values.');
%     end
% 
%     if cha < 4 || cha ~= floor(cha) || ...
%             evl <= bur || bur < 0 || ...
%             evl ~= floor(evl) || bur ~= floor(bur)
%         error('Require integer cha >= 4 and evl > bur >= 0.');
%     end
% 
%     if isempty(covIdx)
%         covIdx = 1:size(X,2);
%     end
% 
%     if any(covIdx < 1 | covIdx > size(X,2)) || ...
%             any(covIdx ~= floor(covIdx)) || ...
%             numel(unique(covIdx)) ~= numel(covIdx)
%         error('covIdx must contain unique valid column indices of X.');
%     end
% 
%     % Use selected covariates
%     X = X(:,covIdx);
% 
%     p = size(X,2);
%     nObs = size(U,1);
% 
%     if p == 0
%         error('At least one covariate must be selected.');
%     end
% 
%     %% Family-specific function handles
%     initialfun = @(Udata,Xdata) ...
%         nested_copula_initial_cov(Udata,Xdata,copulaFamily);
% 
%     priorfun = @(theta,pred) ...
%         nested_copula_logprior_cov(theta,pred,copulaFamily);
% 
%     likfun = @(theta,Udata,Xdata) ...
%         nested_copula_loglik_cov(theta,Udata,Xdata,copulaFamily);
% 
%     %% Initialize parameters
%     beta0 = initialfun(U,X);
%     beta0 = beta0(:)';
% 
%     dim = numel(beta0);
% 
%     if dim ~= 2*(p+1)
%         error('Expected 2*(p+1) regression coefficients.');
%     end
% 
%     %% Allocate chains
%     mix = NaN(cha,dim,evl+1);
%     logpost = -Inf(cha,1);
%     accepted = zeros(cha,1);
%     attempted = zeros(cha,1);
% 
%     %% Initialize chains
%     for c = 1:cha
% 
%         success = false;
% 
%         for tries = 1:500
% 
%             if c == 1 && tries == 1
%                 candidate = beta0;
%             else
%                 candidate = beta0 + ...
%                     0.02 .* max(abs(beta0),1) .* randn(1,dim);
%             end
% 
%             lp = priorfun(candidate,p);
% 
%             if ~isscalar(lp) || ~isfinite(lp)
%                 continue;
%             end
% 
%             lli = likfun(candidate,U,X);
% 
%             % Require pointwise likelihood contributions
%             if ~isnumeric(lli) || numel(lli) ~= nObs || ...
%                     any(~isfinite(lli(:)))
%                 continue;
%             end
% 
%             lli = lli(:);
% 
%             mix(c,:,1) = candidate;
%             logpost(c) = sum(lli) + lp;
%             success = true;
%             break;
%         end
% 
%         if ~success
%             error(['Could not initialize chain %d for %s. ' ...
%                 'Check initial values, prior, and likelihood.'], ...
%                 c,copulaFamily);
%         end
%     end
% 
%     %% Differential Evolution MCMC
%     gammaDE = 2.38/sqrt(2*dim);
%     jitterScale = 1e-6;
% 
%     for iter = 1:evl
% 
%         for c = 1:cha
% 
%             others = setdiff(1:cha,c);
%             pair = others(randperm(numel(others),2));
% 
%             current = reshape(mix(c,:,iter),1,[]);
%             x1 = reshape(mix(pair(1),:,iter),1,[]);
%             x2 = reshape(mix(pair(2),:,iter),1,[]);
% 
%             if rand < 0.80
%                 gamma = gammaDE;
%             else
%                 gamma = 1;
%             end
% 
%             proposal = current + gamma.*(x1-x2) + ...
%                 jitterScale.*randn(1,dim);
% 
%             lpNew = priorfun(proposal,p);
% 
%             attempted(c) = attempted(c) + 1;
% 
%             if isscalar(lpNew) && isfinite(lpNew)
% 
%                 lliNew = likfun(proposal,U,X);
% 
%                 if isnumeric(lliNew) && ...
%                         numel(lliNew) == nObs && ...
%                         all(isfinite(lliNew(:)))
% 
%                     logPostNew = sum(lliNew(:)) + lpNew;
%                     logAlpha = logPostNew - logpost(c);
% 
%                     if log(rand) < min(0,logAlpha)
%                         current = proposal;
%                         logpost(c) = logPostNew;
%                         accepted(c) = accepted(c) + 1;
%                     end
%                 end
%             end
% 
%             mix(c,:,iter+1) = current;
%         end
%     end
% 
%     %% Retain post-burn-in draws
%     retained = mix(:,:,bur+1:evl+1);
%     nRet = size(retained,3);
% 
%     para = reshape(permute(retained,[3 1 2]),[],dim);
% 
%     accrate = accepted ./ max(attempted,1);
% 
%     %% Split-chain R-hat
%     Rhat = NaN(1,dim);
%     half = floor(nRet/2);
% 
%     if half >= 2
% 
%         split = NaN(half,2*cha,dim);
% 
%         for c = 1:cha
%             firstHalf = retained(c,:,1:half);
%             secondHalf = retained(c,:,nRet-half+1:nRet);
% 
%             split(:,2*c-1,:) = permute(firstHalf,[3 1 2]);
%             split(:,2*c,:) = permute(secondHalf,[3 1 2]);
%         end
% 
%         for j = 1:dim
% 
%             A = split(:,:,j);
%             chainMeans = mean(A,1);
%             chainVars = var(A,0,1);
% 
%             W = mean(chainVars);
%             B = half * var(chainMeans,0,2);
% 
%             if W > 0
%                 varHat = ((half-1)/half)*W + B/half;
%                 Rhat(j) = sqrt(max(varHat/W,0));
%             elseif W == 0 && B == 0
%                 Rhat(j) = 1;
%             else
%                 Rhat(j) = Inf;
%             end
%         end
%     end
% 
%     %% Pointwise log-likelihood for WAIC
%     nPost = size(para,1);
%     logLikPointwise = NaN(nPost,nObs);
% 
%     for s = 1:nPost
% 
%         lli = likfun(para(s,:),U,X);
% 
%         if ~isnumeric(lli) || numel(lli) ~= nObs || ...
%                 any(~isfinite(lli(:)))
%             error(['Invalid pointwise likelihood at posterior draw %d.'],s);
%         end
% 
%         logLikPointwise(s,:) = lli(:)';
%     end
% 
%     %% Report results
%     fprintf('\nNested %s-%s model\n', ...
%         copulaFamily,copulaFamily);
%     fprintf('Posterior draws: %d\n',nPost);
%     fprintf('Acceptance rates by chain:\n');
%     disp(accrate');
%     fprintf('Split-chain R-hat:\n');
%     disp(Rhat);
% 
%     if sts ~= 1
%         warning('sts is retained for compatibility.');
%     end
% end
% 
% 
% 


function [para, Rhat, accrate, mix, logLikPointwise] = ...
    nested_copula_demc_cov(U, X, covIdx, cha, evl, bur, sts, copulaFamily)
% NESTED_COPULA_DEMC_COV
% DE-MCMC for covariate-dependent nested trivariate copulas.
%
% Supported families:
%   Clayton-Clayton
%   Gumbel-Gumbel
%   Frank-Frank
%
% INPUTS
% U            : N-by-3 matrix [U_PR,U_QR,U_TWL]
% X            : N-by-p covariate matrix
% covIdx       : selected covariate column indices
% cha          : number of chains (>=4)
% evl          : iterations per chain
% bur          : burn-in iterations
% sts          : compatibility argument
% copulaFamily : 'Clayton', 'Gumbel', or 'Frank'
%
% OUTPUTS
% para            : posterior draws, samples-by-parameters
% Rhat            : split-chain R-hat for each parameter
% accrate         : acceptance rate for each chain
% mix             : chain-by-parameter-by-iteration array
% logLikPointwise : posterior draws-by-observations matrix
%
% REQUIRED FUNCTIONS
% nested_copula_initial_cov
% nested_copula_logprior_cov(theta,p,copulaFamily,X)
% nested_copula_loglik_cov(theta,U,X,copulaFamily)
%
% Parameter vector:
% theta = [bInner(1:p),aInner,bRatio(1:p),aRatio]

    %% Family selection
    if nargin < 8 || isempty(copulaFamily)
        copulaFamily = 'Frank';
    end

    copulaFamily = validatestring(copulaFamily, ...
        {'Clayton','Gumbel','Frank'});

    %% Validate inputs
    if size(U,2) ~= 3
        error('U must contain [U_PR,U_QR,U_TWL].');
    end

    if size(X,1) ~= size(U,1)
        error('U and X must have the same number of rows.');
    end

    if isempty(U) || any(~isfinite(U(:))) || ...
            any(U(:) <= 0 | U(:) >= 1)
        error('U must contain finite values strictly between 0 and 1.');
    end

    if isempty(X) || any(~isfinite(X(:)))
        error('X must contain finite covariate values.');
    end

    if ~isscalar(cha) || cha < 4 || cha ~= floor(cha) || ...
       ~isscalar(evl) || evl < 1 || evl ~= floor(evl) || ...
       ~isscalar(bur) || bur < 0 || bur >= evl || bur ~= floor(bur)
        error('Require integer cha >= 4 and integer evl > bur >= 0.');
    end

    if isempty(covIdx)
        covIdx = 1:size(X,2);
    end

    if ~isnumeric(covIdx) || ...
            any(~isfinite(covIdx(:))) || ...
            any(covIdx(:) < 1) || ...
            any(covIdx(:) > size(X,2)) || ...
            any(covIdx(:) ~= floor(covIdx(:))) || ...
            numel(unique(covIdx)) ~= numel(covIdx)
        error('covIdx must contain unique, valid column indices of X.');
    end

    %% Select covariates
    X = X(:,covIdx);

    p = size(X,2);
    nObs = size(U,1);

    if p == 0
        error('At least one covariate must be selected.');
    end

    %% Family-specific function handles
    initialfun = @(Udata,Xdata) ...
        nested_copula_initial_cov(Udata,Xdata,copulaFamily);

    % IMPORTANT: pass X into the prior function
    priorfun = @(theta,pred) ...
        nested_copula_logprior_cov(theta,pred,copulaFamily,X);

    likfun = @(theta,Udata,Xdata) ...
        nested_copula_loglik_cov(theta,Udata,Xdata,copulaFamily);

    %% Initialize parameter vector
    beta0 = initialfun(U,X);
    beta0 = beta0(:)';

    dim = numel(beta0);

    if dim ~= 2*(p+1)
        error(['Initializer returned %d parameters; expected %d ' ...
            'for %d selected covariates.'],dim,2*(p+1),p);
    end

    %% Check initial state before starting chains
    lp0 = priorfun(beta0,p);

    if ~isscalar(lp0) || ~isfinite(lp0)
        error(['Initial parameter vector has an invalid prior for %s. ' ...
            'Check the initializer and prior transformations.'], ...
            copulaFamily);
    end

    lli0 = likfun(beta0,U,X);

    if ~isnumeric(lli0) || numel(lli0) ~= nObs || ...
            any(~isfinite(lli0(:)))
        error(['Initial likelihood is invalid for %s. Expected %d ' ...
            'finite pointwise contributions.'],copulaFamily,nObs);
    end

    %% Allocate chains
    mix = NaN(cha,dim,evl+1);
    logpost = -Inf(cha,1);
    accepted = zeros(cha,1);
    attempted = zeros(cha,1);

    %% Initialize chains
    for c = 1:cha

        success = false;

        for tries = 1:500

            if tries == 1
                % Start first attempt at the verified initial state
                candidate = beta0;
            else
                % Perturb coefficients to obtain dispersed initial states
                candidate = beta0 + ...
                    0.02 .* max(abs(beta0),1) .* randn(1,dim);
            end

            lp = priorfun(candidate,p);

            if ~isscalar(lp) || ~isfinite(lp)
                continue;
            end

            lli = likfun(candidate,U,X);

            if ~isnumeric(lli) || numel(lli) ~= nObs || ...
                    any(~isfinite(lli(:)))
                continue;
            end

            lli = lli(:);

            mix(c,:,1) = candidate;
            logpost(c) = sum(lli) + lp;

            success = true;
            break;
        end

        if ~success
            error(['Could not initialize chain %d for %s after ' ...
                '500 attempts. Check the prior, likelihood, and ' ...
                'parameter constraints.'],c,copulaFamily);
        end
    end

    %% Differential Evolution MCMC
    gammaDE = 2.38/sqrt(2*dim);
    jitterScale = 1e-6;

    for iter = 1:evl

        for c = 1:cha

            % Select two distinct chains other than the current chain
            others = setdiff(1:cha,c);
            pair = others(randperm(numel(others),2));

            current = reshape(mix(c,:,iter),1,[]);
            x1 = reshape(mix(pair(1),:,iter),1,[]);
            x2 = reshape(mix(pair(2),:,iter),1,[]);

            % 80% scaled DE jumps; 20% unscaled jumps
            if rand < 0.80
                gamma = gammaDE;
            else
                gamma = 1;
            end

            proposal = current + gamma.*(x1-x2) + ...
                jitterScale.*randn(1,dim);

            attempted(c) = attempted(c) + 1;

            lpNew = priorfun(proposal,p);

            if isscalar(lpNew) && isfinite(lpNew)

                lliNew = likfun(proposal,U,X);

                if isnumeric(lliNew) && ...
                        numel(lliNew) == nObs && ...
                        all(isfinite(lliNew(:)))

                    logPostNew = sum(lliNew(:)) + lpNew;
                    logAlpha = logPostNew - logpost(c);

                    if log(rand) < min(0,logAlpha)
                        current = proposal;
                        logpost(c) = logPostNew;
                        accepted(c) = accepted(c) + 1;
                    end
                end
            end

            mix(c,:,iter+1) = current;
        end
    end

    %% Retain post-burn-in samples
    retained = mix(:,:,bur+1:evl+1);
    nRet = size(retained,3);

    % Combine chains into posterior samples-by-parameters
    para = reshape(permute(retained,[3 1 2]),[],dim);

    accrate = accepted ./ max(attempted,1);

    %% Split-chain R-hat
    Rhat = NaN(1,dim);
    half = floor(nRet/2);

    if half >= 2

        split = NaN(half,2*cha,dim);

        for c = 1:cha

            firstHalf = retained(c,:,1:half);
            secondHalf = retained(c,:,nRet-half+1:nRet);

            split(:,2*c-1,:) = permute(firstHalf,[3 1 2]);
            split(:,2*c,:) = permute(secondHalf,[3 1 2]);

        end

        for j = 1:dim

            A = split(:,:,j);

            chainMeans = mean(A,1);
            chainVars = var(A,0,1);

            W = mean(chainVars);
            B = half * var(chainMeans,0,2);

            if W > 0
                varHat = ((half-1)/half)*W + B/half;
                Rhat(j) = sqrt(max(varHat/W,0));
            elseif W == 0 && B == 0
                Rhat(j) = 1;
            else
                Rhat(j) = Inf;
            end
        end
    end

    %% Pointwise log-likelihood for WAIC
    nPost = size(para,1);
    logLikPointwise = NaN(nPost,nObs);

    for s = 1:nPost

        lli = likfun(para(s,:),U,X);

        if ~isnumeric(lli) || numel(lli) ~= nObs || ...
                any(~isfinite(lli(:)))
            error(['Invalid pointwise log-likelihood at posterior ' ...
                'draw %d for family %s.'],s,copulaFamily);
        end

        logLikPointwise(s,:) = lli(:)';
    end

    %% Report results
    fprintf('\nNested %s-%s model\n', ...
        copulaFamily,copulaFamily);

    fprintf('Observations: %d\n',nObs);
    fprintf('Selected covariates: %d\n',p);
    fprintf('Parameters: %d\n',dim);
    fprintf('Posterior draws: %d\n',nPost);

    fprintf('Acceptance rates by chain:\n');
    disp(accrate');

    fprintf('Split-chain R-hat:\n');
    disp(Rhat);

    if sts ~= 1
        warning('sts is retained for compatibility.');
    end

end

