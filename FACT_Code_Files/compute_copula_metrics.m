function [rmseC, maeC] = compute_copula_metrics(U1, U2, theta)

% Empirical copula
C_emp = empirical_copula(U1, U2);

% Model copula
C_mod = copulacdf('Frank', [U1 U2], theta);

% RMSE
rmseC = sqrt(mean((C_emp - C_mod).^2));

% MAE
maeC = mean(abs(C_emp - C_mod));

end