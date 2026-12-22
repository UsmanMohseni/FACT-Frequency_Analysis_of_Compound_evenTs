function [theta12_post, theta23_post, theta132_post, diagnostics] = ...
    estimateTrivariateVinePosterior(...
    U1,U2,U3,...
    init_theta12,init_theta23,init_theta132,...
    window)

%==========================================================================
% estimateTrivariateVinePosterior
%
% Bayesian estimation of a trivariate Frank C-vine.
%
% Variable ordering:
%   U1 = QR
%   U2 = PR
%   U3 = TWL
%
% Vine:
%   theta12  = QR-PR
%   theta23  = PR-TWL
%   theta132 = QR-TWL | PR
%
% MCMC:
%   5 chains
%   15,000 iterations per chain
%   10,000 burn-in
%   5,000 retained per chain
%   25,000 posterior samples total
%
%==========================================================================

%% ==============================================================
% MCMC settings
%% ==============================================================

nChains = 5;

nIter = 15000;

burnIn = 10000;

nKeep = nIter - burnIn;

nPosterior = nChains*nKeep;

%% ==============================================================
% Prior
%% ==============================================================

prior_mu = 0;

prior_sd = 10;

%% ==============================================================
% Parameter limits
%% ==============================================================

theta_min = -50;

theta_max = 50;

theta_eps = 1e-5;

%% ==============================================================
% Convert inputs to column vectors
%% ==============================================================

U1 = U1(:);
U2 = U2(:);
U3 = U3(:);

%% ==============================================================
% Check data
%% ==============================================================

valid = isfinite(U1) & ...
        isfinite(U2) & ...
        isfinite(U3) & ...
        U1 > 0 & U1 < 1 & ...
        U2 > 0 & U2 < 1 & ...
        U3 > 0 & U3 < 1;

U1 = U1(valid);
U2 = U2(valid);
U3 = U3(valid);

if length(U1) < 5

    error('Not enough valid observations for trivariate vine MCMC.');

end

%% ==============================================================
% Check initial values
%% ==============================================================

init = [...
    init_theta12,...
    init_theta23,...
    init_theta132];

%% ==============================================================
% Storage for chains
%% ==============================================================

theta12_chain  = NaN(nIter,nChains);

theta23_chain  = NaN(nIter,nChains);

theta132_chain = NaN(nIter,nChains);

accept_count = zeros(nChains,3);

%% ==============================================================
% MCMC proposal standard deviations
%% ==============================================================

proposal_sd = [0.10 0.10 0.10];

%% ==============================================================
% START FIVE CHAINS
%% ==============================================================

