function [RP_OR, RP_AND, RP_OR_st, RP_AND_st, RL_var1, RL_var2, RL_var1_st, RL_var2_st] = ...
    TrivariateJointRP2(sta_CDF_PR, sta_CDF_QR, sta_CDF_TWL, ...
                       NS_CDF_PR, NS_CDF_QR, NS_CDF_TWL, ...
                       years, n_return_periods)

% Initialize outputs
RP_OR     = zeros(length(years), n_return_periods);
RP_AND    = zeros(length(years), n_return_periods);
RP_OR_st  = zeros(length(years), n_return_periods);
RP_AND_st = zeros(length(years), n_return_periods);

RL_var1     = zeros(length(years), n_return_periods);
RL_var2     = zeros(length(years), n_return_periods);
RL_var1_st  = zeros(length(years), n_return_periods);
RL_var2_st  = zeros(length(years), n_return_periods);

% Loop through years
for yy = 1:length(years)

    %% ========= 1. Parameter estimation (Nonstationary) =========
    % Fit copula between PR & QR
    [~, theta12_NS, ~, ~] = copulaselect([NS_CDF_PR(:,yy), NS_CDF_QR(:,yy)], 'frank');
    % Fit copula between PR & TWL
    [~, theta23_NS, ~, ~] = copulaselect([NS_CDF_PR(:,yy), NS_CDF_TWL(:,yy)], 'frank');
    % Conditional copula between (QR|PR) and (TWL|PR)
    U1_given_2_NS = hfunc(NS_CDF_QR(:,yy), NS_CDF_PR(:,yy), 'frank', theta12_NS);
    U3_given_2_NS = hfunc(NS_CDF_TWL(:,yy), NS_CDF_PR(:,yy), 'frank', theta23_NS);
    [~, theta132_NS, ~, ~] = copulaselect([U1_given_2_NS, U3_given_2_NS], 'frank');

    A_NS     = [1 2; 3 2];           % vine structure
    family   = [1; 1; 1];            % Frank copula family
    theta_NS = [theta12_NS; theta23_NS; theta132_NS];

    %% ========= 2. Parameter estimation (Stationary) =========
    [~, theta12_S, ~, ~] = copulaselect([sta_CDF_PR(:,yy), sta_CDF_QR(:,yy)], 'frank');
    [~, theta23_S, ~, ~] = copulaselect([sta_CDF_PR(:,yy), sta_CDF_TWL(:,yy)], 'frank');
    U1_given_2_S = hfunc(sta_CDF_QR(:,yy), sta_CDF_PR(:,yy), 'frank', theta12_S);
    U3_given_2_S = hfunc(sta_CDF_TWL(:,yy), sta_CDF_PR(:,yy), 'frank', theta23_S);
    [~, theta132_S, ~, ~] = copulaselect([U1_given_2_S, U3_given_2_S], 'frank');

    A_S     = [1 2; 3 2];
    theta_S = [theta12_S; theta23_S; theta132_S];

    %% ========= 3. Loop over return periods =========
    for rr = 1:n_return_periods
        prob_exceed = 1/rr;

        % Marginal thresholds
        F1_NS = quantile(NS_CDF_PR(:,yy), 1 - prob_exceed);
        F2_NS = quantile(NS_CDF_QR(:,yy), 1 - prob_exceed);
        F3_NS = quantile(NS_CDF_TWL(:,yy), 1 - prob_exceed);

        F1_S = quantile(sta_CDF_PR(:,yy), 1 - prob_exceed);
        F2_S = quantile(sta_CDF_QR(:,yy), 1 - prob_exceed);
        F3_S = quantile(sta_CDF_TWL(:,yy), 1 - prob_exceed);

        %% --- Nonstationary joint CDF
        jointCDF_NS = vinecdf_fixed([F1_NS, F2_NS, F3_NS], A_NS, family, theta_NS);

        %% --- Stationary joint CDF
        jointCDF_S = vinecdf_fixed([F1_S, F2_S, F3_S], A_S, family, theta_S);

        %% --- Compute return periods
        RP_OR(yy, rr)     = 1 / (1 - jointCDF_NS);
        RP_AND(yy, rr)    = 1 / (1 - (1 - jointCDF_NS));
        RP_OR_st(yy, rr)  = 1 / (1 - jointCDF_S);
        RP_AND_st(yy, rr) = 1 / (1 - (1 - jointCDF_S));

        % Reliability levels
        RL_var1(yy, rr)    = F1_NS;
        RL_var2(yy, rr)    = F2_NS;
        RL_var1_st(yy, rr) = F1_S;
        RL_var2_st(yy, rr) = F2_S;
    end
end
end
