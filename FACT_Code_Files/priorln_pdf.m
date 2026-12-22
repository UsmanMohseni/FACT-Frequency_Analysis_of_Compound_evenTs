function [ density ] = priorln_pdf(params,d,mp,mpr)
marg_dens = nan(1,d); 
%compute the prior density of a parameter combination
for i = 1:d 
    marg_dens(1,i) = eval([mp{1,i} 'pdf(' num2str(params(1,i)) ',' num2str(mpr(1,i)) ',' num2str(mpr(2,i)) ')']);
end
density = prod(marg_dens);
end





% function [density] = prior_pdf(params, d, mp, mpr)
% % prior_pdf - Computes the prior density of a parameter combination for Lognormal distribution
% % Inputs:
% %   params - Parameters of the Lognormal distribution (mu, sigma, and possibly trend)
% %   d - Number of parameters
% %   mp - Cell array of marginal prior distribution names
% %   mpr - Matrix of marginal prior parameters
% % Outputs:
% %   density - Joint prior density of the parameters
% 
% marg_dens = nan(1, d); 
% % Compute the prior density of a parameter combination
% for i = 1:d 
%     marg_dens(1, i) = eval([mp{1, i} 'pdf(' num2str(params(1, i)) ',' num2str(mpr(1, i)) ',' num2str(mpr(2, i)) ')']);
% end
% density = prod(marg_dens);
% end



% %Second_code
% function density = prior_pdf(params, d, mp, mpr)
% % lognorm_prior_pdf - Prior probability density function for log-normal distribution
% %
% %   density = lognorm_prior_pdf(params, d, mp, mpr)
% %
% %   This function computes the prior probability density function for
% %   parameters params of a log-normal distribution based on given marginal
% %   distributions mp and their parameters mpr.
% %
% %   Input:
% %   - params: Vector of parameters [gamma, sigma, mu].
% %   - d: Dimensionality of the parameter vector (should be 3 for log-normal).
% %   - mp: Cell array of strings defining the marginal distributions ('lognormal', 'lognormal', 'normal').
% %   - mpr: Matrix of marginal distribution parameters [mu, sigma; mu, sigma; mu, sigma].
% %
% %   Output:
% %   - density: Prior probability density.
% 
% marg_dens = nan(1, d);
% 
% % Compute the prior density of each parameter
% for i = 1:d
%     if strcmpi(mp{i}, 'logn')
%         marg_dens(i) = lognpdf(params(i), mpr(i, 2), mpr(i, 1));
%     elseif strcmpi(mp{i}, 'norm')
%         marg_dens(i) = normpdf(params(i), mpr(i, 2), mpr(i, 1));
%     else
%         error('Unsupported marginal distribution type.');
%     end
% end
% 
% density = prod(marg_dens); % Product of marginal densities gives the joint prior density
% 
% end
% 



