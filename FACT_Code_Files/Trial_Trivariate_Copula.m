
clc;
clear all;

load("E:\Compound_Flooding\Data\Overall_Result_Updated\Paradip\NSMCFFA_CCF_Paradip.mat")


%% Trivariate CDF with Year-wise 95th Percentile Copula Parameter

% Inputs:
% sta_CDF_QR, sta_CDF_PR, sta_CDF_TWL : stationary pseudo-observations (samples x years)
% CDF_QR, CDF_PR, CDF_TWL             : non-stationary pseudo-observations (samples x years)
% sta_teta_PR_QR, sta_teta_PR_TWL     : stationary copula parameters (samples x years)
% teta_PR_QR, teta_PR_TWL             : non-stationary copula parameters (samples x years)

%% Step 0: Dimensions
nSamples = size(sta_CDF_QR, 1);  % 25005
nYears   = size(sta_CDF_QR, 2);  % 43

%% Step 1: Define vine structure
A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank', 'frank';
          'frank', 0};

%% Step 2: Compute 95th percentile copula parameters per year
S_theta12_95 = prctile(sta_teta_PR_QR, 95, 1);   % 1 x nYears
S_theta23_95 = prctile(sta_teta_PR_TWL, 95, 1);

NS_theta12_95 = prctile(teta_PR_QR, 95, 1);
NS_theta23_95 = prctile(teta_PR_TWL, 95, 1);

%% Step 3: Preallocate outputs
S_Trivariate_CDF_summary  = zeros(1, nYears);
NS_Trivariate_CDF_summary = zeros(1, nYears);

% Store yearly θ132
S_theta132_vec  = zeros(1, nYears);
NS_theta132_vec = zeros(1, nYears);

%% Step 4: Loop over years
for yy = 1:nYears
    % 4a) Stationary conditional transforms
    S_U1_given_2 = hfunc(sta_CDF_QR(:,yy), sta_CDF_PR(:,yy), 'frank', S_theta12_95(yy));
    S_U3_given_2 = hfunc(sta_CDF_TWL(:,yy), sta_CDF_PR(:,yy), 'frank', S_theta23_95(yy));
    
    % Fit conditional copula c13|2 (Frank) for this year
    [~, S_theta132, ~, ~] = copulaselect([S_U1_given_2 S_U3_given_2], 'frank');
    S_theta132_vec(yy) = S_theta132;  % store per year
   
    
    % Construct theta cell array
    S_Tetha = { S_theta12_95(yy), S_theta23_95(yy);
                S_theta132_vec(yy), [] };
    
    % Compute vine CDF per sample
    tmp_CDF_S = vinecdf_fixed([sta_CDF_QR(:,yy), sta_CDF_PR(:,yy), sta_CDF_TWL(:,yy)], A, family, S_Tetha);
    
    % Store 95th percentile CDF for the year
    S_Trivariate_CDF_summary(yy) = prctile(tmp_CDF_S, 95);
    
    %% 4b) Non-stationary conditional transforms
    NS_U1_given_2 = hfunc(CDF_QR(:,yy), CDF_PR(:,yy), 'frank', NS_theta12_95(yy));
    NS_U3_given_2 = hfunc(CDF_TWL(:,yy), CDF_PR(:,yy), 'frank', NS_theta23_95(yy));
    
    [~, NS_theta132, ~, ~] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'frank');
    NS_theta132_vec(yy) = NS_theta132;  % store per year
    
    NS_Tetha = { NS_theta12_95(yy), NS_theta23_95(yy);
                 NS_theta132_vec(yy), [] };
    
    tmp_CDF_NS = vinecdf_fixed([CDF_QR(:,yy), CDF_PR(:,yy), CDF_TWL(:,yy)], A, family, NS_Tetha);
    
    NS_Trivariate_CDF_summary(yy) = prctile(tmp_CDF_NS, 95);
end

 


