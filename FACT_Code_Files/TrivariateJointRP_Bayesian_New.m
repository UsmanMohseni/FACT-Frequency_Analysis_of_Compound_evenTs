function [Tri_RP_OR,Tri_RP_OR_lower,Tri_RP_OR_upper,...
          Tri_RP_AND,Tri_RP_AND_lower,Tri_RP_AND_upper,...
          Tri_RP_OR_st,Tri_RP_OR_st_lower,Tri_RP_OR_st_upper,...
          Tri_RP_AND_st,Tri_RP_AND_st_lower,Tri_RP_AND_st_upper,...
          RL_var1_ns,RL_var1_ns_lower,RL_var1_ns_upper,...
          RL_var2_ns,RL_var2_ns_lower,RL_var2_ns_upper,...
          RL_var3_ns,RL_var3_ns_lower,RL_var3_ns_upper,...
          RL_var1_st,RL_var1_st_lower,RL_var1_st_upper,...
          RL_var2_st,RL_var2_st_lower,RL_var2_st_upper,...
          RL_var3_st,RL_var3_st_lower,RL_var3_st_upper] = ...
          TrivariateJointRP_Bayesian_New(...
          params1,params2,params3,...
          st_params1,st_params2,st_params3,...
          best_fit1,best_fit2,best_fit3,...
          T,...
          NS_theta12,NS_theta23,NS_theta132,...
          S_theta12,S_theta23,S_theta132,...
          Time)

%======================================================================
%
% Fully Bayesian Trivariate Joint Return Period
%
% Posterior Marginals
%        ↓
% Posterior Return Levels
%        ↓
% Posterior Vine Copula
%        ↓
% Posterior Joint Return Period
%
%======================================================================

nTime = numel(Time);
nT = numel(T);

nSamples = size(NS_theta12,1);

%% Vine Structure

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank','frank';
          'frank',0};

%% ============================================================
% Allocate memory
%% ============================================================

Tri_RP_OR       = zeros(nT,nTime);
Tri_RP_OR_lower = zeros(nT,nTime);
Tri_RP_OR_upper = zeros(nT,nTime);

Tri_RP_AND       = zeros(nT,nTime);
Tri_RP_AND_lower = zeros(nT,nTime);
Tri_RP_AND_upper = zeros(nT,nTime);

Tri_RP_OR_st       = zeros(nT,nTime);
Tri_RP_OR_st_lower = zeros(nT,nTime);
Tri_RP_OR_st_upper = zeros(nT,nTime);

Tri_RP_AND_st       = zeros(nT,nTime);
Tri_RP_AND_st_lower = zeros(nT,nTime);
Tri_RP_AND_st_upper = zeros(nT,nTime);

%% ------------------------------------------------------------
% Return Levels
%% ------------------------------------------------------------

RL_var1_ns       = zeros(nT,nTime);
RL_var1_ns_lower = zeros(nT,nTime);
RL_var1_ns_upper = zeros(nT,nTime);

RL_var2_ns       = zeros(nT,nTime);
RL_var2_ns_lower = zeros(nT,nTime);
RL_var2_ns_upper = zeros(nT,nTime);

RL_var3_ns       = zeros(nT,nTime);
RL_var3_ns_lower = zeros(nT,nTime);
RL_var3_ns_upper = zeros(nT,nTime);

RL_var1_st       = zeros(nT,nTime);
RL_var1_st_lower = zeros(nT,nTime);
RL_var1_st_upper = zeros(nT,nTime);

RL_var2_st       = zeros(nT,nTime);
RL_var2_st_lower = zeros(nT,nTime);
RL_var2_st_upper = zeros(nT,nTime);

RL_var3_st       = zeros(nT,nTime);
RL_var3_st_lower = zeros(nT,nTime);
RL_var3_st_upper = zeros(nT,nTime);

%% ============================================================
% Loop over years
%% ============================================================

