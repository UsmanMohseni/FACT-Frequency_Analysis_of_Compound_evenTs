% function [pdf] = lognormpdf(X, mu, sigma)
% % lognormpdf - Log-normal probability density function
% %   This function computes the log-normal probability density function for
% %   given values X, mean mu, and standard deviation sigma.
% 
% % Compute the log-normal parameters
% sigma_n = sqrt(log(1 + (sigma^2 / mu^2)));
% mu_n = log(mu) - 0.5 * sigma_n^2;
% 
% % Compute the log-space density
% log_pdf = -log(X) - 0.5 * ((log(X) - mu_n) / sigma_n).^2 - log(sigma_n * X * sqrt(2 * pi));
% 
% % Check for real values and set density to 0 if X is outside valid range
% pdf = exp(log_pdf);
% pdf(X <= 0) = 0;  % Set density to 0 for X <= 0
% end


function pdf = lognormpdf(X, mu, sigma)
% lognormpdf - Probability density function (pdf) of the log-normal distribution.
%   pdf = lognormpdf(X, mu, sigma) computes the pdf of the log-normal
%   distribution with parameters mu (mean of the underlying normal
%   distribution) and sigma (standard deviation of the underlying normal
%   distribution) at the values in X.

sigma_n = sqrt(log(1 + (sigma.^2 ./ mu.^2)));  % Calculate sigma_n
mu_n = log(mu) - (sigma_n.^2 / 2);             % Calculate mu_n

pdf = exp(-(log(X) - mu_n).^2 ./ (2 * sigma_n.^2)) ./ (X .* sigma_n * sqrt(2 * pi));
end