for c = 1:nChains

    fprintf('\n');
    fprintf('============================================\n');
    fprintf('Starting chain %d of %d\n',c,nChains);
    fprintf('============================================\n');

    %% ----------------------------------------------------------
    % Initial values
    %% ----------------------------------------------------------

    theta12_current  = init(1);

    theta23_current  = init(2);

    theta132_current = init(3);

    %% ----------------------------------------------------------
    % Perturb starting values for different chains
    %% ----------------------------------------------------------

    if c > 1

        theta12_current = ...
            theta12_current + 0.10*randn;

        theta23_current = ...
            theta23_current + 0.10*randn;

        theta132_current = ...
            theta132_current + 0.10*randn;

    end

    %% ----------------------------------------------------------
    % Calculate initial log posterior
    %% ----------------------------------------------------------

    current_logpost = vineLogPosterior(...
        theta12_current,...
        theta23_current,...
        theta132_current,...
        U1,U2,U3,...
        prior_mu,...
        prior_sd,...
        theta_min,...
        theta_max,...
        theta_eps);

    %% ==========================================================
    % MCMC iterations
    %% ==========================================================

    for iter = 1:nIter

        %% ------------------------------------------------------
        % Propose new parameters
        %% ------------------------------------------------------

        theta12_proposed = ...
            theta12_current + ...
            proposal_sd(1)*randn;

        theta23_proposed = ...
            theta23_current + ...
            proposal_sd(2)*randn;

        theta132_proposed = ...
            theta132_current + ...
            proposal_sd(3)*randn;

        %% ------------------------------------------------------
        % Proposed posterior
        %% ------------------------------------------------------

        proposed_logpost = vineLogPosterior(...
            theta12_proposed,...
            theta23_proposed,...
            theta132_proposed,...
            U1,U2,U3,...
            prior_mu,...
            prior_sd,...
            theta_min,...
            theta_max,...
            theta_eps);

        %% ------------------------------------------------------
        % Metropolis-Hastings acceptance
        %% ------------------------------------------------------

        log_alpha = ...
            proposed_logpost - current_logpost;

        if isfinite(proposed_logpost) && ...
                log(rand) < log_alpha

            theta12_current = theta12_proposed;

            theta23_current = theta23_proposed;

            theta132_current = theta132_proposed;

            current_logpost = proposed_logpost;

            accept_count(c,:) = ...
                accept_count(c,:) + 1;

        end

        %% ------------------------------------------------------
        % Store
        %% ------------------------------------------------------

        theta12_chain(iter,c) = theta12_current;

        theta23_chain(iter,c) = theta23_current;

        theta132_chain(iter,c) = theta132_current;

        %% ------------------------------------------------------
        % Progress
        %% ------------------------------------------------------

        if mod(iter,1000) == 0

            fprintf(...
                'Chain %d: %d / %d iterations\n',...
                c,iter,nIter);

        end

    end

end

%% ==============================================================
% Acceptance rates
%% ==============================================================

acceptance_rate = ...
    accept_count ./ nIter;

%% ==============================================================
% Remove burn-in
%% ==============================================================

theta12_burn = ...
    theta12_chain(burnIn+1:end,:);

theta23_burn = ...
    theta23_chain(burnIn+1:end,:);

theta132_burn = ...
    theta132_chain(burnIn+1:end,:);

%% ==============================================================
% Combine chains
%% ==============================================================

theta12_post = theta12_burn(:);

theta23_post = theta23_burn(:);

theta132_post = theta132_burn(:);

%% ==============================================================
% Gelman-Rubin diagnostics
%% ==============================================================

Rhat_theta12 = calculateRhat(theta12_burn);

Rhat_theta23 = calculateRhat(theta23_burn);

Rhat_theta132 = calculateRhat(theta132_burn);

%% ==============================================================
% Diagnostics structure
%% ==============================================================

diagnostics.nChains = nChains;

diagnostics.nIter = nIter;

diagnostics.burnIn = burnIn;

diagnostics.nKeep = nKeep;

diagnostics.nPosterior = nPosterior;

diagnostics.acceptance_rate = acceptance_rate;

diagnostics.Rhat_theta12 = Rhat_theta12;

diagnostics.Rhat_theta23 = Rhat_theta23;

diagnostics.Rhat_theta132 = Rhat_theta132;

%% ==============================================================
% Display
%% ==============================================================

fprintf('\n');
fprintf('============================================\n');
fprintf('MCMC FINISHED\n');
fprintf('============================================\n');

fprintf('Posterior samples: %d\n',nPosterior);

fprintf('\nAcceptance rates:\n');

fprintf('theta12  = %.4f\n',acceptance_rate(1,1));

fprintf('theta23  = %.4f\n',acceptance_rate(1,2));

fprintf('theta132 = %.4f\n',acceptance_rate(1,3));

fprintf('\nGelman-Rubin R-hat:\n');

fprintf('theta12  = %.4f\n',Rhat_theta12);

fprintf('theta23  = %.4f\n',Rhat_theta23);

fprintf('theta132 = %.4f\n',Rhat_theta132);

fprintf('============================================\n');

end


%% ========================================================================
% LOG POSTERIOR
% ========================================================================

