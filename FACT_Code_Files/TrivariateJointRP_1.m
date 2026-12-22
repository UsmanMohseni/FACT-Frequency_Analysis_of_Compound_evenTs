function [Tri_RP_OR, Tri_RP_AND, Tri_RP_OR_st, Tri_RP_AND_st, ...
          RL_var1, RL_var2, RL_var3, RL_var1_st, RL_var2_st, RL_var3_st] = ...
          TrivariateJointRP_1(var1, var2, var3, ...
          params1, params2, params3, st_params1, st_params2, st_params3, ...
          Time, best_fit1, best_fit2, best_fit3, T, NS_teta12, NS_teta23, ...
          S_teta12, S_teta23)

%% Trivariate Vine Copula Structure
A = [1 1 2;
     0 2 1;
     0 0 3];
family = {'frank', 'frank';
          'frank', 0};

nT    = length(T);
nTime = length(Time);

%% Preallocate outputs (year-wise matrices)
Tri_RP_OR      = zeros(nT, nTime);
Tri_RP_AND     = zeros(nT, nTime);
Tri_RP_OR_st   = zeros(nT, nTime);
Tri_RP_AND_st  = zeros(nT, nTime);

RL_var1        = zeros(nT, nTime);
RL_var2        = zeros(nT, nTime);
RL_var3        = zeros(nT, nTime);
RL_var1_st     = zeros(nT, nTime);
RL_var2_st     = zeros(nT, nTime);
RL_var3_st     = zeros(nT, nTime);

%% Loop over each year
for yy = 1:nTime
    %% Step 1: Compute univariate return levels for this year
    RL_var1(:,yy)    = computeReturnLevel_Updated(T, best_fit1, params1, yy);
    RL_var2(:,yy)    = computeReturnLevel_Updated(T, best_fit2, params2, yy);
    RL_var3(:,yy)    = computeReturnLevel_Updated(T, best_fit3, params3, yy);
    
    RL_var1_st(:,yy) = computeReturnLevel_Updated(T, best_fit1, st_params1, yy);
    RL_var2_st(:,yy) = computeReturnLevel_Updated(T, best_fit2, st_params2, yy);
    RL_var3_st(:,yy) = computeReturnLevel_Updated(T, best_fit3, st_params3, yy);
    
    %% Step 2: Compute marginal CDFs
    F1      = computeCDF(RL_var1(:,yy), best_fit1, params1, yy);
    F2      = computeCDF(RL_var2(:,yy), best_fit2, params2, yy);
    F3      = computeCDF(RL_var3(:,yy), best_fit3, params3, yy);
    
    F1_st   = computeCDF(RL_var1_st(:,yy), best_fit1, st_params1, yy);
    F2_st   = computeCDF(RL_var2_st(:,yy), best_fit2, st_params2, yy);
    F3_st   = computeCDF(RL_var3_st(:,yy), best_fit3, st_params3, yy);
    
    %% Step 3: Get 95th percentile copula parameters for this year
    NS_theta12_95 = prctile(NS_teta12(:,yy), 95);
    NS_theta23_95 = prctile(NS_teta23(:,yy), 95);
    S_theta12_95  = prctile(S_teta12(:,yy), 95);
    S_theta23_95  = prctile(S_teta23(:,yy), 95);
    
    %% Step 4: Conditional copula for NS
    NS_U1_given_2 = hfunc(var1(:,yy), var2(:,yy), 'frank', NS_theta12_95);
    NS_U3_given_2 = hfunc(var3(:,yy), var2(:,yy), 'frank', NS_theta23_95);
    [~, NS_theta132, ~, ~] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'frank');
    NS_Tetha = { NS_theta12_95, NS_theta23_95;
                 NS_theta132, [] };
    
    %% Step 5: Conditional copula for S
    S_U1_given_2  = hfunc(var1(:,yy), var2(:,yy), 'frank', S_theta12_95);
    S_U3_given_2  = hfunc(var3(:,yy), var2(:,yy), 'frank', S_theta23_95);
    [~, S_theta132, ~, ~] = copulaselect([S_U1_given_2 S_U3_given_2], 'frank');
    S_Tetha = { S_theta12_95, S_theta23_95;
                S_theta132, [] };
    
    %% Step 6: Compute year-wise trivariate return periods
    for i = 1:nT
        % Non-stationary
        jointCDF_NS = vinecdf_fixed([F1(i), F2(i), F3(i)], A, family, NS_Tetha);
        Tri_RP_OR(i,yy)  = 1 / (1 - jointCDF_NS);
        Tri_RP_AND(i,yy) = 1 / abs(1 - F1(i) - F2(i) - F3(i) + ...
                                   F1(i)*F2(i) + F1(i)*F3(i) + F2(i)*F3(i) - jointCDF_NS);
        
        % Stationary
        jointCDF_S  = vinecdf_fixed([F1_st(i), F2_st(i), F3_st(i)], A, family, S_Tetha);
        Tri_RP_OR_st(i,yy)  = 1 / (1 - jointCDF_S);
        Tri_RP_AND_st(i,yy) = 1 / abs(1 - F1_st(i) - F2_st(i) - F3_st(i) + ...
                                     F1_st(i)*F2_st(i) + F1_st(i)*F3_st(i) + F2_st(i)*F3_st(i) - jointCDF_S);
    end
end

end
