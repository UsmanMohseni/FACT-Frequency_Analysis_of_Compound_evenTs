function [int_var] = variable_parameters_copula1(int_var, Model_type, change_point, var1, var2, par, Covariate, CopulaType)
if nargin < 8, CopulaType = 'Frank'; end   % copula chosen in Window V
% VARIABLE_PARAMETERS_COPULA
% Estimates copula or regression parameters based on the model type.
% Automatically handles varying vector lengths to avoid dimension mismatch.

Years = size(var1, 1);
MW = Years - size(par,2) + 1;  % moving window, worked out from the TSW parameter series
s = MW/2 + 1;                  % year matching the first window (11 when MW=20)
Covariate1 = Covariate(s:s+Years-MW, :);

% Covariate1 = Covariate((MW/2 + 1):Years-(MW/2-1),:)

for i = 1:1:1

    %% ===== Stationary Model =====
    if strcmp(Model_type{i,1}, 'Stationary')
        u = ksdensity(var1, var1, 'function', 'cdf');
        v = ksdensity(var2, var2, 'function', 'cdf');
        % p = copulafit("Frank", [u v]);
        p = copulafit(CopulaType, [u v]);
        int_var(1, 2*i-1) = p;  % assign scalar value safely

    %% ===== Non-Stationary Trend =====
    elseif strcmp(Model_type{i,1}, 'Non-Stationary Trend')
        Model = fitlm(Covariate1, par(i,:)');
        coefficients = Model.Coefficients.Estimate;
        % Reorder coefficients: all betas first, intercept last
        B = [coefficients(2:end,1); coefficients(1,1)];
        int_var(1:length(B), 2*i-1) = B;  % safe assignment

    %% ===== Step Trend - Step Trend =====
    elseif strcmp(Model_type{i,1}, 'Step Trend') && strcmp(Model_type{i,2}, 'Step Trend')
        p1 = polyfit(s:(s-1+change_point), par(i,1:change_point), 1);
        int_var(1:length(p1), 2*i-1) = p1;

        p2 = polyfit(s:(s-1+change_point), par(i,change_point+1:end), 1);
        int_var(1:length(p2), 2*i) = p2;

    %% ===== Step Trend - Step No-Trend =====
    elseif strcmp(Model_type{i,1}, 'Step Trend') && strcmp(Model_type{i,2}, 'Step No-Trend')
        p1 = polyfit(s:(s-1+change_point), par(i,1:change_point), 1);
        int_var(1:length(p1), 2*i-1) = p1;

        p2 = gevfit(par(i,change_point+1:end)');
        int_var(1:length(p2), 2*i) = p2;

    %% ===== Step No-Trend - Step Trend =====
    elseif strcmp(Model_type{i,1}, 'Step No-Trend') && strcmp(Model_type{i,2}, 'Step Trend')
        p1 = gevfit(par(i,1:change_point)');
        int_var(1:length(p1), 2*i-1) = p1;

        p2 = polyfit(s:(s-1+change_point), par(i,change_point+1:end), 1);
        int_var(1:length(p2), 2*i) = p2;

    %% ===== Step No-Trend - Step No-Trend =====
    elseif strcmp(Model_type{i,1}, 'Step No-Trend') && strcmp(Model_type{i,2}, 'Step No-Trend')
        p1 = gevfit(par(i,1:change_point)');
        int_var(1:length(p1), 2*i-1) = p1;

        p2 = gevfit(par(i,change_point+1:end)');
        int_var(1:length(p2), 2*i) = p2;
    end

end
end