function logpost = vineLogPosterior(...
    theta12,...
    theta23,...
    theta132,...
    U1,U2,U3,...
    prior_mu,...
    prior_sd,...
    theta_min,...
    theta_max,...
    theta_eps)

%% ------------------------------------------------------------
% Parameter checks
%% ------------------------------------------------------------

theta = [theta12 theta23 theta132];

if any(~isfinite(theta))

    logpost = -Inf;

    return

end

if any(theta < theta_min) || ...
        any(theta > theta_max)

    logpost = -Inf;

    return

end

if any(abs(theta) < theta_eps)

    logpost = -Inf;

    return

end

%% ============================================================
% Conditional h-functions
%% ============================================================

try

    U1_given_2 = hfunc(...
        U1,...
        U2,...
        'Frank',...
        theta12);

    U3_given_2 = hfunc(...
        U3,...
        U2,...
        'Frank',...
        theta23);

catch

    logpost = -Inf;

    return

end

%% ------------------------------------------------------------
% Numerical protection
%% ------------------------------------------------------------

U1_given_2 = ...
    min(max(U1_given_2,1e-10),1-1e-10);

U3_given_2 = ...
    min(max(U3_given_2,1e-10),1-1e-10);

if any(~isfinite(U1_given_2)) || ...
        any(~isfinite(U3_given_2))

    logpost = -Inf;

    return

end

%% ============================================================
% Pair-copula densities
%% ============================================================

try

    pdf12 = copulapdf(...
        'Frank',...
        [U1 U2],...
        theta12);

    pdf23 = copulapdf(...
        'Frank',...
        [U2 U3],...
        theta23);

    pdf132 = copulapdf(...
        'Frank',...
        [U1_given_2 U3_given_2],...
        theta132);

catch

    logpost = -Inf;

    return

end

%% ------------------------------------------------------------
% Protect against zero/negative/nonfinite values
%% ------------------------------------------------------------

if any(~isfinite(pdf12)) || ...
        any(~isfinite(pdf23)) || ...
        any(~isfinite(pdf132)) || ...
        any(pdf12 <= 0) || ...
        any(pdf23 <= 0) || ...
        any(pdf132 <= 0)

    logpost = -Inf;

    return

end

%% ============================================================
% Vine log likelihood
%
% log L =
% sum log(c12)
% + sum log(c23)
% + sum log(c13|2)
%% ============================================================

loglik = ...
    sum(log(pdf12)) + ...
    sum(log(pdf23)) + ...
    sum(log(pdf132));

%% ============================================================
% Normal priors
%% ============================================================

logprior12 = ...
    -0.5*((theta12-prior_mu)/prior_sd)^2 ...
    -log(prior_sd*sqrt(2*pi));

logprior23 = ...
    -0.5*((theta23-prior_mu)/prior_sd)^2 ...
    -log(prior_sd*sqrt(2*pi));

logprior132 = ...
    -0.5*((theta132-prior_mu)/prior_sd)^2 ...
    -log(prior_sd*sqrt(2*pi));

%% ============================================================
% Posterior
%% ============================================================

logpost = ...
    loglik + ...
    logprior12 + ...
    logprior23 + ...
    logprior132;

end


%% ========================================================================
% GELMAN-RUBIN R-HAT
% ========================================================================

function Rhat = calculateRhat(chains)

% chains:
% rows    = iterations
% columns = chains

[n,m] = size(chains);

%% Chain means

chainMeans = mean(chains,1);

%% Overall mean

overallMean = mean(chainMeans);

%% Between-chain variance

B = n/(m-1) * ...
    sum((chainMeans-overallMean).^2);

%% Within-chain variance

W = mean(var(chains,0,1));

%% Estimated posterior variance

Vhat = ...
    ((n-1)/n)*W + ...
    B/n;

%% R-hat

Rhat = sqrt(Vhat/W);

end