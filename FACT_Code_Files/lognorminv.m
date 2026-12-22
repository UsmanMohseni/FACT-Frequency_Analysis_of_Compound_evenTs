function [Xp] = lognorminv(p, mu, sigma)
% lognormalinv - Inverse cumulative distribution function (CDF) for the Lognormal distribution.
% Inputs:
%   p - Probability value(s)
%   mu - Mean of the underlying normal distribution
%   sigma - Standard deviation of the underlying normal distribution
% Output:
%   Xp - Value(s) at the specified probability p

% Compute the z value from the standard normal distribution
z = norminv(p, 0, 1);

% Compute the inverse CDF for the Lognormal distribution
Xp = exp(mu + sigma * z);
end
