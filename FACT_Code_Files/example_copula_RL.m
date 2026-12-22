% Example data (replace with your actual data)
X1 = randn(1000, 1);  % Example flood peak data
X2 = randn(1000, 1);  % Example flood volume data

% Fit Gaussian copula
copula_type = 'Gaussian';
copula_params = copulafit(copula_type, [X1, X2]);

% Fit GEV distributions to the data
params_X1 = gevfit(X1);
params_X2 = gevfit(X2);

% Number of samples to generate
n_samples = 1000;

% Generate random samples from copula
simulated_data_copula = copularnd(copula_type, copula_params, n_samples);

% Transform copula samples to GEV distributed samples
simulated_data_X1 = gevinv(simulated_data_copula(:, 1), params_X1(1), params_X1(2), params_X1(3));
simulated_data_X2 = gevinv(simulated_data_copula(:, 2), params_X2(1), params_X2(2), params_X2(3));

simulated_data_gev = [simulated_data_X1, simulated_data_X2];

% Calculate return levels for specified return periods
return_periods = [2, 5, 10, 50, 100]; % Example return periods in years
return_levels = zeros(length(return_periods), 2); % Preallocate return levels for two variables

for i = 1:length(return_periods)
    % Calculate quantiles for each return period
    quantiles = 1 - 1 ./ return_periods(i);
    return_levels(i, 1) = gevinv(quantiles, params_X1(1), params_X1(2), params_X1(3));
    return_levels(i, 2) = gevinv(quantiles, params_X2(1), params_X2(2), params_X2(3));
end

% Display return levels
disp('Return levels for flood peak and flood volume:');
disp(return_levels);
