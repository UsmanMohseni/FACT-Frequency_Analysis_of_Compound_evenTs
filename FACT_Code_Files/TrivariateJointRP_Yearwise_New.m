function [Tri_RP_OR, Tri_RP_AND, Tri_RP_OR_st, Tri_RP_AND_st, ...
          RL_var1_ns, RL_var2_ns, RL_var3_ns, RL_var1_st, RL_var2_st, RL_var3_st] = ...
          TrivariateJointRP_Yearwise(var1, var2, var3, ...
                                     params1, params2, params3, ...
                                     st_params1, st_params2, st_params3, ...
                                     best_fit1, best_fit2, best_fit3, ...
                                     T, NS_theta12, NS_theta23, NS_theta132, ...
                                     S_theta12, S_theta23, S_theta132,Time,Vine_Family)

if nargin < 21, Vine_Family = {'frank', 'frank'; 'frank', 0}; end   % vine copulas: pairs from Window V

%% Step 0: Sizes
% [nSamples, nYears] = size(var1);
% nT = length(T);
nT = length(T);
nTime = length(Time);


%% Step 1: Vine structure
A = [1 1 2;
     0 2 1;
     0 0 3];
% family = {'frank', 'frank';
%           'frank', 0};
family = Vine_Family;

%% Step 2: Preallocate outputs
Tri_RP_OR      = zeros(nT, nTime);
Tri_RP_AND     = zeros(nT, nTime);
Tri_RP_OR_st   = zeros(nT, nTime);
Tri_RP_AND_st  = zeros(nT, nTime);

RL_var1_ns     = zeros(nT, nTime);
RL_var2_ns     = zeros(nT, nTime);
RL_var3_ns     = zeros(nT, nTime);
RL_var1_st     = zeros(nT, nTime);
RL_var2_st     = zeros(nT, nTime);
RL_var3_st     = zeros(nT, nTime);

%% ---- Stationary theta (fixed) ----
S_Tetha  = {S_theta12, S_theta23;
            S_theta132, []};  % no year indexing needed

%% Step 3: Loop over years
for yy = 1:nTime
    
    % ---- Extract scalar theta values for this year (non-stationary) ----
    NS_Tetha = { NS_theta12(yy), NS_theta23(yy);
                 NS_theta132(yy), [] };

    % ---- Compute univariate return levels ----
    RL_var1_ns(:,yy) = computeReturnLevel_Updated(T, best_fit1, params1, yy);
    RL_var2_ns(:,yy) = computeReturnLevel_Updated(T, best_fit2, params2, yy);
    RL_var3_ns(:,yy) = computeReturnLevel_Updated(T, best_fit3, params3, yy);

    RL_var1_st(:,yy) = computeReturnLevel_Updated(T, best_fit1, st_params1, yy);
    RL_var2_st(:,yy) = computeReturnLevel_Updated(T, best_fit2, st_params2, yy);
    RL_var3_st(:,yy) = computeReturnLevel_Updated(T, best_fit3, st_params3, yy);

    %% ---- Loop over return periods ----
    for i = 1:nT
        % ---- Compute marginal CDFs ----
        F1_ns = computeCDF(RL_var1_ns(i,yy), best_fit1, params1, yy);
        F2_ns = computeCDF(RL_var2_ns(i,yy), best_fit2, params2, yy);
        F3_ns = computeCDF(RL_var3_ns(i,yy), best_fit3, params3, yy);

        F1_st = computeCDF(RL_var1_st(i,yy), best_fit1, st_params1, yy);
        F2_st = computeCDF(RL_var2_st(i,yy), best_fit2, st_params2, yy);
        F3_st = computeCDF(RL_var3_st(i,yy), best_fit3, st_params3, yy);

        % ---- Trivariate joint return periods ----
        jointCDF_ns = vinecdf_fixed([F1_ns, F2_ns, F3_ns], A, family, NS_Tetha);
        Tri_RP_OR(i,yy)  = 1 / (1 - jointCDF_ns);
        Tri_RP_AND(i,yy) = 1 / abs(1 - F1_ns - F2_ns - F3_ns + ...
                                   F1_ns*F2_ns + F1_ns*F3_ns + F2_ns*F3_ns - jointCDF_ns);

        jointCDF_st = vinecdf_fixed([F1_st, F2_st, F3_st], A, family, S_Tetha);
        Tri_RP_OR_st(i,yy)  = 1 / (1 - jointCDF_st);
        Tri_RP_AND_st(i,yy) = 1 / abs(1 - F1_st - F2_st - F3_st + ...
                                       F1_st*F2_st + F1_st*F3_st + F2_st*F3_st - jointCDF_st);
    end
end

end
