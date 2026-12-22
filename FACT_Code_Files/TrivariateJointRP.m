function [Tri_RP_OR, Tri_RP_AND, Tri_RP_OR_st, Tri_RP_AND_st, ...
          RL_var1, RL_var2, RL_var3, RL_var1_st, RL_var2_st, RL_var3_st] = ...
          TrivariateJointRP(var1, var2, var3, jointCDF_NS, jointCDF_ST, ...
          params1, params2, params3, st_params1, st_params2, st_params3, ...
          Time,best_fit1, best_fit2, best_fit3, T,NS_Tetha,S_Tetha)

 A = [1 1 2;
      0 2 1;
      0 0 3];

family = {'frank', 'frank';
          'frank', 0};

X = ceil(prctile(Time,95));

% Average copula parameters over selected time
% teta = mean(teta(:, X));
% st_teta = mean(st_teta(:, X));

%% Compute univariate return levels
RL_var1 = computeReturnLevel_Updated(T, best_fit1, params1, X);
RL_var2 = computeReturnLevel_Updated(T, best_fit2, params2, X);
RL_var3 = computeReturnLevel_Updated(T, best_fit3, params3, X);

RL_var1_st = computeReturnLevel_Updated(T, best_fit1, st_params1, X);
RL_var2_st = computeReturnLevel_Updated(T, best_fit2, st_params2, X);
RL_var3_st = computeReturnLevel_Updated(T, best_fit3, st_params3, X);

%% Compute marginal CDFs for each return level
F1 = computeCDF(RL_var1, best_fit1, params1, X);
F2 = computeCDF(RL_var2, best_fit2, params2, X);
F3 = computeCDF(RL_var3, best_fit3, params3, X);

F1_st = computeCDF(RL_var1_st, best_fit1, st_params1, X);
F2_st = computeCDF(RL_var2_st, best_fit2, st_params2, X);
F3_st = computeCDF(RL_var3_st, best_fit3, st_params3, X);

%% Preallocate
n = length(T);
Tri_RP_OR = zeros(n,1);
Tri_RP_AND = zeros(n,1);
Tri_RP_OR_st = zeros(n,1);
Tri_RP_AND_st = zeros(n,1);

%% Compute trivariate joint return periods
for i = 1:n
    % Non-stationary

    
    jointCDF = vinecdf_fixed([F1(i) F2(i) F3(i)], A, family, NS_Tetha);
    Tri_RP_OR(i)  = 1 / (1 - jointCDF);
    Tri_RP_AND(i) = 1 / abs(1 - F1(i) - F2(i) - F3(i) + ...
                         F1(i)*F2(i) + F1(i)*F3(i) + F2(i)*F3(i) - jointCDF);

    % Stationary
    jointCDF_st =vinecdf_fixed([F1_st(i) F2_st(i) F3_st(i)], A, family, S_Tetha);
    Tri_RP_OR_st(i)  = 1 / (1 - jointCDF_st );
    Tri_RP_AND_st(i) = 1 / abs(1 - F1_st(i) - F2_st(i) - F3_st(i) + ...
                            F1_st(i)*F2_st(i) + F1_st(i)*F3_st(i) + F2_st(i)*F3_st(i) - jointCDF_st );
end

end
