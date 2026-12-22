
function lp = nested_frank_logprior(theta)
% Placeholder prior for Frank-Frank nested copula.
% IMPORTANT: replace the validity check with a mathematically
% established admissible parameter domain for the chosen construction.

    theta = theta(:)';

    if numel(theta) ~= 2 || any(~isfinite(theta))
        lp = -Inf;
        return
    end

    theta_inner = theta(1);
    theta_outer = theta(2);

    % Exclude independence boundary and zero, where numerical
    % evaluation of the Frank generator may need a special limit.
    if abs(theta_inner) < 1e-6 || abs(theta_outer) < 1e-6
        lp = -Inf;
        return
    end

    % Broad Gaussian prior; this is NOT a nesting-validity condition.
    lp = sum(log(normpdf(theta,0,10)));

    % Do not interpret this prior as validating Frank-Frank nesting.
    % Add the established admissibility condition before estimation.
end
