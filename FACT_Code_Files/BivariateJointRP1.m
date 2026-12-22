function [RP_OR, RP_AND, RP_OR_st, RP_AND_st, RL_var1, RL_var2, RL_var1_st, RL_var2_st] = ...
    BivariateJointRP1(var1, var2, teta, st_teta, params1, params2, st_params1, st_params2, ...
    Time, best_fit1, best_fit2, T, CopulaType)

if nargin < 13, CopulaType = 'Frank'; end   % copula chosen in Window V

% JointReturnPeriods: Computes joint OR and AND return periods
% for bivariate data using Frank copula

% Modified: Instead of averaging teta, now uses 95th percentile
% per year (column of teta matrix) to compute year-wise RPs.

%% Step 1: Extract 95th percentile of copula parameter for each year
teta_95 = prctile(teta, 95, 1);       % 1 x Time
st_teta_95 = prctile(st_teta, 95, 1); % 1 x Time

%% Step 2: Initialize outputs (Return periods are matrices now)
nT = length(T);
nTime = length(Time);

RP_OR = zeros(nT, nTime);
RP_AND = zeros(nT, nTime);
RP_OR_st = zeros(nT, nTime);
RP_AND_st = zeros(nT, nTime);

RL_var1 = zeros(nT, nTime);
RL_var2 = zeros(nT, nTime);
RL_var1_st = zeros(nT, nTime);
RL_var2_st = zeros(nT, nTime);

%% Step 3: Loop over years
for tt = 1:nTime
    % Return levels (non-stationary)
    RL_var1(:,tt) = computeReturnLevel_Updated(T, best_fit1, params1, tt);
    RL_var2(:,tt) = computeReturnLevel_Updated(T, best_fit2, params2, tt);

    % Return levels (stationary)
    RL_var1_st(:,tt) = computeReturnLevel_Updated(T, best_fit1, st_params1, tt);
    RL_var2_st(:,tt) = computeReturnLevel_Updated(T, best_fit2, st_params2, tt);

    % Compute marginal CDFs
    F1 = computeCDF(RL_var1(:,tt), best_fit1, params1, tt);
    F2 = computeCDF(RL_var2(:,tt), best_fit2, params2, tt);

    F1_st = computeCDF(RL_var1_st(:,tt), best_fit1, st_params1, tt);
    F2_st = computeCDF(RL_var2_st(:,tt), best_fit2, st_params2, tt);

    % Loop over return periods T
    for i = 1:nT
        % Non-stationary
        % jointCDF = copulacdf('Frank', [F1(i) F2(i)], teta_95(tt));
        jointCDF = copulacdf(CopulaType, [F1(i) F2(i)], teta_95(tt));
        RP_OR(i,tt)  = 1 / (1 - jointCDF);
        RP_AND(i,tt) = 1 / (1 - F1(i) - F2(i) + jointCDF);

        % Stationary
        % jointCDF_st = copulacdf('Frank', [F1_st(i) F2_st(i)], st_teta_95(tt));
        jointCDF_st = copulacdf(CopulaType, [F1_st(i) F2_st(i)], st_teta_95(tt));
        RP_OR_st(i,tt)  = 1 / (1 - jointCDF_st);
        RP_AND_st(i,tt) = 1 / (1 - F1_st(i) - F2_st(i) + jointCDF_st);
    end
end

end
