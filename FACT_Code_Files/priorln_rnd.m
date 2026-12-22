function [draw] = priorln_rnd(r, d, mp, mpr)
% prior_rnd - Draws random samples from the specified prior distributions
% Inputs:
%   r - Number of samples to draw
%   d - Number of parameters
%   mp - Cell array of marginal prior distribution names
%   mpr - Matrix of marginal prior parameters
% Outputs:
%   draw - Matrix of random samples drawn from the priors

draw = nan(r, d); 
% Initialize by randomly drawing from the prior
for i = 1:d
    if strcmp(mp{1, i}, 'unif')
        % Uniform distribution: 'unif' with parameters [lower, upper]
        draw(:, i) = unifrnd(mpr(1, i), mpr(2, i), r, 1);
    elseif strcmp(mp{1, i}, 'norm')
        % Normal distribution: 'norm' with parameters [mu, sigma]
        draw(:, i) = normrnd(mpr(1, i), mpr(2, i), r, 1);
    else
        error(['Unsupported distribution type: ', mp{1, i}]);
    end
end
end


% function draw = prior_rnd(r, d, mp, mpr)
% % lognorm_prior_rnd - Random sampling function for log-normal distribution parameters
% %   This function generates random samples from the prior distribution for
% %   log-normal parameters, based on given distribution types and ranges.
% 
% draw = nan(r, d);
% 
% % Generate random samples for each parameter
% for i = 1:d
%     if strcmp(mp{1,i}, 'logn')
%         % Use log-normal random number generator
%         draw(:, i) = lognrnd(mpr(1, i), mpr(2, i), r, 1);
%     else
%         error(['Unsupported distribution type: ' mp{1,i}]);
%     end
% end
% end
% 

