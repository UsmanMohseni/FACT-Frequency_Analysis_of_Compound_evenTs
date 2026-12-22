function value = vinecdf_fixed(u_input,A,family,theta)
% vinecdf_fixed - Monte-Carlo CDF for a simplified vine copula (robust)
%   value = vinecdf_fixed(u_input,A,family,theta)
%
% u_input: n x d matrix of pseudo-observations (each in (0,1))
% A      : d x d vine array (feasible vine array)
% family : (d-1) x (d-1) cell array of family names (or 0)
% theta  : (d-1) x (d-1) cell array of parameters (or [] / 0)
%
% NOTE: This is a corrected drop-in Monte Carlo integrator. It expects
% vinepdf(...) to accept an (n_mc x d) matrix of points and return an
% (n_mc x 1) vector of pdf values.

% basic checks
if ~ismatrix(u_input), error('u_input must be a matrix'); end
[n, d] = size(u_input);

if (size(A,1) ~= size(A,2)), error('vine array A must be square'); end
if size(family,1) ~= d-1 || size(family,2) ~= d-1
    error('family must be (d-1) x (d-1) for d=%d', d);
end
if size(theta,1) ~= d-1 || size(theta,2) ~= d-1
    error('theta must be (d-1) x (d-1) for d=%d', d);
end

% Keep original u safe
value = zeros(n,1);

% Monte Carlo parameters (adjustable)
n_mc = 100000;    % smaller for debugging; increase to 1e5-1e6 for accuracy 10000000
%  rng(0);          % reproducible; remove in production if you like
rng('default')

for ii = 1:n
    u_point = u_input(ii,:);                % 1 x d
    if any(u_point <= 0)
        warning('u contains values <= 0 at row %d; CDF likely 0', ii);
    end
    if any(u_point >= 1)
        % Values equal 1 are allowed, but edge handling can be tricky
    end

    % generate samples in the hyper-rectangle [0, u_point]
    samples = rand(n_mc, d) .* repmat(u_point, n_mc, 1);  % n_mc x d

    % evaluate vine pdf at these samples
    pdf_vals = vinepdf(samples, A, family, theta);        % should be n_mc x 1

    if any(~isfinite(pdf_vals))
        warning('Non-finite pdf values at ii=%d: min=%g max=%g', ii, min(pdf_vals), max(pdf_vals));
    end

    avg_pdf = mean(pdf_vals);
    value(ii) = prod(u_point) * avg_pdf;    % volume * average pdf
end
end