for yy=1:nTime

    fprintf('Processing Year %d of %d\n',yy,nTime);

    %% --------------------------------------------------------
    % Posterior Return Levels
    %% --------------------------------------------------------

    RL1_samples = computeReturnLevelPosterior(...
        T,best_fit1,params1,yy);

    RL2_samples = computeReturnLevelPosterior(...
        T,best_fit2,params2,yy);

    RL3_samples = computeReturnLevelPosterior(...
        T,best_fit3,params3,yy);

    RL1_samples_st = computeReturnLevelPosterior(...
        T,best_fit1,st_params1,yy);

    RL2_samples_st = computeReturnLevelPosterior(...
        T,best_fit2,st_params2,yy);

    RL3_samples_st = computeReturnLevelPosterior(...
        T,best_fit3,st_params3,yy);

    %% --------------------------------------------------------
    % Posterior summaries of Return Levels
    %% --------------------------------------------------------

    RL_var1_ns(:,yy)=median(RL1_samples,1)';
    RL_var1_ns_lower(:,yy)=prctile(RL1_samples,10,1)';
    RL_var1_ns_upper(:,yy)=prctile(RL1_samples,90,1)';

    RL_var2_ns(:,yy)=median(RL2_samples,1)';
    RL_var2_ns_lower(:,yy)=prctile(RL2_samples,10,1)';
    RL_var2_ns_upper(:,yy)=prctile(RL2_samples,90,1)';

    RL_var3_ns(:,yy)=median(RL3_samples,1)';
    RL_var3_ns_lower(:,yy)=prctile(RL3_samples,10,1)';
    RL_var3_ns_upper(:,yy)=prctile(RL3_samples,90,1)';

    RL_var1_st(:,yy)=median(RL1_samples_st,1)';
    RL_var1_st_lower(:,yy)=prctile(RL1_samples_st,10,1)';
    RL_var1_st_upper(:,yy)=prctile(RL1_samples_st,90,1)';

    RL_var2_st(:,yy)=median(RL2_samples_st,1)';
    RL_var2_st_lower(:,yy)=prctile(RL2_samples_st,10,1)';
    RL_var2_st_upper(:,yy)=prctile(RL2_samples_st,90,1)';

    RL_var3_st(:,yy)=median(RL3_samples_st,1)';
    RL_var3_st_lower(:,yy)=prctile(RL3_samples_st,10,1)';
    RL_var3_st_upper(:,yy)=prctile(RL3_samples_st,90,1)';

    %% --------------------------------------------------------
    % Continue with Part 2
    %% --------------------------------------------------------

        %% ============================================================
    % Joint Return Periods
    %
    % Following
    % Shiau (2006)
    % Salvadori & De Michele (2010)
    % Sadegh et al. (2018)
    %
    % u = F(RL) = 1-1/T
    %% ============================================================

    u = 1 - 1./T;

    epsProb = 1e-12;

    Tri_RP_OR_samples      = zeros(nSamples,nT);
    Tri_RP_AND_samples     = zeros(nSamples,nT);

    Tri_RP_OR_samples_st   = zeros(nSamples,nT);
    Tri_RP_AND_samples_st  = zeros(nSamples,nT);

    %% ============================================================
    % Posterior Copula Samples
    %% ============================================================

    for k = 1:nSamples

        %% ---------------- Nonstationary theta ------------------

NS_Tetha = {NS_theta12(yy),NS_theta23(yy);
            NS_theta132(yy),[]};

        %% ----------------- Stationary theta --------------------

S_Tetha = {S_theta12, S_theta23;
           S_theta132, []};

        for j = 1:nT

            F1 = u(j);
            F2 = u(j);
            F3 = u(j);

            %% ===================================================
            % Nonstationary
            %% ===================================================

            jointCDF = vinecdf_fixed([F1 F2 F3],...
                                      A,...
                                      family,...
                                      NS_Tetha);

            jointCDF = min(max(jointCDF,epsProb),1-epsProb);

            %% ---------- OR ----------------------------

            Tri_RP_OR_samples(k,j) = ...
                1/(1-jointCDF);

            %% ---------- AND ---------------------------

            den = 1-F1-F2-F3 ...
                  +F1*F2 ...
                  +F1*F3 ...
                  +F2*F3 ...
                  -jointCDF;

            den = max(den,epsProb);

            Tri_RP_AND_samples(k,j) = ...
                1/den;

            %% ===================================================
            % Stationary
            %% ===================================================

            jointCDF_st = vinecdf_fixed([F1 F2 F3],...
                                         A,...
                                         family,...
                                         S_Tetha);

            jointCDF_st = min(max(jointCDF_st,epsProb),...
                              1-epsProb);

            %% ---------- OR ----------------------------

            Tri_RP_OR_samples_st(k,j) = ...
                1/(1-jointCDF_st);

            %% ---------- AND ---------------------------

            den_st = 1-F1-F2-F3 ...
                     +F1*F2 ...
                     +F1*F3 ...
                     +F2*F3 ...
                     -jointCDF_st;

            den_st = max(den_st,epsProb);

            Tri_RP_AND_samples_st(k,j) = ...
                1/den_st;

        end

    end

    %% ============================================================
    % Posterior summaries
    %% ============================================================

    Tri_RP_OR(:,yy)       = median(Tri_RP_OR_samples,1)';
    Tri_RP_OR_lower(:,yy) = prctile(Tri_RP_OR_samples,10,1)';
    Tri_RP_OR_upper(:,yy) = prctile(Tri_RP_OR_samples,90,1)';

    Tri_RP_AND(:,yy)       = median(Tri_RP_AND_samples,1)';
    Tri_RP_AND_lower(:,yy) = prctile(Tri_RP_AND_samples,10,1)';
    Tri_RP_AND_upper(:,yy) = prctile(Tri_RP_AND_samples,90,1)';

    %% ---------------- Stationary --------------------

    Tri_RP_OR_st(:,yy)       = median(Tri_RP_OR_samples_st,1)';
    Tri_RP_OR_st_lower(:,yy) = prctile(Tri_RP_OR_samples_st,10,1)';
    Tri_RP_OR_st_upper(:,yy) = prctile(Tri_RP_OR_samples_st,90,1)';

    Tri_RP_AND_st(:,yy)       = median(Tri_RP_AND_samples_st,1)';
    Tri_RP_AND_st_lower(:,yy) = prctile(Tri_RP_AND_samples_st,10,1)';
    Tri_RP_AND_st_upper(:,yy) = prctile(Tri_RP_AND_samples_st,90,1)';

end

end
