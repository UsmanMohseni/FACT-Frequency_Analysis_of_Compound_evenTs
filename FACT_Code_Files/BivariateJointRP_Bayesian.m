function [RP_OR,RP_OR_lower,RP_OR_upper,...
          RP_AND,RP_AND_lower,RP_AND_upper,...
          RP_OR_st,RP_OR_st_lower,RP_OR_st_upper,...
          RP_AND_st,RP_AND_st_lower,RP_AND_st_upper,...
          RL_var1,RL_var1_lower,RL_var1_upper,...
          RL_var2,RL_var2_lower,RL_var2_upper,...
          RL_var1_st,RL_var1_st_lower,RL_var1_st_upper,...
          RL_var2_st,RL_var2_st_lower,RL_var2_st_upper] = ...
          BivariateJointRP_Bayesian(...
          teta,st_teta,...
          params1,params2,...
          st_params1,st_params2,...
          Time,best_fit1,best_fit2,T)

%==========================================================================
% Fully Bayesian Bivariate Joint Return Period
%
% Bayesian workflow
%
% Posterior parameters
%        ↓
% Return Levels
%        ↓
% Marginal CDFs
%        ↓
% Frank Copula
%        ↓
% Posterior Joint Return Period
%
% Returns posterior median, 10th and 90th percentiles.
%==========================================================================

nTime = length(Time);
nT    = length(T);

nSamples = size(teta,1);

%% Allocate output matrices

RP_OR        = zeros(nT,nTime);
RP_OR_lower  = zeros(nT,nTime);
RP_OR_upper  = zeros(nT,nTime);

RP_AND       = zeros(nT,nTime);
RP_AND_lower = zeros(nT,nTime);
RP_AND_upper = zeros(nT,nTime);

RP_OR_st        = zeros(nT,nTime);
RP_OR_st_lower  = zeros(nT,nTime);
RP_OR_st_upper  = zeros(nT,nTime);

RP_AND_st       = zeros(nT,nTime);
RP_AND_st_lower = zeros(nT,nTime);
RP_AND_st_upper = zeros(nT,nTime);

%% Marginal Return Levels

RL_var1       = zeros(nT,nTime);
RL_var1_lower = zeros(nT,nTime);
RL_var1_upper = zeros(nT,nTime);

RL_var2       = zeros(nT,nTime);
RL_var2_lower = zeros(nT,nTime);
RL_var2_upper = zeros(nT,nTime);

RL_var1_st       = zeros(nT,nTime);
RL_var1_st_lower = zeros(nT,nTime);
RL_var1_st_upper = zeros(nT,nTime);

RL_var2_st       = zeros(nT,nTime);
RL_var2_st_lower = zeros(nT,nTime);
RL_var2_st_upper = zeros(nT,nTime);

%% =======================================================================
% Loop through years
% ========================================================================

for tt = 1:nTime

    fprintf('Processing Year %d of %d\n',tt,nTime);

    %% Posterior Return Levels

    RL1_samples = computeReturnLevelPosterior(...
        T,best_fit1,params1,tt);

    RL2_samples = computeReturnLevelPosterior(...
        T,best_fit2,params2,tt);

    RL1_samples_st = computeReturnLevelPosterior(...
        T,best_fit1,st_params1,tt);

    RL2_samples_st = computeReturnLevelPosterior(...
        T,best_fit2,st_params2,tt);

    %% Posterior summaries of Return Levels

    RL_var1(:,tt)       = median(RL1_samples)';
    RL_var1_lower(:,tt) = prctile(RL1_samples,10)';
    RL_var1_upper(:,tt) = prctile(RL1_samples,90)';

    RL_var2(:,tt)       = median(RL2_samples)';
    RL_var2_lower(:,tt) = prctile(RL2_samples,10)';
    RL_var2_upper(:,tt) = prctile(RL2_samples,90)';

    RL_var1_st(:,tt)       = median(RL1_samples_st)';
    RL_var1_st_lower(:,tt) = prctile(RL1_samples_st,10)';
    RL_var1_st_upper(:,tt) = prctile(RL1_samples_st,90)';

    RL_var2_st(:,tt)       = median(RL2_samples_st)';
    RL_var2_st_lower(:,tt) = prctile(RL2_samples_st,10)';
    RL_var2_st_upper(:,tt) = prctile(RL2_samples_st,90)';

    %% Posterior CDFs

    F1 = computeCDFPosterior(...
        RL1_samples,best_fit1,params1,tt);

    F2 = computeCDFPosterior(...
        RL2_samples,best_fit2,params2,tt);

    F1_st = computeCDFPosterior(...
        RL1_samples_st,best_fit1,st_params1,tt);

    F2_st = computeCDFPosterior(...
        RL2_samples_st,best_fit2,st_params2,tt);

    %% ------------------------------------------------------------
    % Posterior Joint Return Periods
    %
    % (Next section)
    %% ------------------------------------------------------------

end

end
%% ==============================================================
% Posterior Joint Return Periods
% ==============================================================

RP_OR_samples     = zeros(nSamples,nT);
RP_AND_samples    = zeros(nSamples,nT);

RP_OR_samples_st  = zeros(nSamples,nT);
RP_AND_samples_st = zeros(nSamples,nT);

for k = 1:nSamples

    theta_ns = teta(k,tt);
    theta_st = st_teta(k,tt);

    for j = 1:nT

        %%---------------- Nonstationary ------------------------

        jointCDF = copulacdf('Frank',...
            [F1(k,j) F2(k,j)],...
            theta_ns);

        RP_OR_samples(k,j) = 1/(1-jointCDF);

        RP_AND_samples(k,j) = ...
            1/(1-F1(k,j)-F2(k,j)+jointCDF);

        %%---------------- Stationary ---------------------------

        jointCDF_st = copulacdf('Frank',...
            [F1_st(k,j) F2_st(k,j)],...
            theta_st);

        RP_OR_samples_st(k,j) = 1/(1-jointCDF_st);

        RP_AND_samples_st(k,j) = ...
            1/(1-F1_st(k,j)-F2_st(k,j)+jointCDF_st);

    end

end

%% ==============================================================
% Posterior summaries
% ==============================================================

RP_OR(:,tt)       = median(RP_OR_samples)';
RP_OR_lower(:,tt) = prctile(RP_OR_samples,10)';
RP_OR_upper(:,tt) = prctile(RP_OR_samples,90)';

RP_AND(:,tt)       = median(RP_AND_samples)';
RP_AND_lower(:,tt) = prctile(RP_AND_samples,10)';
RP_AND_upper(:,tt) = prctile(RP_AND_samples,90)';

RP_OR_st(:,tt)       = median(RP_OR_samples_st)';
RP_OR_st_lower(:,tt) = prctile(RP_OR_samples_st,10)';
RP_OR_st_upper(:,tt) = prctile(RP_OR_samples_st,90)';

RP_AND_st(:,tt)       = median(RP_AND_samples_st)';
RP_AND_st_lower(:,tt) = prctile(RP_AND_samples_st,10)';
RP_AND_st_upper(:,tt) = prctile(RP_AND_samples_st,90)';



