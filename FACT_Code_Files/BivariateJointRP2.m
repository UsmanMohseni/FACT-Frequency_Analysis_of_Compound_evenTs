function [RP_OR_95, RP_AND_95, RP_OR_st_95, RP_AND_st_95, ...
          RP_OR_50, RP_AND_50, RP_OR_st_50, RP_AND_st_50, ...
          RP_OR_5, RP_AND_5, RP_OR_st_5, RP_AND_st_5, ...
          RL_var1, RL_var2, RL_var1_st, RL_var2_st] = ...
    BivariateJointRP2(var1, var2, teta, st_teta, params1, params2, st_params1, st_params2, ...
    Time, best_fit1, best_fit2, T)

% JointReturnPeriods: Computes joint OR and AND return periods
% for bivariate data using Frank copula
% Includes 95th, 50th (median), and 5th percentile of copula parameter.

%% Step 1: Extract percentiles of copula parameter for each year
teta_95 = prctile(teta, 95, 1);       
teta_50 = prctile(teta, 50, 1);       
teta_5  = prctile(teta, 5, 1);       

st_teta_95 = prctile(st_teta, 95, 1); 
st_teta_50 = prctile(st_teta, 50, 1); 
st_teta_5  = prctile(st_teta, 5, 1);  

%% Step 2: Initialize outputs
nT = length(T);
nTime = length(Time);

% 95th percentile
RP_OR_95     = zeros(nT, nTime);
RP_AND_95    = zeros(nT, nTime);
RP_OR_st_95  = zeros(nT, nTime);
RP_AND_st_95 = zeros(nT, nTime);

% 50th percentile
RP_OR_50     = zeros(nT, nTime);
RP_AND_50    = zeros(nT, nTime);
RP_OR_st_50  = zeros(nT, nTime);
RP_AND_st_50 = zeros(nT, nTime);

% 5th percentile
RP_OR_5     = zeros(nT, nTime);
RP_AND_5    = zeros(nT, nTime);
RP_OR_st_5  = zeros(nT, nTime);
RP_AND_st_5 = zeros(nT, nTime);

% Return levels
RL_var1     = zeros(nT, nTime);
RL_var2     = zeros(nT, nTime);
RL_var1_st  = zeros(nT, nTime);
RL_var2_st  = zeros(nT, nTime);

%% Step 3: Loop over years
for tt = 1:nTime
    % Return levels (non-stationary)
    RL_var1(:,tt) = computeReturnLevel_Updated(T, best_fit1, params1, tt);
    RL_var2(:,tt) = computeReturnLevel_Updated(T, best_fit2, params2, tt);

    % Return levels (stationary)
    RL_var1_st(:,tt) = computeReturnLevel_Updated(T, best_fit1, st_params1, tt);
    RL_var2_st(:,tt) = computeReturnLevel_Updated(T, best_fit2, st_params2, tt);

    % Compute marginal CDFs
    F1    = computeCDF(RL_var1(:,tt), best_fit1, params1, tt);
    F2    = computeCDF(RL_var2(:,tt), best_fit2, params2, tt);
    F1_st = computeCDF(RL_var1_st(:,tt), best_fit1, st_params1, tt);
    F2_st = computeCDF(RL_var2_st(:,tt), best_fit2, st_params2, tt);

    % Loop over return periods T
    for i = 1:nT
        %% Non-stationary: 95th
        jointCDF = copulacdf('Frank', [F1(i) F2(i)], teta_95(tt));
        RP_OR_95(i,tt)  = 1 / (1 - jointCDF);
        RP_AND_95(i,tt) = 1 / (1 - F1(i) - F2(i) + jointCDF);

        %% Stationary: 95th
        jointCDF_st = copulacdf('Frank', [F1_st(i) F2_st(i)], st_teta_95(tt));
        RP_OR_st_95(i,tt)  = 1 / (1 - jointCDF_st);
        RP_AND_st_95(i,tt) = 1 / (1 - F1_st(i) - F2_st(i) + jointCDF_st);

        %% Non-stationary: 50th
        jointCDF_50 = copulacdf('Frank', [F1(i) F2(i)], teta_50(tt));
        RP_OR_50(i,tt)  = 1 / (1 - jointCDF_50);
        RP_AND_50(i,tt) = 1 / (1 - F1(i) - F2(i) + jointCDF_50);

        %% Stationary: 50th
        jointCDF_st_50 = copulacdf('Frank', [F1_st(i) F2_st(i)], st_teta_50(tt));
        RP_OR_st_50(i,tt)  = 1 / (1 - jointCDF_st_50);
        RP_AND_st_50(i,tt) = 1 / (1 - F1_st(i) - F2_st(i) + jointCDF_st_50);

        %% Non-stationary: 5th
        jointCDF_5 = copulacdf('Frank', [F1(i) F2(i)], teta_5(tt));
        RP_OR_5(i,tt)  = 1 / (1 - jointCDF_5);
        RP_AND_5(i,tt) = 1 / (1 - F1(i) - F2(i) + jointCDF_5);

        %% Stationary: 5th
        jointCDF_st_5 = copulacdf('Frank', [F1_st(i) F2_st(i)], st_teta_5(tt));
        RP_OR_st_5(i,tt)  = 1 / (1 - jointCDF_st_5);
        RP_AND_st_5(i,tt) = 1 / (1 - F1_st(i) - F2_st(i) + jointCDF_st_5);
    end
end

end
