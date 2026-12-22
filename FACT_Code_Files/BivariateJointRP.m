function [RP_OR, RP_AND, RP_OR_st, RP_AND_st, RL_var1, RL_var2, RL_var1_st, RL_var2_st] = ...
    BivariateJointRP(var1, var2, teta, st_teta, params1, params2, st_params1, st_params2, ...
    Time, best_fit1, best_fit2, T)

% JointReturnPeriods: Computes joint OR and AND return periods
% for bivariate data using Frank copula
%
% Inputs:
%   var1, var2       : observed data series
%   teta, st_teta    : copula parameters (non-stationary, stationary)
%   params1, params2 : marginal distribution parameters
%   st_params1, st_params2 : marginal parameters for stationary case
%   Time             : time vector
%   best_fit1, best_fit2 : marginal distribution type ('gev','gp','lognormal','gamma')
%   T                : univariate return periods (vector, e.g., [2 5 10 25 50 100])
%
% Outputs:
%   RP_OR, RP_AND         : joint return periods (OR and AND) non-stationary
%   RP_OR_st, RP_AND_st   : joint return periods (OR and AND) stationary
%   RL_var1, RL_var2      : univariate return levels (non-stationary)
%   RL_var1_st, RL_var2_st: univariate return levels (stationary)

%% Select time index (95th percentile)
X = ceil(prctile(Time,95));

% Average copula parameters over selected time
teta = mean(teta(:, X));
st_teta = mean(st_teta(:, X));


% teta_95 = prctile(teta, 95, 1);       % 1 x Time
% st_teta_95 = prctile(st_teta, 95, 1); % 1 x Time

%% Compute marginal return levels for var1
RL_var1 = computeReturnLevel_Updated(T, best_fit1, params1, X);
RL_var1_st = computeReturnLevel_Updated(T, best_fit1, st_params1, X);

%% Compute marginal return levels for var2
RL_var2 = computeReturnLevel_Updated(T, best_fit2, params2, X);
RL_var2_st = computeReturnLevel_Updated(T, best_fit2, st_params2, X);

%% Compute marginal CDFs for each return level
F1 = computeCDF(RL_var1, best_fit1, params1, X);
F2 = computeCDF(RL_var2, best_fit2, params2, X);

F1_st = computeCDF(RL_var1_st, best_fit1, st_params1, X);
F2_st = computeCDF(RL_var2_st, best_fit2, st_params2, X);

%% Compute joint return periods using Frank copula
RP_OR = zeros(size(T));
RP_AND = zeros(size(T));
RP_OR_st = zeros(size(T));
RP_AND_st = zeros(size(T));

for i = 1:length(T)
    % Non-stationary
    jointCDF = copulacdf('Frank', [F1(i) F2(i)], teta);
    RP_OR(i) = 1 / (1 - jointCDF);
    RP_AND(i) = 1 / (1 - F1(i) - F2(i) + jointCDF);

    % Stationary
    jointCDF_st = copulacdf('Frank', [F1_st(i) F2_st(i)], st_teta);
    RP_OR_st(i) = 1 / (1 - jointCDF_st);
    RP_AND_st(i) = 1 / (1 - F1_st(i) - F2_st(i) + jointCDF_st);
end

end


