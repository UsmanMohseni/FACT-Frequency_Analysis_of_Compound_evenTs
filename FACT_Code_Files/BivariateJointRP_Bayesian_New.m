function [RP_OR,RP_OR_lower,RP_OR_upper,...
          RP_AND,RP_AND_lower,RP_AND_upper,...
          RP_OR_st,RP_OR_st_lower,RP_OR_st_upper,...
          RP_AND_st,RP_AND_st_lower,RP_AND_st_upper,...
          RL_var1,RL_var1_lower,RL_var1_upper,...
          RL_var2,RL_var2_lower,RL_var2_upper,...
          RL_var1_st,RL_var1_st_lower,RL_var1_st_upper,...
          RL_var2_st,RL_var2_st_lower,RL_var2_st_upper] = ...
          BivariateJointRP_Bayesian_New(...
          teta,st_teta,...
          params1,params2,...
          st_params1,st_params2,...
          Time,best_fit1,best_fit2,T)

%==========================================================================
% Fully Bayesian Joint Return Period Analysis
%
% Computes:
%
%   • OR Joint Return Period
%   • AND Joint Return Period
%
% using posterior samples of the Frank copula parameter.
%
% Marginal return levels are estimated from posterior marginal parameters,
% while joint return periods are computed following
%
% Shiau (2006)
% Salvadori & De Michele (2010)
% Sadegh et al. (2018)
%
%==========================================================================

%% Number of years and return periods

nTime    = numel(Time);
nT       = numel(T);
nSamples = size(teta,1);

%% ==============================================================
% Allocate memory
% ==============================================================

RP_OR        = zeros(nT,nTime);
RP_OR_lower  = zeros(nT,nTime);
RP_OR_upper  = zeros(nT,nTime);

RP_AND        = zeros(nT,nTime);
RP_AND_lower  = zeros(nT,nTime);
RP_AND_upper  = zeros(nT,nTime);

RP_OR_st        = zeros(nT,nTime);
RP_OR_st_lower  = zeros(nT,nTime);
RP_OR_st_upper  = zeros(nT,nTime);

RP_AND_st        = zeros(nT,nTime);
RP_AND_st_lower  = zeros(nT,nTime);
RP_AND_st_upper  = zeros(nT,nTime);

%% --------------------------------------------------------------
% Marginal Return Levels
%% --------------------------------------------------------------

RL_var1        = zeros(nT,nTime);
RL_var1_lower  = zeros(nT,nTime);
RL_var1_upper  = zeros(nT,nTime);

RL_var2        = zeros(nT,nTime);
RL_var2_lower  = zeros(nT,nTime);
RL_var2_upper  = zeros(nT,nTime);

RL_var1_st       = zeros(nT,nTime);
RL_var1_st_lower = zeros(nT,nTime);
RL_var1_st_upper = zeros(nT,nTime);

RL_var2_st       = zeros(nT,nTime);
RL_var2_st_lower = zeros(nT,nTime);
RL_var2_st_upper = zeros(nT,nTime);

%% ==============================================================
% Loop over years
%% ==============================================================

