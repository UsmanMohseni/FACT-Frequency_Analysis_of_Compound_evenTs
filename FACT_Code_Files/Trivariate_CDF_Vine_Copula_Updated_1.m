%% ===================== Trivariate CDF Year-wise =====================

% Inputs:
% sta_teta_PR_QR, sta_teta_PR_TWL : 25005 × 43 (posterior samples × years)
% teta_PR_QR, teta_PR_TWL         : 25005 × 43 (posterior samples × years)
% sta_CDF_QR, sta_CDF_PR, sta_CDF_TWL : stationary marginal CDFs
% CDF_QR, CDF_PR, CDF_TWL             : non-stationary marginal CDFs
% Time = 1:43 (years)

A = [1 1 2;
     0 2 1;
     0 0 3];

family = {'frank', 'frank';
          'frank', 0};

nYears = size(sta_teta_PR_QR,2);

% Take posterior mean per year (1×43 vector)
S_theta12 = mean(sta_teta_PR_QR, 1);
S_theta23 = mean(sta_teta_PR_TWL, 1);

NS_theta12 = mean(teta_PR_QR, 1);
NS_theta23 = mean(teta_PR_TWL, 1);

% Preallocate outputs
S_Trivariate_CDF  = zeros(1, nYears);
NS_Trivariate_CDF = zeros(1, nYears);

for yy = 1:nYears
    % ----- Stationary -----
    % Conditional transforms (h-functions)
    S_U1_given_2 = hfunc(sta_CDF_QR(:,yy), sta_CDF_PR(:,yy), 'frank', S_theta12(yy));
    S_U3_given_2 = hfunc(sta_CDF_TWL(:,yy), sta_CDF_PR(:,yy), 'frank', S_theta23(yy));

    % Fit conditional copula c13|2
    [S_fam132, S_theta132] = copulaselect([S_U1_given_2 S_U3_given_2], 'frank');

    % Build theta structure for this year
    S_Tetha = { S_theta12(yy),  S_theta23(yy);
                S_theta132,     [] };

    % Compute trivariate CDF
S_Trivariate_CDF(:,yy) = vinecdf_fixed([sta_CDF_QR(:,yy) sta_CDF_PR(:,yy) sta_CDF_TWL(:,yy)], A, family, S_Tetha);

    % ----- Non-Stationary -----
    NS_U1_given_2 = hfunc(CDF_QR(:,yy), CDF_PR(:,yy), 'frank', NS_theta12(yy));
    NS_U3_given_2 = hfunc(CDF_TWL(:,yy), CDF_PR(:,yy), 'frank', NS_theta23(yy));

    [NS_fam132, NS_theta132] = copulaselect([NS_U1_given_2 NS_U3_given_2], 'frank');

    NS_Tetha = { NS_theta12(yy),  NS_theta23(yy);
                 NS_theta132,     [] };

    NS_Trivariate_CDF(yy) = vinecdf_fixed([CDF_QR(:,yy) CDF_PR(:,yy) CDF_TWL(:,yy)], A, family, NS_Tetha);
end
