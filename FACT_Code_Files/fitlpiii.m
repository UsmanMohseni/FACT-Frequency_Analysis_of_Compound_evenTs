classdef fitlpiii
    properties
        DistName
        NumParameters
        Support
        NLogL
        icdf_vals
        ParameterIsFixed
        ParamCov
        Params
        ParamDescription
        ParamNames
        sigma
        mu
        gamma1
        cdf_vals
        invcdf_vals
        paramci
        data
    end

    methods
        % Constructor function
        function obj = fitlpiii(data)
            data = load('Peak_Volume.txt');
            if nargin == 0
                error('Data input is required');
            end
            if size(data, 2) < 2
                error('Data must have at least two columns');
            end

            obj.DistName = 'LPIII';
            obj.NumParameters = 6;
            obj.ParameterIsFixed = 0;
            obj.ParamDescription = {'shape', 'scale', 'location'};
            obj.ParamNames = {'gamma', 'sigma', 'mu'};

            % Bayesian fitting to obtain parameters
            [x, theta_MAP,ci95] = bayes_LPIII(data);
            data = load('Peak_Volume.txt');
            disp('Bayesian fitting results:');
            disp('x:'); disp(x);
            disp('theta_MAP:'); disp(theta_MAP);

            % Set parameter covariance matrix
            obj.ParamCov = cov(x(:,:,1));

            % Set distribution parameters
            obj.Params = theta_MAP;
            obj.mu = theta_MAP(3) + (mean(data(:,4))) * theta_MAP(4);
            obj.sigma = theta_MAP(2) + (mean(data(:,4))) * theta_MAP(5);
            obj.gamma1 = theta_MAP(1) + (mean(data(:,4))) * theta_MAP(6);
            obj.paramci = ci95;
            tau = obj.mu - (2 .* obj.sigma ./ obj.gamma1);
            if obj.gamma1 > 0
                obj.Support = [tau, Inf];
            else
                obj.Support = [-Inf, tau];
            end
            obj.data = data;

            % Calculate negative log-likelihood
            log_data = log10(data(:,2));
            lp3pdf_values = lp3pdf(log_data, obj.gamma1, obj.sigma, obj.mu);
            disp('lp3pdf values:'); disp(lp3pdf_values);
            obj.NLogL = -sum(log(lp3pdf_values));

            % Compute the CDF values
            obj.cdf_vals = obj.cdf(log_data);

           
            % Debugging statement to check CDF values
            if any(obj.cdf_vals < 0) || any(obj.cdf_vals > 1) || any(isnan(obj.cdf_vals)) || any(~isreal(obj.cdf_vals))
                disp('Invalid CDF values detected');
                disp(obj.cdf_vals);
                error('CDF values must be in the range [0, 1], cannot be NaN, and must be real');
            end

            % Compute the inverse CDF values
            obj.invcdf_vals = obj.cdflp3inv();
        end

        % Define the cdf function
        function Q = cdf(obj, x)
            alpha = 4 ./ obj.gamma1.^2;
            tau = obj.mu - (2 .* obj.sigma ./ obj.gamma1);
            beta = 0.5 .* obj.sigma .* abs(obj.gamma1);

            % Ensure x is a row vector for internal computation
            % x = x(:);
            % Ensure x is within the support range
            % if any(x < obj.Support(1)) || any(x > obj.Support(2))
            %     error('Input x must be within the support range');
            % end

            % Debug intermediate values
            disp('Intermediate values for CDF computation:');
            disp('alpha:'); disp(alpha);
            disp('tau:'); disp(tau);
            disp('beta:'); disp(beta);

            ig_p2 = (tau - log10(obj.data(:,2))) ./ beta;

            % Ensure ig_p2 is real
            if any(~isreal(ig_p2))
                disp('ig_p2 contains complex values');
                disp(ig_p2);
                error('ig_p2 must be real');
            end

            % Ensure ig_p2 is within the valid range for gammainc
            if any(ig_p2 < 0)
                disp('ig_p2 contains negative values');
                disp(ig_p2);
                error('ig_p2 must be non-negative');
            end

            denom = gamma(alpha);
            numer = igamma(alpha, ig_p2);
            Q = (numer ./ denom);

            % Ensure Q is real
            if any(~isreal(Q))
                disp('Q contains complex values');
                disp(Q);
                error('Q must be real');
            end

            % Additional debugging for CDF values
            disp('Computed CDF values:');
            disp(Q);
        end


        % Define the inverse CDF function
        function Xp = cdflp3inv(obj,x)
            z = norminv(obj.cdf_vals, 0, 1);
            K = 2 ./ obj.gamma1 .* (1 + obj.gamma1 .* z / 6 - obj.gamma1.^2 / 36).^3 - 2 ./ obj.gamma1;
            Xp = obj.mu + obj.sigma .* K;
            Xp = 10.^Xp;
        end
    end
end


