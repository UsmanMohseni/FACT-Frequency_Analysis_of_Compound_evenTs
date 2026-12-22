function [Tri_RP_OR, Tri_RP_AND, Tri_RP_OR_st, Tri_RP_AND_st, ...
          RL_var1, RL_var2, RL_var3, RL_var1_st, RL_var2_st, RL_var3_st] = ...
          TrivariateJointRP1(var1, var2, var3, jointCDF_NS, jointCDF_ST, ...
          params1, params2, params3, st_params1, st_params2, st_params3, ...
          Time,best_fit1, best_fit2, best_fit3, T,NS_Tetha,S_Tetha)

% Copula structure
A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank', 'frank';
          'frank', 0};

% Number of return periods and years
n = length(T);
nyears = size(params1,2);   % assuming params are given per year

%% Preallocate
Tri_RP_OR     = zeros(n,nyears);
Tri_RP_AND    = zeros(n,nyears);
Tri_RP_OR_st  = zeros(n,nyears);
Tri_RP_AND_st = zeros(n,nyears);

RL_var1    = zeros(n,nyears);
RL_var2    = zeros(n,nyears);
RL_var3    = zeros(n,nyears);
RL_var1_st = zeros(n,nyears);
RL_var2_st = zeros(n,nyears);
RL_var3_st = zeros(n,nyears);

%% Loop over years
for yy = 1:nyears
    % ----- Step 1: pick yearly params -----
    p1  = params1(:,yy);  p2  = params2(:,yy);  p3  = params3(:,yy);
    sp1 = st_params1(:,yy); sp2 = st_params2(:,yy); sp3 = st_params3(:,yy);

    % ----- Step 2: compute return levels -----
    RL_var1(:,yy)    = computeReturnLevel_Updated(T, best_fit1, p1, yy);
    RL_var2(:,yy)    = computeReturnLevel_Updated(T, best_fit2, p2, yy);
    RL_var3(:,yy)    = computeReturnLevel_Updated(T, best_fit3, p3, yy);

    RL_var1_st(:,yy) = computeReturnLevel_Updated(T, best_fit1, sp1, yy);
    RL_var2_st(:,yy) = computeReturnLevel_Updated(T, best_fit2, sp2, yy);
    RL_var3_st(:,yy) = computeReturnLevel_Updated(T, best_fit3, sp3, yy);

    % ----- Step 3: compute marginal CDFs -----
    F1 = computeCDF(RL_var1(:,yy), best_fit1, p1, yy);
    F2 = computeCDF(RL_var2(:,yy), best_fit2, p2, yy);
    F3 = computeCDF(RL_var3(:,yy), best_fit3, p3, yy);

    F1_st = computeCDF(RL_var1_st(:,yy), best_fit1, sp1, yy);
    F2_st = computeCDF(RL_var2_st(:,yy), best_fit2, sp2, yy);
    F3_st = computeCDF(RL_var3_st(:,yy), best_fit3, sp3, yy);

    % ----- Step 4: joint return periods -----
    for i = 1:n
        % Non-stationary
  
 
        jointCDF = vinecdf_fixed([F1(i) F2(i) F3(i)], A, family, NS_Tetha(:,yy));
        Tri_RP_OR(i,yy)  = 1 / (1 - jointCDF);
        Tri_RP_AND(i,yy) = 1 / abs(1 - F1(i) - F2(i) - F3(i) + ...
                                   F1(i)*F2(i) + F1(i)*F3(i) + F2(i)*F3(i) - jointCDF);

        % Stationary
        jointCDF_st = vinecdf_fixed([F1_st(i) F2_st(i) F3_st(i)], A, family, S_Tetha(:,yy));
        Tri_RP_OR_st(i,yy)  = 1 / (1 - jointCDF_st);
        Tri_RP_AND_st(i,yy) = 1 / abs(1 - F1_st(i) - F2_st(i) - F3_st(i) + ...
                                      F1_st(i)*F2_st(i) + F1_st(i)*F3_st(i) + F2_st(i)*F3_st(i) - jointCDF_st);
    end
end

end
