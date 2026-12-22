function [logL, theta] = log_likelihood_copula_CV(var1, var2, Cov, CopulaType, ModelType, theta_in)
n = length(var1);
logL = zeros(n,1);

% --- Transform to uniform margins ---
u = tiedrank(var1)/(n+1);
v = tiedrank(var2)/(n+1);

% --- Parameter modeling ---
if nargin < 6
    switch ModelType
        case 'Stationary'
            theta = mean(u+v) * ones(n,1);
        case 'Non-Stationary Trend'
            X = [ones(n,1), Cov];
            b = X \ (u+v);
            theta = X * b;
        otherwise
            error('Unknown ModelType: use "Stationary" or "Non-Stationary Trend".');
    end
else
    theta = theta_in;
end

%% --- Log-likelihood calculation ---
for i = 1:n

    switch CopulaType

        case 'Frank'

            % Frank parameter
            th = theta(i);

            % Avoid theta = 0
            if abs(th) < 1e-6
                th = sign(th)*1e-6;
                if th == 0
                    th = 1e-6;
                end
            end

            c_uv = copulapdf('Frank',[u(i) v(i)],th);

        case 'Gaussian'

            % Correlation must satisfy -1 < rho < 1
            rho = max(min(theta(i),0.9999),-0.9999);

            R = [1 rho;
                 rho 1];

            c_uv = copulapdf('Gaussian',[u(i) v(i)],R);

        case 'Clayton'

            % Clayton requires theta > 0
            th = max(theta(i),1e-6);

            c_uv = copulapdf('Clayton',[u(i) v(i)],th);

        case 'Gumbel'

            % Gumbel requires theta >= 1
            th = max(theta(i),1+1e-6);

            c_uv = copulapdf('Gumbel',[u(i) v(i)],th);

        otherwise

            error('Unknown copula family.');

    end

    logL(i) = log(max(c_uv,realmin));

end
end