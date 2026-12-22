
clc;
clear all;

load("E:\Compound_Flooding\Data\Overall_Result\Paradip\NSMCFFA_CCF_Paradip.mat"); 




% Stationary Conditional copula pair

% Inputs:
% u: n x 3 pseudo-observations (columns are 1,2,3)
% fam12, theta12: fitted family/param for c12
% fam23, theta23: fitted family/param for c23
%  cand = {'frank'};

S_U1 = sta_CDF_QR; S_U2 = sta_CDF_PR; S_U3 = sta_CDF_TWL;

S_theta12 = mean(mean(sta_teta_PR_QR(:,:)));
S_theta23 = mean(mean(sta_teta_PR_TWL(:,:)));

% 1) conditional transforms via h-functions from your package
S_U1_given_2 = hfunc(S_U1, S_U2, 'frank', S_theta12);   % F_{1|2}(U1|U2)
S_U3_given_2 = hfunc(S_U3, S_U2, 'frank', S_theta23);   % F_{3|2}(U3|U2)

% 2) fit c13;2 on these conditional pseudo-obs
[S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_U1_given_2 S_U3_given_2], 'frank');

% fam132 and theta132 are the family and parameter(s) of c13;2



%% Non-Stationary Conditional copula pair

% Inputs:
% u: n x 3 pseudo-observations (columns are 1,2,3)
% fam12, theta12: fitted family/param for c12
% fam23, theta23: fitted family/param for c23
% cand: cell array of candidate families for c13;2, e.g. {'gauss','t','frank','clayton','gumbel'}


NS_U1 = CDF_QR; NS_U2 = CDF_PR; NS_U3 = CDF_TWL;

NS_theta12 = mean(mean(teta_PR_QR(:,:)));
NS_theta23 = mean(mean(teta_PR_TWL(:,:)));

% 1) conditional transforms via h-functions from your package
NS_U1_given_2 = hfunc(NS_U1, NS_U2, 'frank', NS_theta12);   % F_{1|2}(U1|U2)
NS_U3_given_2 = hfunc(NS_U3, NS_U2, 'frank', NS_theta23);   % F_{3|2}(U3|U2)

% 2) fit c13;2 on these conditional pseudo-obs
[NS_fam132, NS_theta132, NS_loglik132, NS_mcrit132] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'frank');

% fam132 and theta132 are the family and parameter(s) of c13;2


% %% Joint Tri-variate Copula
% 
% % Stationary Condition
% % Inputs
% 
% A = [1 1 2;
%      0 2 1;
%      0 0 3];
% 
% family = {'frank','frank';'frank','frank'}; 
% 
% S_Tetha = {S_theta12, S_theta23, 0;
%            S_theta132, 0,       0;
%           0,         0,        0};
% 
% S_Trivariate_CDF = vinecdf([S_U1 S_U2 S_U3],A,family,S_Tetha);
% 
% 
% % Non- Stationary Condition
% % Inputs
% 
% A = [1 1 2;
%      0 2 1;
%      0 0 3];
% 
% family = {'frank','frank';'frank','frank'}; 
% 
% NS_Tetha = {NS_theta12, NS_theta23, 0;
%            NS_theta132, 0,       0;
%           0,         0,        0};
% 
% NS_Trivariate_CDF = vinecdf([NS_U1 NS_U2 NS_U3],A,family,NS_Tetha);
















% for d = 3 the family and theta should be 2x2:
% family = { family12, family23;
%            family13|2,  0      };
% theta  = { theta12, theta23;
%            theta13|2, []   };

family = {'frank', 'frank';
          'frank', 0};

S_Tetha = { S_theta12,  S_theta23;
            S_theta132, [] };

NS_Tetha = { NS_theta12, NS_theta23;
             NS_theta132, [] };

S_Trivariate_CDF = vinecdf_fixed([S_U1 S_U2 S_U3], A, family, S_Tetha);

NS_Trivariate_CDF = vinecdf_fixed([NS_U1 NS_U2 NS_U3], A, family, NS_Tetha);



