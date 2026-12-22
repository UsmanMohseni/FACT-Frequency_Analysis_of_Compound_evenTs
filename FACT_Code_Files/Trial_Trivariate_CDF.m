
%step 1: Stationary Conditional copula pair

A = [1 1 2;
     0 2 1;
     0 0 3];

S_U1 = sta_CDF_QR; S_U2 = sta_CDF_PR; S_U3 = sta_CDF_TWL;

S_theta12 = mean(mean(sta_teta_PR_QR(:,:)));
S_theta23 = mean(mean(sta_teta_PR_TWL(:,:)));

% 1) conditional transforms via h-functions from your package
S_U1_given_2 = hfunc(S_U1, S_U2, 'frank', S_theta12);   % F_{1|2}(U1|U2)
S_U3_given_2 = hfunc(S_U3, S_U2, 'frank', S_theta23);   % F_{3|2}(U3|U2)

% 2) fit c13;2 on these conditional pseudo-obs
[S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_U1_given_2 S_U3_given_2], 'frank');
% [S_fam132, S_theta132, S_loglik132, S_mcrit132] = copulaselect([S_PR_QR_CDF S_PR_TWL_CDF], 'frank');

%% Non-Stationary Conditional copula pair

% Inputs:
% u: n x 3 pseudo-observations (columns are 1,2,3)
% fam12, theta12: fitted family/param for c12
% fam23, theta23: fitted family/param for c23
% cand: cell array of candidate families for c13;2, e.g. {'gauss','t','frank','clayton','gumbel'}


NS_U1 = CDF_QR; NS_U2 = CDF_PR; NS_U3 = CDF_TWL;

NS_theta12 = mean(teta_PR_QR(:,:));
NS_theta23 = mean(teta_PR_TWL(:,:));

NS_theta12 = NS_theta12';
NS_theta23 = NS_theta23';

% 1) conditional transforms via h-functions from your package
for i=1:size(NS_theta12)
NS_U1_given_2(i,1) = hfunc(NS_U1(i,1), NS_U2(i,1), 'frank', NS_theta12(i,1));   % F_{1|2}(U1|U2)
NS_U3_given_2(i,1) = hfunc(NS_U3(i,1), NS_U2(i,1), 'frank', NS_theta23(i,1));   % F_{3|2}(U3|U2)
end

% 2) fit c13;2 on these conditional pseudo-obs
[NS_fam132, NS_theta132, NS_loglik132, NS_mcrit132] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'frank');
% NS_theta132 = repmat(NS_theta132, 46, 1);

window = 20;
n = length(NS_U1_given_2);
NS_theta132 = nan(n,1);

for i = 1:n
    % compute rolling window bounds
    startIdx = max(1, i - window + 1);
    endIdx   = min(n, i);
    
    % data for this window
    data = [NS_U1_given_2(startIdx:endIdx), NS_U3_given_2(startIdx:endIdx)];
    
    % fit copula
    [~, theta, ~, ~] = copulaselect(data, 'frank');
    
    % assign result at position i
    NS_theta132(i) = theta;
end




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


for i = 1:46
    theta1 = NS_Tetha{1,1}(i);   % i-th value from cell (1,1)
    theta2 = NS_Tetha{1,2}(i);   % i-th value from cell (1,2)
    theta3 = NS_Tetha{2,1}(i);   % i-th value from cell (1,3)

    % put them back into same cell structure for vinecdf_fixed
    theta_now = {theta1, theta2; theta3, []};

    NS_Trivariate_CDF(i,1) = vinecdf_fixed([NS_U1(i,1) NS_U2(i,1) NS_U3(i,1)], ...
                                           A, family, theta_now);
end


