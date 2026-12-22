
function lp = nested_copula_logprior(theta, copulaFamily)

    lp = -Inf;

    if numel(theta) ~= 2 || any(~isfinite(theta))
        return
    end

    thetaInner = theta(1);
    thetaOuter = theta(2);

    switch lower(copulaFamily)

        case 'clayton'
            valid = thetaOuter > 0 && ...
                    thetaInner >= thetaOuter;

        case 'gumbel'
            valid = thetaOuter >= 1 && ...
                    thetaInner >= thetaOuter;

        case 'frank'
            valid = thetaOuter > 1e-6 && ...
                    thetaInner >= thetaOuter;

        otherwise
            valid = false;
    end

    if valid
        lp = 0;  % Uniform prior over the admissible region
    end
end