for tt = 1:nTime

    fprintf('Processing year %d of %d\n',tt,nTime);

    %% ----------------------------------------------------------
    % Posterior Return Levels
    %% ----------------------------------------------------------

    RL1_samples = computeReturnLevelPosterior(...
        T,best_fit1,params1,tt);

    RL2_samples = computeReturnLevelPosterior(...
        T,best_fit2,params2,tt);

    RL1_samples_st = computeReturnLevelPosterior(...
        T,best_fit1,st_params1,tt);

    RL2_samples_st = computeReturnLevelPosterior(...
        T,best_fit2,st_params2,tt);

    %% ----------------------------------------------------------
    % Posterior summaries of Return Levels
    %% ----------------------------------------------------------

    RL_var1(:,tt)       = median(RL1_samples,1)';
    RL_var1_lower(:,tt) = prctile(RL1_samples,10,1)';
    RL_var1_upper(:,tt) = prctile(RL1_samples,90,1)';

    RL_var2(:,tt)       = median(RL2_samples,1)';
    RL_var2_lower(:,tt) = prctile(RL2_samples,10,1)';
    RL_var2_upper(:,tt) = prctile(RL2_samples,90,1)';

    RL_var1_st(:,tt)       = median(RL1_samples_st,1)';
    RL_var1_st_lower(:,tt) = prctile(RL1_samples_st,10,1)';
    RL_var1_st_upper(:,tt) = prctile(RL1_samples_st,90,1)';

    RL_var2_st(:,tt)       = median(RL2_samples_st,1)';
    RL_var2_st_lower(:,tt) = prctile(RL2_samples_st,10,1)';
    RL_var2_st_upper(:,tt) = prctile(RL2_samples_st,90,1)';

    %% ----------------------------------------------------------
    % Joint Return Periods
    %
    % Continue with Part 2
    %% ----------------------------------------------------------

        %% ==========================================================
    % Joint Return Periods
    %
    % Equations:
    %
    % OR  : T = 1/(1-C(u,v))
    % AND : T = 1/(1-u-v+C(u,v))
    %
    % where
    % u = F(RL) = 1-1/T
    %
    % Following
    % Shiau (2006)
    % Salvadori & De Michele (2010)
    % Sadegh et al. (2018)
    %% ==========================================================

    u = 1 - 1./T;
    v = u;

    epsProb = 1e-12;

    RP_OR_samples     = zeros(nSamples,nT);
    RP_AND_samples    = zeros(nSamples,nT);

    RP_OR_samples_st  = zeros(nSamples,nT);
    RP_AND_samples_st = zeros(nSamples,nT);

    %% ----------------------------------------------------------
    % Posterior Copula Samples
    %% ----------------------------------------------------------

    for k = 1:nSamples

        theta_ns = teta(k,tt);
        theta_st = st_teta(k,tt);

        for j = 1:nT

            %%================ NONSTATIONARY =====================

            jointCDF = copulacdf(...
                'Frank',...
                [u(j) v(j)],...
                theta_ns);

            jointCDF = min(max(jointCDF,epsProb),1-epsProb);

            %% OR Return Period

            RP_OR_samples(k,j) = 1/(1-jointCDF);

            %% AND Return Period

            den = 1-u(j)-v(j)+jointCDF;
            den = max(den,epsProb);

            RP_AND_samples(k,j) = 1/den;

            %%================= STATIONARY =======================

            jointCDF_st = copulacdf(...
                'Frank',...
                [u(j) v(j)],...
                theta_st);

            jointCDF_st = min(max(jointCDF_st,epsProb),...
                              1-epsProb);

            %% OR Return Period

            RP_OR_samples_st(k,j) = ...
                1/(1-jointCDF_st);

            %% AND Return Period

            den_st = 1-u(j)-v(j)+jointCDF_st;
            den_st = max(den_st,epsProb);

            RP_AND_samples_st(k,j) = ...
                1/den_st;

        end

    end

    %% ----------------------------------------------------------
    % Posterior summaries of Joint Return Period
    %% ----------------------------------------------------------

    RP_OR(:,tt)       = median(RP_OR_samples,1)';
    RP_OR_lower(:,tt) = prctile(RP_OR_samples,10,1)';
    RP_OR_upper(:,tt) = prctile(RP_OR_samples,90,1)';

    RP_AND(:,tt)       = median(RP_AND_samples,1)';
    RP_AND_lower(:,tt) = prctile(RP_AND_samples,10,1)';
    RP_AND_upper(:,tt) = prctile(RP_AND_samples,90,1)';

    %% ---------------- Stationary -----------------------------

    RP_OR_st(:,tt)       = median(RP_OR_samples_st,1)';
    RP_OR_st_lower(:,tt) = prctile(RP_OR_samples_st,10,1)';
    RP_OR_st_upper(:,tt) = prctile(RP_OR_samples_st,90,1)';

    RP_AND_st(:,tt)       = median(RP_AND_samples_st,1)';
    RP_AND_st_lower(:,tt) = prctile(RP_AND_samples_st,10,1)';
    RP_AND_st_upper(:,tt) = prctile(RP_AND_samples_st,90,1)';

end

end